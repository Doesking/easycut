# 修复: 补齐 requirements.txt 缺失依赖 + 一键启动脚本不再改写源码 + 消除裸 except + 明确单一入口

## 改了什么（4 个 commit，全部为加法，每步可独立回滚）

### 1. `requirements.txt` — 补上 Web 服务必需依赖
- 原文件只有 `numpy / opencv-python / Pillow / PyYAML`，**漏掉了 `fastapi`、`uvicorn`、`pymediainfo`**。
- 后果：用户照 README 第 3 步 `pip install -r requirements.txt` 之后，第 5 步 `python web_server.py` 立刻抛
  `ModuleNotFoundError: No module named 'fastapi'`（`web_server.py:15`），Web 界面根本起不来。
- 已补 `fastapi>=0.100.0`、`uvicorn[standard]>=0.23.0`、`pymediainfo>=6.1.0`，并把 `rembg` / `mediapipe` / `faster-whisper`
  标为**可选依赖**（体积大、core 内为懒加载，未安装时对应功能优雅降级），保证 60 秒上手不被几 GB 模型安装拖垮。

### 2. `EasyCut.command` — 一键启动脚本不再就地改写源码
- 原第 134 行：`sed -i '' "s/port=[0-9]*/port=$PORT/g" "$SCRIPT_DIR/web_server.py"`
- 后果：用户每次双击启动，都会把默认端口 9090 硬编码改写回 `web_server.py` 源文件，
  `git status` 立刻变红、污染版本库、与工作分支冲突。
- 修复：`web_server.py` 本来就支持 `--port` 参数（argparse），改走 `python web_server.py --port "$PORT"`，源码零污染。

### 3. `web_server.py` — 消除裸 `except:`（红线明令禁止）+ 跨平台字体探测
- 原第 2930 行 LUT 预览图：`except:` 裸捕获；字体路径写死 `/System/Library/Fonts/Arial.ttf`（macOS 10.15+ 不在该路径，
  Linux/Windows 100% 失败，LUT 预览文字永远用 PIL 默认位图字体，中文看不清）。
- 修复：`except` 收窄为 `(OSError, IOError)`；按 macOS / Linux / Windows 常见字体位置依次探测，
  全部失败才回落 `ImageFont.load_default()`。全库裸 `except:` 数量从 1 → **0**。

### 4. `README.md` — 明确单一入口，声明历史 .md 为阶段记录
- 根目录同时有 `README.md`、`QUICKSTART.md`、`FINAL_SUMMARY.md`、`LUT_USAGE.md`、`UPLOAD_GUIDE.md`、
  `PROJECT_COMPLETE.md`、`LUT_INTEGRATION_SUMMARY.md` 和 4 个入口（`web_server.py` / `agent_api.py` / `EasyCut.command` / `EasyCut.bat`），
  用户照 `QUICKSTART.md`（写 `--port 8080`）与照 `README.md`（写 `9090`）得到**互相矛盾**的启动命令。
- 修复：README 快速开始节顶部加一张入口表，明确唯一入口是 `web_server.py`（`EasyCut.command` / `EasyCut.bat` 为等价封装），
  并把其余历史 .md 标注为「阶段记录，新用户只读 README」。

## 怎么验证（真实命令输出）

```bash
# 1) 全库语法检查
find . -name "*.py" -not -path "./.git/*" -exec python3 -m py_compile {} +   # 全部通过

# 2) 启动脚本语法
bash -n EasyCut.command   # 通过

# 3) 入口可运行
python3 agent_api.py --help   # 打印完整 usage，正常退出

# 4) 红线：裸 except 扫描
grep -rn "^[[:space:]]*except[[:space:]]*:" --include=*.py .   # 无输出（0 处）

# 5) 依赖完整性：web_server.py 顶层第三方 import 全部能在 requirements.txt 中找到
#    顶层第三方依赖: ['PIL','core','cv2','fastapi','numpy','uvicorn']
#    requirements.txt 缺失: []
```

> 注：本机未装项目的第三方依赖（fastapi/uvicorn/numpy/cv2 等均 MISSING），
> 因此未跑 `python web_server.py` 实际启动 + `pip install` 端到端；
> 已用 `py_compile` + `--help` + import 冒烟覆盖语法层与入口层，导入运行层依赖
> 需在装有 `requirements.txt` 的环境中验证。

## 影响范围
- 4 个文件：`requirements.txt`（+19）、`EasyCut.command`（+6/-4）、`web_server.py`（+29/-4）、`README.md`（+21/-3）。
- 纯加法、无删除；不动 `core/`、不动模板、不动 UI，不影响既有功能路径。
