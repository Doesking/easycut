@echo off
chcp 65001 >nul
title EasyCut 易剪辑 v2.9 启动器

echo ══════════════════════════════════════════════════════════════
echo           🎬 EasyCut 易剪辑 v2.9 启动器
echo          AI 智能视频剪辑 · 一键启动 · 即开即用
echo ══════════════════════════════════════════════════════════════
echo.

:: 获取脚本所在目录
cd /d "%~dp0"

:: 检查 Python
echo [EasyCut] 检查 Python 环境...
where python >nul 2>nul
if errorlevel 1 (
    echo [EasyCut] 错误: 未找到 Python！请先安装 Python 3.9+
    echo [EasyCut] 下载地址: https://www.python.org/downloads/
    echo [EasyCut] 安装时请勾选 "Add Python to PATH"
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo [EasyCut] Python %PYTHON_VERSION% ✓

:: 检查 FFmpeg（平台化指引）
echo [EasyCut] 检查 FFmpeg 环境...
where ffmpeg >nul 2>nul
if errorlevel 1 (
    echo [EasyCut] 警告: 未找到 FFmpeg，视频处理功能将受限
    echo [EasyCut] 安装方法（任选其一）:
    echo [EasyCut]   1) winget install ffmpeg     （Win10 1709+ 推荐）
    echo [EasyCut]   2) 官方下载: https://ffmpeg.org/download.html
    echo [EasyCut]      （Windows 也可用静态版: https://www.gyan.dev/ffmpeg/builds/）
    echo [EasyCut] 安装后请重新双击本脚本。
) else (
    echo [EasyCut] FFmpeg ✓
)

:: 虚拟环境：已存在且 python 可用则跳过重建，否则才创建
if exist "venv\Scripts\python.exe" (
    venv\Scripts\python.exe --version >nul 2>nul
    if errorlevel 1 (
        echo [EasyCut] 检测到不完整的虚拟环境，正在重建...
        rmdir /s /q venv
        echo [EasyCut] 正在创建虚拟环境...
        python -m venv venv
        if errorlevel 1 (
            echo [EasyCut] 错误: 创建虚拟环境失败！
            echo [EasyCut] 请尝试手动执行: python -m venv venv
            pause
            exit /b 1
        )
        echo [EasyCut] 虚拟环境创建成功 ✓
    ) else (
        echo [EasyCut] 虚拟环境已存在，跳过创建 ✓
    )
) else (
    echo [EasyCut] 首次运行，正在创建虚拟环境...
    python -m venv venv
    if errorlevel 1 (
        echo [EasyCut] 错误: 创建虚拟环境失败！
        echo [EasyCut] 请尝试手动执行: python -m venv venv
        pause
        exit /b 1
    )
    echo [EasyCut] 虚拟环境创建成功 ✓
)

:: 激活虚拟环境
call venv\Scripts\activate.bat

:: 检查依赖：已装齐则跳过 pip install，实现快速二次启动
echo [EasyCut] 检查依赖包...
venv\Scripts\python.exe -c "import fastapi, uvicorn, cv2, yaml" >nul 2>nul
if errorlevel 1 (
    echo [EasyCut] 正在安装依赖（首次运行需要下载，请稍候）...
    venv\Scripts\python.exe -m pip install -r requirements.txt --quiet --disable-pip-version-check
    if errorlevel 1 (
        echo [EasyCut] 默认源安装失败，尝试阿里云镜像...
        venv\Scripts\python.exe -m pip install -r requirements.txt --quiet --index-url https://mirrors.aliyun.com/pypi/simple/
        if errorlevel 1 (
            echo [EasyCut] 错误: 依赖安装失败！
            echo [EasyCut] 请手动执行以下命令后重试:
            echo [EasyCut]   venv\Scripts\python.exe -m pip install -r requirements.txt
            echo [EasyCut] 若网络受限，可改用镜像源:
            echo [EasyCut]   venv\Scripts\python.exe -m pip install -r requirements.txt --index-url https://mirrors.aliyun.com/pypi/simple/
            pause
            exit /b 1
        )
    )
    echo [EasyCut] 依赖安装完成 ✓
) else (
    echo [EasyCut] 依赖包已就绪，跳过安装 ✓
)

:: 创建目录
echo [EasyCut] 检查目录结构...
if not exist "uploads" mkdir uploads
if not exist "output" mkdir output
if not exist "assets\music" mkdir assets\music
if not exist "uploads\covers" mkdir uploads\covers
if not exist "uploads\logos" mkdir uploads\logos
if not exist "uploads\luts" mkdir uploads\luts
echo [EasyCut] 目录结构就绪 ✓

:: 启动服务
echo.
echo ══════════════════════════════════════════════════════════════
echo   🌐 服务地址: http://127.0.0.1:9090
echo   📱 支持浏览器: Chrome / Edge / Firefox
echo   ⏹️  停止服务: 关闭此窗口
echo ══════════════════════════════════════════════════════════════
echo.

:: 延迟打开浏览器
start /b cmd /c "timeout /t 3 >nul && start http://127.0.0.1:9090"

:: 启动服务器（用 venv 里的 python，避免依赖装错环境）
venv\Scripts\python.exe web_server.py

:: 服务器退出后
echo.
echo [EasyCut] EasyCut 服务已停止
pause
