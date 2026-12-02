<p align="center">
  <img src="meown_logo.ico" alt="Meown Logo" width="128">
</p>

# Meown — Muon Site Prediction Engine

[![PyPI](https://img.shields.io/badge/pypi-meown-blue?logo=pypi)](https://pypi.org/project/meown/)
[![Python](https://img.shields.io/badge/python-3.11-blue?logo=python)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/platform-Windows%20x64-lightgrey)]()
[![License](https://img.shields.io/badge/license-MIT-green)](./LICENSE)

A research-grade **Muon Site Prediction Engine** using a Polarizable Unperturbed Electrostatic Potential (P-UEP) framework with physics-informed inference to identify high-probability muon stopping sites in crystal structures.

Meown is distributed as a **prebuilt binary wheel**. You do **not** need a C/C++ compiler, the Windows SDK, Cython, or any build tooling to install it. The wheel contains only compiled extension modules (`.pyd`); no Python source code is shipped.

---

## Features

- **Physics Inference Engine** — high-speed potential energy surface (PES) exploration using P-UEP
- **Advanced Potentials** — Hartree, exchange-correlation, polarization, Morse corrections
- **Ultra-Precision Relaxation** — symmetry-aware optimization with basin-hopping + L-BFGS
- **Interactive GUI** — PyQt6 workspace with 3D crystal visualization and energy landscapes
- **Universal Confidence Metric** — physics-grounded scoring integrating energy, geometry, and dynamical stability
- **Batch Processing** — process multiple CIF files from the API
- **Export Formats** — CSV, JSON, and PDF reports of predicted muon sites

---

## Requirements

| Item | Requirement |
|---|---|
| Operating system | **Windows 10/11, 64-bit (x64)** |
| Python | **CPython 3.11 (3.11.x), 64-bit** — no other version is supported |
| Disk space | ~5 GB free (PyTorch and scientific dependencies are large) |
| Internet | Required **once** for first-run license/login; required by `pip` to download packages |
| GPU | Optional (CPU works everywhere) |

> **Why only Python 3.11?** The wheel is compiled for the `cp311` ABI, and the pinned `numpy==1.26.4` / `chgnet==0.4.2` have no cp314 wheels. `pip` can only block an unsupported Python (it cannot switch versions), so use the **one-command installer above** — it installs Python 3.11 automatically if you don't have it.

> **No compiler needed.** Because a prebuilt wheel is published (not a source distribution), `pip` downloads a ready-to-run binary. If you ever see `building wheel for meown`, you are on an unsupported Python/platform and the install will fail — see Troubleshooting.

---

## Installation

### Recommended: one-command installer (handles Python 3.11 for you)

If you do **not** already have Python 3.11 (for example you only have Python 3.14), run this once in **PowerShell**:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/QMML-Labs/Meown/main/install.ps1 | iex"
```

It detects Python 3.11 and, if missing, **installs it automatically** (via winget, or the official python.org installer — no admin required). It then creates an isolated environment under `%LOCALAPPDATA%\Meown\venv`, installs Meown with all dependencies (prebuilt, no compiler), and adds a `meown` command to your PATH.

Then launch:

```powershell
meown
```

### Manual install (only if you already have Python 3.11)

#### 1. Create and activate a virtual environment (strongly recommended)

```powershell
# Windows PowerShell
py -3.11 -m venv venv
.\venv\Scripts\Activate.ps1
```

```bat
:: Windows Command Prompt
py -3.11 -m venv venv
venv\Scripts\activate.bat
```

Confirm the interpreter is 3.11:

```powershell
python -c "import sys; print(sys.version)"
```

#### 2. Install Meown

```powershell
python -m pip install --upgrade pip
pip install meown
```

This pulls **all** dependencies (core engine + GUI + ML backends: MACE, CHGNet, dxtb, xTB-family). The first install downloads several GB (PyTorch and the scientific stack), so allow time.

#### 3. Verify the installation

```powershell
python -c "import meown, meown.api; print('Meown', meown.__version__ if hasattr(meown,'__version__') else 'ok'); print(meown.__file__)"
```

The path should point inside your virtual environment's `site-packages\meown`, and the module files end in `.pyd`.

---

## Running Meown

### GUI (recommended for interactive use)

```powershell
meown
```

The first launch shows a **license acceptance** dialog, then a **login** dialog (see below), then the main workspace. Use **File → Open** to load a CIF/MCIF structure.

### Python API

```python
from pathlib import Path
import meown
from meown.api import MuonSiteEngine

# Sample structures are bundled inside the installed package.
DATA = Path(meown.__file__).resolve().parent / "data" / "cifs"

engine = MuonSiteEngine()
crystal = engine.load_structure(str(DATA / "SrTiO3.cif"))
print(f"Loaded {crystal.formula} ({crystal.space_group})")

sites = engine.find_sites(n_sites=5, inference_steps=300)
print(f"Found {len(sites)} candidate sites")
for site in sites:
    print(f"  {site.frac_coords}: {site.total_energy:.3f} eV, "
          f"confidence={site.confidence:.1f}")
```

### Batch processing

```python
from pathlib import Path
import meown
from meown.api import MuonSiteEngine

engine = MuonSiteEngine()
cif_dir = Path(meown.__file__).resolve().parent / "data" / "cifs"
for cif_file in cif_dir.glob("*.cif"):
    crystal = engine.load_structure(str(cif_file))
    sites = engine.find_sites(n_sites=2, inference_steps=300)
    print(f"{cif_file.name} ({crystal.formula}): {len(sites)} sites")
```

### ML-assisted refinement (included)

Everything is installed by default — no extras. CHGNet, MACE, dxtb (GFN1/GFN2), and the xTB family are hard requirements, so ML-assisted relaxation/refinement works out of the box. If a specific backend is unavailable on your system, Meown logs a warning and continues with the physics engine.

---

## First run: license and login

1. **License** — accepted once and remembered in `%USERPROFILE%\.meown_license_accepted`. Delete that file to re-prompt.
2. **Login** — Meown authenticates against the project's access endpoint before the workspace opens. This requires an internet connection and valid credentials. If access is denied, contact the address shown in the dialog to request access.

---

## Configuration

Physics parameters are exposed as composable dataclasses in `meown.config`:

```python
from meown.config import MuonSiteConfig, OptimizationConfig

config = MuonSiteConfig(
    optimization=OptimizationConfig(
        n_random_starts=100,
        n_basin_hops=50,
    )
)
```

| Config Class | Purpose |
|---|---|
| `MuonSiteConfig` | Master config combining all sub-configs |
| `CorrelationConfig` | Correlation barrier strength and decay |
| `ElectrostaticsConfig` | Electrostatic field smoothing and screening |
| `OptimizationConfig` | Random starts, basin-hopping, L-BFGS tolerance |
| `ValidationConfig` | Minimum distance, energy thresholds |
| `QuantumConfig` | Zero-point energy (ZPE) and Hessian settings |

---

## Output

| Format | Description |
|---|---|
| CSV | Ranked list of muon sites with coordinates and energies |
| JSON | Per-site physics breakdown |
| PDF | Full report with visualizations (GUI only) |

---

## Troubleshooting & edge cases

| Symptom | Cause | Fix |
|---|---|---|
| `ERROR: Could not find a version that satisfies the requirement meown` / "No matching distribution" | Wrong Python version or non-Windows/non-x64 platform | Use **CPython 3.11, 64-bit, on Windows**. Check `python -c "import sys;print(sys.version)"`. |
| `meown requires a different Python` | Python is not 3.11.x | Install Python 3.11 and recreate the venv with `py -3.11 -m venv venv`. |
| Installer tries to "build wheel for meown" and fails with MSVC/`io.h` errors | You are on an unsupported platform/Python, so pip fell back to a source build | Stop — do not install build tools. Switch to Windows + Python 3.11 so the prebuilt wheel is used. |
| `ImportError: DLL load failed while importing ...` | Missing Microsoft Visual C++ Redistributable | Install the [VC++ Redistributable (x64)](https://aka.ms/vs/17/release/vc_redist.x64.exe), then retry. |
| Install is very slow / "Downloading torch-2.15.0 ... (2.5 GB)" | PyTorch is large | Expected. Ensure a stable connection and enough disk; do not interrupt. |
| GPU not used | Default `torch==2.15.0` wheel is CPU-only | Meown runs on CPU. To attempt GPU, install a CUDA build of the **same** torch version from the PyTorch index, then reinstall Meown with `--no-deps`. GPU is optional. |
| Log shows `No module named 'xtbloom'` / dxtb step failed | The GFN2 backend module was unavailable at runtime | Reinstall with `pip install --force-reinstall meown`; if it persists, the GFN2 path is skipped and CHGNet/GFN1 results are still produced. |
| Login dialog fails / "Connection failed" | No internet, firewall, proxy, or corporate TLS interception | Connect to the internet; if behind a proxy set `HTTPS_PROXY` (and `HTTP_PROXY`) before launching. |
| Login fails with "Access Denied" | Credentials not authorized | Use authorized credentials or contact the address shown in the dialog to request access. |
| License dialog appears every launch | `%USERPROFILE%\.meown_license_accepted` is missing or read-only | Ensure the file exists and your user can write to `%USERPROFILE%`. |
| `pip` installs but `import meown` fails | Multiple installs / wrong environment | Activate the venv and run `python -m pip install --force-reinstall --no-deps meown`. |
| `pip install meown` gets an **older** version right after a new release | pip's local cache / PyPI CDN has not refreshed yet | Run `pip install --no-cache-dir --upgrade meown`, or wait a few minutes and retry. |
| Antivirus blocks the `.pyd` | Overzealous AV quarantine | Allow the files under your venv's `site-packages\meown`, or reinstall into a fresh venv. |
| GUI does not open over SSH / headless session | No desktop session | Run Meown in an interactive Windows desktop session. |
| `OSError: [WinError 126]` or missing `vcruntime140.dll` | Broken/mixed Python install | Reinstall Python 3.11 from python.org (which bundles the runtime), recreate the venv. |
| Import of a specific submodule fails after upgrade | Stale files from an older install | `pip install --force-reinstall meown` (add `--no-deps` to avoid re-resolving). |
| macOS / Linux install | Wheels are Windows-only | Not supported; use Windows 10/11 x64. |

---

## Security: no source code is distributed

The published wheel contains **only compiled `.pyd` extension modules** (plus the bundled model, sample CIFs, and the application icon). It contains **no `.py` source files** (other than the two empty `__init__.py` package markers) and **no `.c` files**. This repository likewise contains no application source — only the packaging metadata and the prebuilt wheel under `dist/`.

---

## Installed layout

```
site-packages/
└── meown/
    ├── __init__.py
    ├── api.cp311-win_amd64.pyd
    ├── config.cp311-win_amd64.pyd
    ├── physics.cp311-win_amd64.pyd
    ├── ... (all engine modules, compiled)
    ├── gui/
    │   ├── __init__.py
    │   └── main_window.cp311-win_amd64.pyd, visualizer...pyd, auth_gate...pyd
    ├── models/
    │   └── mace-mh-1.model          # bundled ML potential (optional features)
    └── data/
        └── cifs/                    # sample CIF structures
```

---

## License

MIT — Copyright (c) 2026 QM Labs. See `LICENSE`.