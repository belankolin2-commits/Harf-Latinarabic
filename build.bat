@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Building Harf Arabic keyboard...
where kmc >nul 2>nul
if %errorlevel%==0 (
  kmc build harf.kpj
) else (
  where npx >nul 2>nul
  if errorlevel 1 (
    echo.
    echo 没找到编译器。请安装 Keyman Developer，或安装 Node.js 后重新运行本脚本。
    echo 详见 README.md 第 1 步。
    pause
    exit /b 1
  )
  call npx -y @keymanapp/kmc build harf.kpj
)
if exist build\harf.kmp (
  echo.
  echo 完成：build\harf.kmp
  echo 双击它即可安装（需要先装 Keyman for Windows）。
  start "" build
) else (
  echo.
  echo 编译失败，请把上面的错误信息发给我。
)
pause
