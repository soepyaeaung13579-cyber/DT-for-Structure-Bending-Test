@echo off
setlocal
echo ========================================================================
echo   Building Structural Bending Digital Twin Standalone Application
echo ========================================================================
echo.

cd /d "%~dp0"

python -m PyInstaller --noconfirm --clean --distpath "." --workpath ".\build" "StructuralBendingDigitalTwin.spec"
if errorlevel 1 (
    echo.
    echo [ERROR] PyInstaller build failed. Ensure PyInstaller and requirements.txt are installed.
    pause
    exit /b 1
)

if exist ".\build" rmdir /s /q ".\build"

echo.
echo ========================================================================
echo   Build complete!
echo   Executable: app\StructuralBendingDigitalTwin\StructuralBendingDigitalTwin.exe
echo ========================================================================
pause
