"""
视频分析模块：场景检测、关键帧提取、画面特征分析
纯 FFmpeg + OpenCV 驱动，无需 GUI 软件
"""
import subprocess
import json
import logging
import tempfile
from dataclasses import dataclass, field
from typing import List, Tuple
from pathlib import Path
import numpy as np

logger = logging.getLogger(__name__)


@dataclass
class SceneInfo:
    """场景信息"""
    source_path: str
    scene_index: int
    start_time: float
    end_time: float
    duration: float
    avg_brightness: float = 0
    avg_saturation: float = 0
    motion_score: float = 0
    face_count: int = 0
    dominant_colors: List[Tuple] = field(default_factory=list)
    avg_audio_level: float = 0
    has_speech: bool = False
    scene_type: str = "unknown"
    thumbnail_path: str = ""
    category: str = "unknown"
    category_confidence: float = 0
    quality_score: float = 0
    relevance_score: float = 0

    @property
    def midpoint(self) -> float:
        return self.start_time + self.duration / 2


class VideoAnalyzer:
    """视频分析器"""

    def __init__(self, config: dict):
        self.threshold = config.get("threshold", 27.0)
        self.min_scene_length = config.get("min_scene_length", 2.0)
        self.max_scene_length = config.get("max_scene_length", 30.0)

    def analyze(self, video_path: str) -> List[SceneInfo]:
        logger.info(f"分析视频: {video_path}")
        video_info = self._get_video_info(video_path)
        logger.info(f"  分辨率: {video_info['width']}x{video_info['height']}, "
                     f"时长: {video_info['duration']:.1f}s, FPS: {video_info['fps']}")

        boundaries = self._detect_scenes(video_path, video_info)
        logger.info(f"  检测到 {len(boundaries)} 个场景边界")

        scenes = []
        for i, (start, end) in enumerate(boundaries):
            scene = SceneInfo(
                source_path=video_path, scene_index=i,
                start_time=start, end_time=end, duration=end - start
            )
            self._extract_visual_features(video_path, scene, video_info)
            self._extract_audio_features(video_path, scene)
            scene.thumbnail_path = self._extract_thumbnail(video_path, scene, i)
            scenes.append(scene)

        valid = [s for s in scenes if self.min_scene_length <= s.duration <= self.max_scene_length]
        logger.info(f"  有效场景: {len(valid)}/{len(scenes)}")
        return valid

    def _get_video_info(self, video_path: str) -> dict:
        cmd = ["ffprobe", "-v", "quiet", "-print_format", "json",
               "-show_format", "-show_streams", video_path]
        result = subprocess.run(cmd, capture_output=True, text=True)
        data = json.loads(result.stdout)
        vs = next((s for s in data.get("streams", []) if s["codec_type"] == "video"), {})
        fps_str = vs.get("r_frame_rate", "30/1")
        if "/" in fps_str:
            num, den = fps_str.split("/")
            fps = float(num) / float(den) if float(den) != 0 else 30
        else:
            fps = float(fps_str)
        return {
            "duration": float(data.get("format", {}).get("duration", 0)),
            "width": int(vs.get("width", 1920)),
            "height": int(vs.get("height", 1080)),
            "fps": fps,
        }

    def _detect_scenes(self, video_path: str, video_info: dict) -> List[Tuple[float, float]]:
        """FFmpeg scene filter 检测场景切换"""
        import re
        cmd = [
            "ffmpeg", "-i", video_path,
            "-vf", f"select='gt(scene,{self.threshold / 100})',showinfo",
            "-f", "null", "-"
        ]
        result = subprocess.run(cmd, capture_output=True, text=True)
        output = result.stdout + result.stderr

        cut_points = {0.0, video_info["duration"]}
        for line in output.split('\n'):
            m = re.search(r"pts_time:(\d+\.?\d*)", line)
            if m:
                cut_points.add(float(m.group(1)))

        sorted_pts = sorted(cut_points)
        boundaries, current = [], 0.0
        for pt in sorted_pts[1:]:
            if pt - current >= self.min_scene_length:
                boundaries.append((current, pt))
                current = pt

        if video_info["duration"] - current > self.min_scene_length:
            boundaries.append((current, video_info["duration"]))

        return boundaries

    def _extract_visual_features(self, video_path: str, scene: SceneInfo, video_info: dict):
        """OpenCV 采样分析视觉特征"""
        import cv2
        cap = cv2.VideoCapture(video_path)
        fps = cap.get(cv2.CAP_PROP_FPS)
        cap.set(cv2.CAP_PROP_POS_FRAMES, int(scene.midpoint * fps))

        bright_vals, sat_vals, motion_vals = [], [], []
        prev_gray = None

        for _ in range(5):
            ret, frame = cap.read()
            if not ret:
                break
            small = cv2.resize(frame, (320, 180))
            hsv = cv2.cvtColor(small, cv2.COLOR_BGR2HSV)
            bright_vals.append(np.mean(hsv[:, :, 2]))
            sat_vals.append(np.mean(hsv[:, :, 1]))
            gray = cv2.cvtColor(small, cv2.COLOR_BGR2GRAY)
            if prev_gray is not None:
                motion_vals.append(np.mean(cv2.absdiff(gray, prev_gray)) / 255.0)
            prev_gray = gray

        cap.release()

        scene.avg_brightness = float(np.mean(bright_vals)) if bright_vals else 0
        scene.avg_saturation = float(np.mean(sat_vals)) if sat_vals else 0
        scene.motion_score = float(np.mean(motion_vals)) if motion_vals else 0

        # 室内外判断
        if scene.avg_brightness > 140 and scene.avg_saturation > 80:
            scene.scene_type = "outdoor"
        elif scene.avg_brightness > 100 and scene.motion_score > 0.15:
            scene.scene_type = "outdoor"
        else:
            scene.scene_type = "indoor"

        # 人脸检测
        if scene.avg_brightness > 50:
            self._detect_faces(video_path, scene, int(scene.midpoint * fps))

    def _detect_faces(self, video_path: str, scene: SceneInfo, frame_pos: int):
        """人脸检测：优先 mediapipe（更准），mediapipe 未安装时回退 Haar 级联。

        返回类型不变（scene.face_count = 人脸框数量），供场景分类使用。
        mediapipe 始终是可选依赖：ImportError 时静默回退 Haar，不阻塞流程。
        """
        import cv2
        cap = cv2.VideoCapture(video_path)
        cap.set(cv2.CAP_PROP_POS_FRAMES, frame_pos)
        ret, frame = cap.read()
        cap.release()
        if not ret:
            return

        small = cv2.resize(frame, (640, 360))
        # 先试 mediapipe；返回 None 表示未安装/失败，回退 Haar
        faces = self._detect_faces_mediapipe(small)
        if faces is None:
            faces = self._detect_faces_haar(small)
        scene.face_count = len(faces)

    def _detect_faces_mediapipe(self, frame_bgr):
        """mediapipe 人脸检测，返回像素框列表 [(x, y, w, h), ...]。

        未安装 mediapipe 时返回 None（调用方据此回退 Haar）；
        运行出错仅告警并返回 None，绝不抛异常中断分析。

        兼容两种 mediapipe API：
        - mediapipe < 1.0：legacy `mp.solutions.face_detection.FaceDetection`（无需模型文件）
        - mediapipe >= 1.0：新版 Tasks API `mp.tasks.python.vision.FaceDetector`（需 .tflite 模型，
          模型按 仓库 assets/mediapipe/ → ~/.cache/easycut/mediapipe/ → 自动下载 顺序获取）
        """
        try:
            import mediapipe as mp
        except ImportError:
            return None
        import cv2

        # 1) 旧版 solutions API（mediapipe < 1.0），模型内置，无需下载
        try:
            return self._mp_detect_solutions(mp, frame_bgr)
        except (AttributeError, ImportError) as e:
            # 旧版 API 已被新版移除（mediapipe 1.x）→ 走 Tasks API
            logger.debug(f"mediapipe solutions API 不可用，改走 Tasks API: {e}")
        except Exception as e:
            logger.debug(f"mediapipe solutions 检测不可用，尝试 Tasks API: {e}")

        # 2) 新版 Tasks API（mediapipe >= 1.0）
        try:
            return self._mp_detect_tasks(mp, frame_bgr)
        except Exception as e:
            logger.warning(f"mediapipe 人脸检测失败，回退 Haar: {e}")
            return None

    def _mp_detect_solutions(self, mp, frame_bgr):
        """旧版 mediapipe solutions API：FaceDetection(model_selection=1)。"""
        import cv2
        with mp.solutions.face_detection.FaceDetection(
            model_selection=1, min_detection_confidence=0.5
        ) as face_detection:
            # mediapipe 要求 RGB 输入，且返回 normalized 坐标
            rgb = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2RGB)
            results = face_detection.process(rgb)
        return self._mp_boxes_from_results(results, frame_bgr)

    def _mp_detect_tasks(self, mp, frame_bgr):
        """新版 mediapipe Tasks API：FaceDetector，需 .tflite 模型。"""
        import cv2
        model_path = self._mp_get_model_path()
        if model_path is None:
            raise RuntimeError("mediapipe 人脸模型不可用（未找到且无法下载）")
        from mediapipe.tasks import python as mp_python
        from mediapipe.tasks.python import vision
        base = mp_python.BaseOptions(model_asset_path=model_path)
        opts = vision.FaceDetectorOptions(
            base_options=base, min_detection_confidence=0.5
        )
        rgb = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2RGB)
        with vision.FaceDetector.create_from_options(opts) as detector:
            mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=rgb)
            results = detector.detect(mp_image)
        return self._mp_boxes_from_results(results, frame_bgr)

    def _mp_boxes_from_results(self, results, frame_bgr):
        """把 mediapipe 检测结果转成像素框列表 [(x, y, w, h), ...]。

        兼容两种 API 的框结构：
        - Tasks API（mediapipe >= 1.0）：detection.bounding_box 已是像素绝对坐标
        - solutions API（mediapipe < 1.0）：detection.location_data.relative_bounding_box 是 normalized
        """
        boxes = []
        detections = getattr(results, "detections", None) or []
        h, w = frame_bgr.shape[:2]
        for det in detections:
            # Tasks API：像素绝对坐标
            bb = getattr(det, "bounding_box", None)
            if bb is not None and hasattr(bb, "origin_x"):
                x, y = int(bb.origin_x), int(bb.origin_y)
                bw, bh = int(bb.width), int(bb.height)
            else:
                # solutions API：normalized → 像素
                rel = getattr(getattr(det, "location_data", None), "relative_bounding_box", None)
                if rel is None:
                    continue
                x = int(rel.xmin * w)
                y = int(rel.ymin * h)
                bw = int(rel.width * w)
                bh = int(rel.height * h)
            boxes.append((x, y, bw, bh))
        return boxes

    @staticmethod
    def _mp_get_model_path():
        """定位 mediapipe 人脸检测模型 (.tflite)，找不到则自动下载一次到缓存目录。

        返回模型路径或 None。查找顺序：
          1. 仓库 assets/mediapipe/face_detection_full_range.tflite（若已捆绑）
          2. 仓库 assets/models/face_detection_full_range.tflite
          3. ~/.cache/easycut/mediapipe/face_detection_full_range.tflite
          4. 自动下载到上述缓存目录（一次性）
        """
        import os
        repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        cache_dir = os.path.join(os.path.expanduser("~"), ".cache", "easycut", "mediapipe")
        candidates = [
            os.path.join(repo_root, "assets", "mediapipe", "face_detection_full_range.tflite"),
            os.path.join(repo_root, "assets", "models", "face_detection_full_range.tflite"),
            os.path.join(cache_dir, "face_detection_full_range.tflite"),
        ]
        for c in candidates:
            if os.path.isfile(c):
                return c
        # 自动下载一次到缓存
        try:
            import urllib.request
            os.makedirs(cache_dir, exist_ok=True)
            dest = os.path.join(cache_dir, "face_detection_full_range.tflite")
            url = "https://storage.googleapis.com/mediapipe-assets/face_detection_full_range.tflite"
            urllib.request.urlretrieve(url, dest)
            return dest if os.path.isfile(dest) else None
        except Exception as e:
            logger.warning(f"mediapipe 人脸模型下载失败: {e}")
            return None

    def _detect_faces_haar(self, frame_bgr):
        """Haar 级联人脸检测（降级路径），返回像素框列表 [(x, y, w, h), ...]。"""
        import cv2
        cascade_path = cv2.data.haarcascades + 'haarcascade_frontalface_default.xml'
        face_cascade = cv2.CascadeClassifier(cascade_path)
        gray = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2GRAY)
        faces = face_cascade.detectMultiScale(gray, 1.3, 5, minSize=(30, 30))
        return [tuple(map(int, f)) for f in faces]

    def _extract_audio_features(self, video_path: str, scene: SceneInfo):
        import re
        cmd = [
            "ffmpeg", "-v", "quiet", "-i", video_path,
            "-ss", str(scene.start_time), "-t", str(scene.duration),
            "-af", "volumedetect", "-f", "null", "-"
        ]
        result = subprocess.run(cmd, capture_output=True, text=True)
        output = result.stdout + result.stderr
        m = re.search(r"mean_volume:\s*(-?\d+\.?\d*)", output)
        if m:
            scene.avg_audio_level = float(m.group(1))
        scene.has_speech = scene.avg_audio_level > -35

    def _extract_thumbnail(self, video_path: str, scene: SceneInfo, index: int) -> str:
        thumb_dir = Path(tempfile.gettempdir()) / "soe_editor_thumbs"
        thumb_dir.mkdir(exist_ok=True)
        thumb_path = str(thumb_dir / f"scene_{index:04d}.jpg")
        subprocess.run([
            "ffmpeg", "-v", "quiet", "-ss", str(scene.midpoint),
            "-i", video_path, "-vframes", "1", "-q:v", "5",
            "-s", "320x180", thumb_path, "-y"
        ], capture_output=True)
        return thumb_path
