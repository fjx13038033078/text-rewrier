@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

cd /d "%~dp0"

:: =========================
:: CONFIG
:: =========================
set "MODEL=qwen3-rewriter-20260511-0338-Q4_K_M.gguf"

set "MODEL_URL_MIRROR=https://hf-mirror.com/skskk/text-rewriter/resolve/main/qwen3-rewriter-20260511-0338-Q4_K_M.gguf"
set "MODEL_URL_FALLBACK=https://huggingface.co/skskk/text-rewriter/resolve/main/qwen3-rewriter-20260511-0338-Q4_K_M.gguf"

set "PREFERRED_DIR=llama-b8783-bin-win-cuda-12.4-x64"
set "AUTO_ZIP=llama-b8783-bin-win-cuda-12.4-x64.zip"

set "AUTO_URL_MIRROR=https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b8783/llama-b8783-bin-win-cuda-12.4-x64.zip"
set "AUTO_URL_FALLBACK=https://github.com/ggml-org/llama.cpp/releases/download/b8783/llama-b8783-bin-win-cuda-12.4-x64.zip"

set "AUTO_TMP=__llama_auto_tmp"
set "LLAMA_SERVER="

:: =========================
:: CHECK MODEL
:: =========================
if not exist "%MODEL%" (
    echo [WARN] Model missing: %MODEL%
    echo [INFO] Downloading model...
    call :download_model
)

if not exist "%MODEL%" (
    echo [ERROR] Model download failed.
    pause
    exit /b 1
)

:: =========================
:: FIND LLAMA SERVER
:: =========================
call :scan_llama

if not defined LLAMA_SERVER (
    echo [WARN] llama-server.exe not found.
    echo [INFO] Downloading CUDA build...
    call :install_llama
)

if not defined LLAMA_SERVER (
    echo [ERROR] llama-server.exe still missing.
    pause
    exit /b 1
)

:: remove accidental quotes
set "LLAMA_SERVER=%LLAMA_SERVER:"=%"

echo.
echo [INFO] Found llama-server:
echo %LLAMA_SERVER%
echo.
echo [INFO] Starting GPU server...
echo.

start "" http://127.0.0.1:8181

call "%LLAMA_SERVER%" ^
  -m "%MODEL%" ^
  --host 127.0.0.1 ^
  --port 8181 ^
  --path . ^
  -ngl 99 ^
  --ctx-size 4096 ^
  --threads 8 ^
  --reasoning off ^
  --reasoning-format none

pause
exit /b 0

:: =========================
:: FIND LOCAL LLAMA SERVER
:: =========================
:scan_llama
set "LLAMA_SERVER="

if exist "%~dp0%PREFERRED_DIR%\llama-server.exe" (
    set "LLAMA_SERVER=%~dp0%PREFERRED_DIR%\llama-server.exe"
    goto :eof
)

if exist "%~dp0llama-server.exe" (
    set "LLAMA_SERVER=%~dp0llama-server.exe"
    goto :eof
)

for /d %%D in ("%~dp0*") do (
    if exist "%%~fD\llama-server.exe" (
        set "LLAMA_SERVER=%%~fD\llama-server.exe"
        goto :eof
    )
)

for /r "%~dp0" %%F in (llama-server.exe) do (
    if exist "%%~fF" (
        set "LLAMA_SERVER=%%~fF"
        goto :eof
    )
)

goto :eof

:: =========================
:: DOWNLOAD MODEL
:: =========================
:download_model
where curl.exe >nul 2>nul
if %errorlevel% NEQ 0 (
    echo [ERROR] curl.exe not found.
    goto :eof
)

curl.exe -L "%MODEL_URL_MIRROR%" -o "%MODEL%"
if %errorlevel% EQU 0 goto :eof

echo [WARN] Mirror failed, trying official...
curl.exe -L "%MODEL_URL_FALLBACK%" -o "%MODEL%"

goto :eof

:: =========================
:: DOWNLOAD LLAMA CUDA BUILD
:: =========================
:install_llama
if exist "%AUTO_ZIP%" del /f /q "%AUTO_ZIP%" >nul 2>nul
if exist "%AUTO_TMP%" rmdir /s /q "%AUTO_TMP%" >nul 2>nul

where curl.exe >nul 2>nul
if %errorlevel% NEQ 0 (
    echo [ERROR] curl.exe not found.
    goto :eof
)

curl.exe -L "%AUTO_URL_MIRROR%" -o "%AUTO_ZIP%"
if %errorlevel% NEQ 0 (
    echo [WARN] Mirror failed, trying official...
    curl.exe -L "%AUTO_URL_FALLBACK%" -o "%AUTO_ZIP%"
)

if not exist "%AUTO_ZIP%" (
    echo [ERROR] Download failed.
    goto :eof
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "Expand-Archive -LiteralPath '%AUTO_ZIP%' -DestinationPath '%AUTO_TMP%' -Force"

for /r "%AUTO_TMP%" %%F in (llama-server.exe) do (
    xcopy "%%~dpF" "%PREFERRED_DIR%\" /E /I /Y >nul
    set "LLAMA_SERVER=%~dp0%PREFERRED_DIR%\llama-server.exe"
    goto :cleanup
)

:cleanup
if exist "%AUTO_ZIP%" del /f /q "%AUTO_ZIP%" >nul 2>nul
if exist "%AUTO_TMP%" rmdir /s /q "%AUTO_TMP%" >nul 2>nul

goto :eof