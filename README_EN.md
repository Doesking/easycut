# EasyCut v2.9

**AI-powered video editing platform** — an all-in-one solution for corporate promotional videos.

[![Python](https://img.shields.io/badge/Python-3.9+-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.100+-green.svg)](https://fastapi.tiangolo.com/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> 🇨🇳 中文版见 [README.md](./README.md) · Design system: [DESIGN.md](./DESIGN.md)

## ✨ Features

### 🎬 Smart Video Editing
- **8-stage auto pipeline**: style parse → video analysis → content classification → scoring & selection → edit plan → music → overlays → color grade → render
- **6 professional templates**: Party promo, conference, visit, study, landscape, promo video
- **Multi-format export**: MP4, MOV, CapCut (Jianying) XML, EDL

### 🎨 Professional Color Grading
- **25 color presets** incl. traditional filters + 3D LUTs
- **5 cinematic film-style LUTs**
- **Custom LUT upload** (.cube)
- **Live LUT preview**

### 📸 Smart Photo Retouch
- **30+ retouch presets** (landscape / portrait / food / architecture…)
- **Face beauty**: smart skin smoothing, whitening, slim face
- **Background removal**: one-click cutout
- **AI enhancement**: auto crop, auto level, lens correction

### 📝 AI Script Planning
- **Auto script generation** from a topic
- **Detailed shot plans**: per-scene script, camera design, narration
- **Multiple styles**: formal, warm narrative, energetic, documentary

### 🎵 Audio Processing
- **BGM mixing** with auto style matching
- **Volume control** per track
- **Whisper-based subtitle generation**

## 🚀 Quick Start

### Requirements
- Python 3.9+
- FFmpeg
- ~2GB disk (LUTs + temp files)

### One-command launch (recommended)

**Single entry point**: `web_server.py`. Choose one:

| Platform | Command |
|---|---|
| macOS / Linux | Double-click `EasyCut.command`, or `bash EasyCut.command` |
| Windows | Double-click `EasyCut.bat`, or `EasyCut.bat` |
| Universal | `python web_server.py` |

The script auto-checks deps, finds a free port (default 9090, +1 if busy), and opens the browser.

### Install from scratch

```bash
git clone https://github.com/Doesking/easycut.git
cd easycut
python -m venv venv
source venv/bin/activate   # macOS/Linux  (venv\Scripts\activate on Windows)
pip install -r requirements.txt
python scripts/generate_luts.py   # optional, before first LUT use
python web_server.py
```

Open **http://127.0.0.1:9090/** in your browser.

## 📁 Project Structure

```
easycut/
├── agent_api.py          # CLI entry + FastAPI HTTP service
├── skill.py              # Skill entry
├── web_server.py         # Web UI server
├── config.yaml           # Global config
├── requirements.txt      # Python deps
├── core/                 # Core engine
│   ├── pipeline.py       # Main pipeline
│   ├── color_grade.py    # Color grading
│   ├── photo_enhancer.py # Photo enhancement
│   ├── face_enhancer.py  # Face beauty
│   ├── bg_remover.py     # Background removal
│   ├── subtitle.py       # Subtitle generation
│   └── ...
├── assets/luts/          # LUT files (*.cube)
├── templates/            # Video template configs
├── ui_redesign/          # UI design files
└── examples/             # Usage examples
```

## 🎯 Usage

### CLI
```bash
python agent_api.py --list-tones
python agent_api.py video.mp4 --template conference --tone ysjf_cinematic_film
python agent_api.py video.mp4 --lut /path/to/custom.cube
python agent_api.py photo.jpg --photo-preset landscape
```

### Web UI
1. **Video** — pick template → upload video → choose color style → "Start AI Edit"
2. **Photo** — upload photo → choose preset → adjust → export
3. **Script** — enter topic → choose category/style → AI generates shot plan

## 🎨 LUT Presets

**Traditional (8)**: `vivid`, `cinema`, `vintage`, `cool_tone`, `warm_tone`, `bw`, `high_contrast`, `soft`
**Cinematic (5)**: `ysjf_cinematic_film`, `ysjf_teal_orange`, `ysjf_golden_hour`, `ysjf_moody_cinematic`, `ysjf_vintage_film`
**General (6)**: `landscape`, `portrait`, `vlog`, `dark_moody`, `warm_sunset`, `bw_noir`

## 🤝 Contributing

PRs and issues welcome. See [CONTRIBUTING](./.github/CONTRIBUTING.md) if present; otherwise fork → branch → commit → PR.

## 📄 License

MIT. See [LICENSE](./LICENSE).

## 📧 Contact

- GitHub: [@Doesking](https://github.com/Doesking)
- Issues: [open an issue](https://github.com/Doesking/easycut/issues)

---

**EasyCut** — make video editing simpler, more professional, more efficient!
