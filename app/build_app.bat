@echo off
setlocal EnableExtensions
echo ========================================================================
echo   Building Structural Bending Digital Twin Standalone Application
echo ========================================================================
echo.

cd /d "%~dp0"

REM Force QtPy / PyVistaQt / Matplotlib to use PyQt6 during analysis and build
set "QT_API=pyqt6"

REM 1. Locate a working Python 3 interpreter (prefer active python, then py launcher 3.13/3.12/3.11/3.10)
set "PY_CMD="
where python >nul 2>&1
if not errorlevel 1 (
    python -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1
    if not errorlevel 1 set "PY_CMD=python"
)

if "%PY_CMD%"=="" (
    for %%V in (3.13 3.12 3.11 3.10) do (
        if "%PY_CMD%"=="" (
            py -%%V -c "import sys" >nul 2>&1
            if not errorlevel 1 set "PY_CMD=py -%%V"
        )
    )
)

if "%PY_CMD%"=="" (
    echo [ERROR] Python 3.10 - 3.13 was not found on PATH.
    echo         Please install Python 3.12 or 3.13 from https://www.python.org/downloads/
    echo         and check "Add python.exe to PATH".
    pause
    exit /b 1
)

echo [INFO] Using Python interpreter:
%PY_CMD% --version
%PY_CMD% -c "import sys; print('       Path:', sys.executable)"

REM Warn if Python >= 3.14 where PyQt6 binary wheels may fail to build from source
%PY_CMD% -c "import sys; raise SystemExit(1 if sys.version_info >= (3, 14) else 0)" >nul 2>&1
if errorlevel 1 (
    echo.
    echo [WARNING] Python 3.14+ detected. PyQt6 / VTK pre-built binary wheels may not
    echo           be available yet. Python 3.11 - 3.13 is strongly recommended.
    echo.
)

REM 2. Check and install required libraries (using pre-built binary wheels for PyQt6)
echo.
echo [INFO] Checking required libraries (PyQt6, PyVista, VTK, SciPy, PyInstaller)...
%PY_CMD% -c "import PyQt6.QtWidgets, PyQt6.sip, qtpy, pyvista, pyvistaqt, vtk, numpy, scipy, matplotlib, serial, PyInstaller" >nul 2>&1
if errorlevel 1 (
    echo [INFO] Missing one or more dependencies. Installing pre-built wheels...
    %PY_CMD% -m pip install --upgrade pip
    %PY_CMD% -m pip install --only-binary=PyQt6,PyQt6-Qt6,PyQt6-sip --prefer-binary -r "..\requirements.txt" pyinstaller
    if errorlevel 1 (
        echo.
        echo [ERROR] Failed to install required packages ^(including PyQt6^).
        echo         Common fixes:
        echo           1. Use Python 3.11, 3.12, or 3.13 ^(64-bit Windows^).
        echo           2. Ensure internet access to PyPI or run inside an activated venv:
        echo                python -m pip install --upgrade pip
        echo                python -m pip install --only-binary=:all: PyQt6 PyQt6-Qt6 PyQt6-sip
        echo                python -m pip install -r ..\requirements.txt pyinstaller
        pause
        exit /b 1
    )
)

REM Final verification that PyQt6 imports cleanly before PyInstaller runs
%PY_CMD% -c "import os; os.environ['QT_API']='pyqt6'; import PyQt6.QtWidgets, qtpy; print('[INFO] Qt backend verified:', qtpy.API_NAME)"
if errorlevel 1 (
    echo [ERROR] PyQt6 failed to import even after installation.
    pause
    exit /b 1
)

REM 3. Run PyInstaller using the spec file
echo.
echo [INFO] Running PyInstaller...
%PY_CMD% -m PyInstaller --noconfirm --clean --distpath "." --workpath ".\build" "StructuralBendingDigitalTwin.spec"
if errorlevel 1 (
    echo.
    echo [ERROR] PyInstaller build failed.
    pause
    exit /b 1
)

if exist ".\build" rmdir /s /q ".\build"

echo.
echo ========================================================================
echo   Build complete!
echo   Executable: app\StructuralBendingDigitalTwin\StructuralBendingDigitalTwin.exe
echo ========================================================================
if /I not "%~1"=="--nopause" pause
