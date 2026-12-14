@echo off
REM ============================================================
REM  康复科治疗师科室综合管理技能 - 一键安装脚本 (Windows)
REM  功能：从 GitHub 拉取技能，并部署到个人技能目录，立即可用
REM  用法：双击运行，或在 cmd 中执行 install.bat
REM  网络策略：先尝试默认网络，失败后自动降级直连重试
REM ============================================================
setlocal enabledelayedexpansion

set "REPO_URL=https://github.com/GX123-321/symmetrical-octo-tribble.git"
set "SKILL_NAME=rehab-therapist-management"
set "TARGET_DIR=%USERPROFILE%\.workbuddy\skills"

echo.
echo ============================================================
echo   康复科治疗师科室综合管理技能 - 一键安装
echo ============================================================
echo.

REM --- 检查 git 是否可用 ---
where git >nul 2>nul
if errorlevel 1 (
    echo [错误] 未检测到 git，请先安装 Git：https://git-scm.com/
    pause
    exit /b 1
)

REM --- 创建临时目录 ---
set "TMP_DIR=%TEMP%\%SKILL_NAME%-install"
if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%"

set "CLONE_OK=0"

echo [1/3] 正在从 GitHub 拉取技能...

REM --- 尝试 1：默认网络 ---
echo       尝试 1/2：使用默认网络...
git clone --depth 1 "%REPO_URL%" "%TMP_DIR%" >nul 2>nul
if !errorlevel! equ 0 set "CLONE_OK=1"

REM --- 尝试 2：直连（绕过代理）---
if "!CLONE_OK!"=="0" (
    echo       默认网络失败，尝试 2/2：直连...
    if exist "%TMP_DIR%" rmdir /s /q "%TMP_DIR%"
    set "HTTP_PROXY="
    set "HTTPS_PROXY="
    set "http_proxy="
    set "https_proxy="
    git clone --depth 1 "%REPO_URL%" "%TMP_DIR%" >nul 2>nul
    if !errorlevel! equ 0 set "CLONE_OK=1"
)

if "!CLONE_OK!"=="0" (
    echo [错误] 拉取失败，请检查网络或代理设置。
    echo        手动方案：
    echo          1. 浏览器打开 %REPO_URL%
    echo          2. 下载 ZIP 后解压，将 .workbuddy\skills\%SKILL_NAME% 目录
    echo             复制到 %TARGET_DIR%\ 下即可
    pause
    exit /b 1
)
echo       拉取成功。

echo [2/3] 正在部署到个人技能目录...
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

if exist "%TARGET_DIR%\%SKILL_NAME%" (
    echo       检测到已存在旧版本，正在覆盖更新...
    rmdir /s /q "%TARGET_DIR%\%SKILL_NAME%"
)

xcopy /e /i /q "%TMP_DIR%\.workbuddy\skills\%SKILL_NAME%" "%TARGET_DIR%\%SKILL_NAME%" >nul
if errorlevel 1 (
    echo [错误] 部署失败，请检查目录权限。
    pause
    exit /b 1
)
echo       部署成功。

echo [3/3] 清理临时文件...
rmdir /s /q "%TMP_DIR%"
echo       完成。

echo.
echo ============================================================
echo   安装完成！
echo   技能位置：%TARGET_DIR%\%SKILL_NAME%
echo.
echo   使用方法：在 WorkBuddy 对话中用自然语言触发，例如：
echo     - 帮我建一个 PT 组治疗师台账
echo     - 生成这个月的月度质控报表
echo     - 安排实习生下个月的轮转计划
echo     - 统计各组治疗工作量与收入的同期环比对比
echo ============================================================
echo.
pause
endlocal
