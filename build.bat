@echo off
setlocal
set OUT_DIR=dist
set OUT_FILE=%OUT_DIR%\OreliaResourcePack.zip

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
if exist "%OUT_FILE%" del "%OUT_FILE%"

powershell -NoProfile -Command ^
  "Compress-Archive -Path 'assets','pack.mcmeta','pack.png' -DestinationPath '%OUT_FILE%'"

echo Built %OUT_FILE%
endlocal
