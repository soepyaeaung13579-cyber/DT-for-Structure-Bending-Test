# -*- mode: python ; coding: utf-8 -*-
import os

# Force PyInstaller hooks (qtpy, pyvistaqt, matplotlib) to target PyQt6
os.environ['QT_API'] = 'pyqt6'

a = Analysis(
    ['../src/DigitalTwin_Structural_Bending.py'],
    pathex=[],
    binaries=[],
    datas=[('../src/CSE IMAGE.png', '.')],
    hiddenimports=[
        'PyQt6',
        'PyQt6.sip',
        'PyQt6.QtCore',
        'PyQt6.QtGui',
        'PyQt6.QtWidgets',
        'PyQt6.QtOpenGL',
        'PyQt6.QtOpenGLWidgets',
        'qtpy',
        'pyvistaqt',
        'serial.tools.list_ports',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=['PyQt5', 'PySide2', 'PySide6', 'tkinter'],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='StructuralBendingDigitalTwin',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon='../src/CSE IMAGE.ico',
)
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=True,
    upx_exclude=[],
    name='StructuralBendingDigitalTwin',
)
