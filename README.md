# Real-Time Cyber-Physical Digital Twin Platform for Structural Bending Tests

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-3776AB.svg)](https://www.python.org/)
[![GUI: PyQt6 + PyVista](https://img.shields.io/badge/GUI-PyQt6%20%2B%20PyVista-2ECC71.svg)](requirements.txt)

An open-source, interactive **Cyber-Physical Digital Twin (DT)** workbench for real-time structural bending tests and mechanics-of-materials education. Built upon a **State-Based Modular Engine**, the platform integrates 3D isoparametric hexahedral Finite Element Modeling (FEM), Multi-State Dual-Subspace Reduced-Order Modeling (**Dual-ROM**), live 5-channel Arduino sensor telemetry, autonomous boundary-condition classification, and real-time 3D/2D/1D structural response visualization.

![Software Architecture](docs/Fig1_Software_Architecture.png)

---

## System Architecture

The application enforces an offline–online computational decomposition coordinated by a central in-memory state orchestrator across **three primary modules and one verification sub-module**:

| Module | Name | Core Capabilities |
| :--- | :--- | :--- |
| **Module 1** | **Offline Preparation Studio** | 3D structured hexahedral meshing (`Hexa8` / `Hexa20`), variationally consistent transverse line loads (1:1 trapezoidal / 1:4:1 Simpson), FEM validation, POD-Galerkin Dual-ROM basis extraction, and Multi-State ROM Bank serialization (`.pkl`). |
| **Sub-Module 1.1** | **Parametric ROM Visualizer** | Offline verification studio coupled to Module 1 for interactive load/position sweeping across stored boundary conditions, with synchronized 3D, 2D (Front, Top, Section), and 1D deflection/stress plots. |
| **Module 2** | **Physical Sensor Calibration Bay** | Asynchronous UART (`115200` baud) interface to the Arduino rig; quarter-bridge Wheatstone Amplification Factor (`AF`) computation, load-cell deadweight calibration, sensor taring, and laser position reference alignment. |
| **Module 3** | **Online Digital Twin Monitor** | Real-time telemetry ingestion, autonomous boundary-condition state classification (`Cantilever`, `Simply Supported`, `Fixed-Fixed`), sub-millisecond Dual-ROM full-field displacement and Cauchy stress recovery, virtual strain probes, and Factor of Safety (FS) monitoring. |

---

## Repository Structure

```text
DT-for-Structure-Bending-Test/
├── src/
│   ├── DigitalTwin_Structural_Bending.py       # Main PyQt6 / PyVista Digital Twin application
│   ├── CSE IMAGE.png                           # Application header & splash logo
│   └── CSE IMAGE.ico                           # Windows executable icon
├── firmware/
│   ├── DT_Sensor_Node_Pololu_VL53L1X/          # Arduino firmware (Pololu VL53L1X library)
│   └── DT_Sensor_Node_Adafruit_VL53L1X/        # Arduino firmware (Adafruit VL53L1X library)
├── docs/
│   ├── Instructor_Manual.pdf                   # Instructor Guide (FEM, ROM Library & Verification)
│   ├── Instructor_Manual.doc                   # Editable Word version of Instructor Manual
│   ├── Student_Manual.pdf                      # Student Guide (Wiring, Arduino, Calibration & Live DT)
│   ├── Student_Manual.doc                      # Editable Word version of Student Manual
│   ├── Fig1_Software_Architecture.png          # State-Based Modular Engine diagram
│   ├── Fig_MultiState_ROM_Bank.png             # Multi-State Dual-ROM workflow diagram
│   └── Fig_Hardware_Wiring.png                 # 5-Channel cyber-physical wiring schematic
├── app/
│   ├── build_app.bat                           # One-click Windows PyInstaller build script
│   └── StructuralBendingDigitalTwin.spec       # PyInstaller specification file
├── requirements.txt                            # Python runtime dependencies
├── CITATION.cff                                # Machine-readable citation metadata
├── LICENSE                                     # MIT License
└── README.md                                   # Project overview & quick start
```

---

## Quick Start

### 1. Run from Python Source

Python **3.10 or newer** is recommended.

```bash
# Clone the repository
git clone https://github.com/soepyaeaung13579-cyber/DT-for-Structure-Bending-Test.git
cd DT-for-Structure-Bending-Test

# Create and activate a virtual environment (recommended)
python -m venv .venv
# Windows:
.venv\Scripts\activate
# Linux / macOS:
source .venv/bin/activate

# Install required packages
pip install -r requirements.txt

# Launch the Digital Twin Workbench
python src/DigitalTwin_Structural_Bending.py
```

### 2. Build or Run the Standalone Windows App

To package a standalone Windows executable (no Python installation required on lab computers):

```bat
pip install pyinstaller
cd app
build_app.bat
```

The standalone bundle is created at `app/StructuralBendingDigitalTwin/StructuralBendingDigitalTwin.exe`.
> **Distribution Note:** Because PyInstaller bundles exceed GitHub's 100 MB repository file limit when archived, the compiled binary directory is excluded from Git tracking via `.gitignore`. Upload the zipped `app/StructuralBendingDigitalTwin/` folder as an asset on **GitHub Releases** for direct student downloads.

---

## Cyber-Physical Hardware Setup

![Hardware Wiring Schematic](docs/Fig_Hardware_Wiring.png)

Two ready-to-upload Arduino sketches are provided under [`firmware/`](firmware/) depending on your installed Time-of-Flight library:

1. **Pololu Library (`VL53L1X`):** [`firmware/DT_Sensor_Node_Pololu_VL53L1X/DT_Sensor_Node_Pololu_VL53L1X.ino`](firmware/DT_Sensor_Node_Pololu_VL53L1X/DT_Sensor_Node_Pololu_VL53L1X.ino)
2. **Adafruit Library (`Adafruit_VL53L1X`):** [`firmware/DT_Sensor_Node_Adafruit_VL53L1X/DT_Sensor_Node_Adafruit_VL53L1X.ino`](firmware/DT_Sensor_Node_Adafruit_VL53L1X/DT_Sensor_Node_Adafruit_VL53L1X.ino)

Both sketches stream 5-channel CSV telemetry at **`115200` baud** with header `S1_Raw,S2_Raw,S3_Raw,LoadCell_Raw,Laser_Dist_mm`:

| Channel | Sensor | Interface / Driver | Arduino Pinout | Gain / Notes |
| :---: | :--- | :--- | :--- | :--- |
| **Ch 1** | Left Strain Gauge (`S1`) | `HX711` #1 (Quarter-Bridge) | `DT -> D11`, `SCK -> D10` | `64x` gain |
| **Ch 2** | Mid Strain Gauge (`S2`) | `HX711` #2 (Quarter-Bridge) | `DT -> D9`, `SCK -> D8` | `64x` gain |
| **Ch 3** | Right Strain Gauge (`S3`) | `HX711` #3 (Quarter-Bridge) | `DT -> D7`, `SCK -> D6` | `64x` gain |
| **Ch 4** | Indenter Load Cell | `HX711` #4 (Full-Bridge) | `DT -> D5` (White), `SCK -> D4` (Grey) | `128x` gain (`GND`=Black, `VCC`=Purple) |
| **Ch 5** | TOF400C (`VL53L1X`) | Hardware I²C (`0x29`) | `SDA -> A4` (Red), `SCL -> A5` (Soft Green) | Long-range distance (mm) |

> **Important:** Close the Arduino IDE Serial Monitor before connecting from Module 2 or Module 3 so the COM port is not locked.

---

## User Manuals

Comprehensive commercial-style manuals are included in [`docs/`](docs/):

- **Instructor Manual:** [`docs/Instructor_Manual.pdf`](docs/Instructor_Manual.pdf) ([`.doc`](docs/Instructor_Manual.doc)) — Covers 3D FEM modeling (`Hexa8`/`Hexa20`), FEM validation, Multi-State Dual-ROM library generation & error validation, and offline inspection in Sub-Module 1.1.
- **Student Manual:** [`docs/Student_Manual.pdf`](docs/Student_Manual.pdf) ([`.doc`](docs/Student_Manual.doc)) — Covers step-by-step sensor wiring, Arduino firmware initialization (Pololu & Adafruit versions), Module 2 sensor calibration & taring, Module 3 live Digital Twin connection, and guided structural mechanics experiments.

---

## Citation

If you use this platform, source code, firmware, or manuals in academic research or coursework, please cite this repository (see [`CITATION.cff`](CITATION.cff) for machine-readable metadata):

```bibtex
@software{aung2026dt_bending,
  author  = {Aung, Soe Pyae and {CSE Lab}},
  title   = {Real-Time Cyber-Physical Digital Twin Platform for Structural Bending Tests},
  version = {1.0.0},
  year    = {2026},
  url     = {https://github.com/soepyaeaung13579-cyber/DT-for-Structure-Bending-Test}
}
```

### Related Foundational Work

The offline Dual-Subspace Reduced-Order Modeling core builds upon our prior Dual-ROM framework:

```bibtex
@software{cselab2026dual_rom,
  author  = {{CSE Lab}},
  title   = {Dual-Field Reduced-Order Modeling for Static Loading Agnostic Online Simulation with Zero Boundary Stress Reconstruction Error},
  year    = {2026},
  url     = {https://github.com/soepyaeaung13579-cyber/Dual-ROM}
}
```

---

## License

This project is released under the **MIT License**. See [LICENSE](LICENSE) for full details.
