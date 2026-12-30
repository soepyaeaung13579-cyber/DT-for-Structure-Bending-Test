# Real-Time Cyber-Physical Digital Twin Platform for Structural Bending Tests

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.10–3.13](https://img.shields.io/badge/Python-3.10%E2%80%933.13-3776AB.svg)](https://www.python.org/)
[![GUI: PyQt6 + PyVista](https://img.shields.io/badge/GUI-PyQt6%20%2B%20PyVista-2ECC71.svg)](requirements.txt)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25783550.svg)](https://doi.org/10.5281/zenodo.25783550)
[![Dual-ROM DOI](https://img.shields.io/badge/Dual--ROM%20DOI-10.5281%2Fzenodo.25780843-0A66C2.svg)](https://doi.org/10.5281/zenodo.25780843)

An open-source, interactive **Cyber-Physical Digital Twin (DT)** workbench for real-time structural bending tests and mechanics-of-materials education. Built upon a **State-Based Modular Engine**, the platform integrates 3D isoparametric hexahedral Finite Element Modeling (FEM), Multi-State **Dual-Basis Reduced-Order Modeling** with **Exact Strain-Energy-Norm Greedy Adaptive Snapshot Sampling** ([Dual-ROM v2.0.0](https://doi.org/10.5281/zenodo.25780843)), asynchronous 5-channel Arduino sensor telemetry, autonomous boundary-condition classification, and real-time 3D/2D/1D structural response visualization.

<p align="center">
  <img src="src/Software%20Architecture.png" alt="State-Based Modular Engine Software Architecture" width="680">
</p>

---

## System Architecture

The application enforces an offline–online computational decomposition coordinated by a **Central State Orchestrator** (shared in-memory container holding the Multi-State ROM Bank $\mathcal{S} = \{\mathcal{M}_{\text{Cant}}, \mathcal{M}_{\text{Simply}}, \mathcal{M}_{\text{Fix}}\}$ and calibrated sensor gains/offsets) across **three primary modules and one verification sub-module**:

| Module | Name | Core Capabilities |
| :--- | :--- | :--- |
| **Module 1** | **Offline Preparation Studio** | 3D structured hexahedral meshing (`Hexa8` / `Hexa20`), variationally consistent transverse line loads (1:1 trapezoidal / 1:4:1 Simpson), FEM experimental validation, Exact Strain-Energy-Norm Greedy Adaptive Snapshot Sampling, Dual-Basis displacement/stress extraction ($\mathbf{U} \approx \mathbf{\Phi}_u \mathbf{a}$, $\mathbf{\Sigma} \approx \mathbf{\Phi}_s \mathbf{a}$), and Multi-State ROM Bank serialization (`.pkl`). |
| **Sub-Module 1.1** | **Interactive Visualizer** | Offline verification studio coupled to Module 1 for parametric excitation and multi-planar orthographic slicing (`Isometric`, `YZ`, `XY`, `XZ`) across stored boundary states prior to hardware deployment. |
| **Module 2** | **Sensor Calibration Bay** | Asynchronous UART (`115200` baud) interface to the physical bending rig; quarter-bridge Wheatstone Amplification Factor ($AF_i$) computation, load-cell deadweight calibration ($k_F$), optical TOF reference alignment, and zero-offset taring ($\mathbf{y}_{\text{cal}} = \mathbf{K}_{\text{gain}} \mathbf{y}_{\text{raw}} + \mathbf{y}_{\text{offset}}$). |
| **Module 3** | **Online Digital Twin Monitor** | Real-time 5-channel telemetry acquisition, unladen auto-tare drift suppression ($|F| < 0.5\text{ N}$), autonomous strain-polarity boundary-condition classification ($\mathcal{M}^* = \Psi(\varepsilon_1, \varepsilon_2, \varepsilon_3) \in \mathcal{S}$), sub-millisecond Dual-Basis subspace reconstruction, virtual strain probes, and Factor of Safety ($FS = \sigma_{\text{allow}}/\sigma_{\max}$) monitoring. |

---

## Repository Structure

```text
DT-for-Structure-Bending-Test/
├── src/
│   ├── DigitalTwin_Structural_Bending.py       # Main PyQt6 / PyVista Digital Twin application
│   ├── Software Architecture.png               # State-Based Modular Engine architecture diagram
│   ├── Cyber-Physical Hardware Wiring.png      # 5-Channel cyber-physical hardware wiring schematic
│   ├── CSE IMAGE.png                           # Application header & splash logo
│   └── CSE IMAGE.ico                           # Windows executable icon
├── firmware/
│   ├── DT_Sensor_Node_Pololu_VL53L1X/          # Arduino firmware (Pololu VL53L1X library)
│   └── DT_Sensor_Node_Adafruit_VL53L1X/        # Arduino firmware (Adafruit VL53L1X library)
├── docs/
│   ├── Instructor_Manual.docx                  # Supplementary Manual Part 1 (FEM, Greedy ROM & Verification)
│   └── Student_Manual.docx                     # Supplementary Manual Part 2 (Wiring, Firmware, Calibration & Live DT)
├── app/
│   ├── build_app.bat                           # One-click Windows PyInstaller build script (PyQt6-safe)
│   └── StructuralBendingDigitalTwin.spec       # PyInstaller specification file
├── requirements.txt                            # Python runtime dependencies
├── CITATION.cff                                # Machine-readable citation metadata
├── LICENSE                                     # MIT License
└── README.md                                   # Project overview & quick start
```

---

## Quick Start

### 1. Run from Python Source

Python **3.10–3.13** (64-bit) is recommended for full pre-built binary wheel support (`PyQt6`, `VTK`, `PyVista`).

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
cd app
build_app.bat
```

`build_app.bat` automatically enforces `QT_API=pyqt6`, checks for missing dependencies (installing pre-built `PyQt6` binary wheels and `PyInstaller` if needed), and packages the standalone bundle at `app/StructuralBendingDigitalTwin/StructuralBendingDigitalTwin.exe`.

> **Distribution Note:** Because PyInstaller bundles exceed GitHub's 100 MB file limit when archived, the compiled binary directory is excluded from Git tracking via `.gitignore`. Download or upload the zipped `app/StructuralBendingDigitalTwin/` folder via **GitHub Releases**.

---

## Cyber-Physical Hardware Setup

<p align="center">
  <img src="src/Cyber-Physical%20Hardware%20Wiring.png" alt="Cyber-Physical Hardware Wiring and 5-Channel Telemetry Schematic" width="760">
</p>

Two ready-to-upload Arduino sketches are provided under [`firmware/`](firmware/) depending on your installed Time-of-Flight library:

1. **Pololu Library (`VL53L1X`):** [`firmware/DT_Sensor_Node_Pololu_VL53L1X/DT_Sensor_Node_Pololu_VL53L1X.ino`](firmware/DT_Sensor_Node_Pololu_VL53L1X/DT_Sensor_Node_Pololu_VL53L1X.ino)
2. **Adafruit Library (`Adafruit_VL53L1X`):** [`firmware/DT_Sensor_Node_Adafruit_VL53L1X/DT_Sensor_Node_Adafruit_VL53L1X.ino`](firmware/DT_Sensor_Node_Adafruit_VL53L1X/DT_Sensor_Node_Adafruit_VL53L1X.ino)

Both sketches stream 5-channel CSV telemetry at **`115200` baud** with header `S1_Raw,S2_Raw,S3_Raw,LoadCell_Raw,Laser_Dist_mm`. Default pin assignments configured in the provided `.ino` sketches (configurable at the top of each sketch to match your wiring harness):

| Channel | Sensor | Interface / Driver | Default Firmware Pins | Gain / Wiring Notes |
| :---: | :--- | :--- | :--- | :--- |
| **Ch 1** | Left Strain Gauge (`S1`, $L_1 = 11\text{ mm}$) | `HX711` #1 (Quarter-Bridge) | `DT -> D11`, `SCK -> D10` | `64x` gain (`BF350`, 350 $\Omega$) |
| **Ch 2** | Mid Strain Gauge (`S2`, $L_2 = 257\text{ mm}$) | `HX711` #2 (Quarter-Bridge) | `DT -> D9`, `SCK -> D8` | `64x` gain (`BF350`, 350 $\Omega$) |
| **Ch 3** | Right Strain Gauge (`S3`, $L_3 = 497\text{ mm}$) | `HX711` #3 (Quarter-Bridge) | `DT -> D7`, `SCK -> D6` | `64x` gain (`BF350`, 350 $\Omega$) |
| **Ch 4** | Indenter Load Cell | `HX711` #4 (Full-Bridge) | `DT -> D5` (White), `SCK -> D4` (Grey) | `128x` gain (`GND`=Black, `VCC`=Purple) |
| **Ch 5** | Optical TOF400C (`VL53L1X`) | Hardware I²C (`0x29`) | `SDA -> A4` (Red), `SCL -> A5` (Soft Green) | Long-range distance (mm) |

> **Important:** Close the Arduino IDE Serial Monitor before connecting from Module 2 or Module 3 so the Windows COM port is not locked.

---

## User Manuals (Supplementary Material)

Comprehensive commercial-style manuals are included in [`docs/`](docs/):

- **Part 1 — Instructor Reference & Preparation Manual:** [`docs/Instructor_Manual.docx`](docs/Instructor_Manual.docx) — Covers 3D FEM modeling (`Hexa8`/`Hexa20`), FEM experimental validation, Exact Strain-Energy-Norm Greedy Multi-State Dual-Basis ROM library generation & accuracy benchmarking, and offline inspection in Sub-Module 1.1.
- **Part 2 — Student Laboratory Manual:** [`docs/Student_Manual.docx`](docs/Student_Manual.docx) — Covers port-by-port sensor wiring, Arduino firmware initialization (Pololu & Adafruit versions), Module 2 sensor calibration & validation, Module 3 live Digital Twin operation, and guided structural mechanics experiments.

---

## Citation

If you use this platform, source code, firmware, or manuals in academic research or coursework, please cite this repository (see [`CITATION.cff`](CITATION.cff) for machine-readable metadata):

```bibtex
@software{aung2026dt_bending,
  author    = {Aung, Soe Pyae and Thongsri, Jatuporn},
  title     = {{Real-Time Cyber-Physical Digital Twin Platform for Structural Bending Tests}},
  version   = {1.0.0},
  year      = {2026},
  publisher = {Zenodo},
  doi       = {10.5281/zenodo.25783550},
  url       = {https://doi.org/10.5281/zenodo.25783550}
}
```

### Related Foundational Software (`Dual-ROM`)

The offline Dual-Basis Reduced-Order Modeling and Exact Strain-Energy-Norm Greedy Sampling core builds upon our open-source **Dual-ROM** suite:

```bibtex
@software{aung2026dualrom_zenodo,
  author    = {Aung, Soe Pyae and Thongsri, Jatuporn},
  title     = {{Dual-ROM: Open-Source 3D Dual-Basis Reduced-Order Modeling and Strain-Energy-Norm Greedy Simulation Suite}},
  year      = {2026},
  publisher = {Zenodo},
  version   = {2.0.0},
  doi       = {10.5281/zenodo.25780843},
  url       = {https://doi.org/10.5281/zenodo.25780843}
}
```

---

## License

This project is released under the **MIT License**. See [LICENSE](LICENSE) for full details.
