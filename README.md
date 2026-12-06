<p align="center">
  <img src="meown_logo.ico" alt="Meown Logo" width="128">
</p>

# Meown - Muon Site Prediction Engine

[![Python](https://img.shields.io/badge/python-3.9%2B-blue?logo=python)](https://www.python.org/)
[![PyTorch](https://img.shields.io/badge/pytorch-2.0%2B-orange?logo=pytorch)](https://pytorch.org/)
[![Platform](https://img.shields.io/badge/platform-windows%20%7C%20linux-lightgrey)]()

A research-grade **Muon Site Prediction Engine** using a Polarizable Unperturbed Electrostatic Potential (P-UEP) framework with physics-informed inference to identify high-probability muon stopping sites in crystal structures.

---

## Features

- **Physics Inference Engine** - high-speed potential energy surface (PES) exploration using P-UEP
- **Advanced Potentials** - Hartree, exchange-correlation, polarization, Morse corrections
- **Ultra-Precision Relaxation** - symmetry-aware optimization with basin-hopping + L-BFGS
- **Interactive GUI** - PyQt6 workspace with 3D crystal visualization and energy landscapes
- **Universal Confidence Metric** - physics-grounded scoring integrating energy, geometry, and dynamical stability
- **Batch Processing** - process multiple CIF files from the API
- **Export Formats** - CSV, JSON, PDF reports of predicted muon sites

---

## System Requirements

**Minimum**

- **OS:** Windows 10 or later
- **CPU:** x86-64 processor, 4+ cores
- **RAM:** 8 GB
- **Storage:** 2 GB free space
- **GPU:** Optional

**GitHub:** https://github.com/QMML-Labs/Meown (for issues)

---

## Installing Meown

Make sure your Python version is between **3.9–3.12 (ideally 3.11)**.

### From PyPI

In your terminal:

**Core engine only** (use in scripts, notebooks, batch processing):

```bash
pip install meown
```

After that, you need to add it to your path using this command (if the Python version is not added to PATH):

```powershell
$env:Path += ";C:\Users\(Placeholder for your PC name)\AppData\Local\Python\pythoncore-3.(your python version)\Scripts"
```

This command may vary according to your Python setup. Keep a close look at the downloading logs in PowerShell - you'll find the exact path as: `Warning: Add this particular file location to your Path`. Then swap the upper file path with that one and paste the command.

**Example:**

```powershell
$env:Path += ";C:\Users\USER-24\AppData\Local\Python\pythoncore-3.11-9\Scripts"
```

PC name: `USER-24` and Python version: `3.11.9`.

### To run

```bash
meown
```

Then enter the given ID and password (if not available, mail **tathamay.basu@rgipt.ac.in**). For error solving or bug reports, contact **karansharma.workspace@gmail.com**.

---


| Config Class | Purpose |
|---|---|
| `MuonSiteConfig` | Master config combining all sub-configs |
| `CorrelationConfig` | Correlation barrier strength and decay |
| `ElectrostaticsConfig` | Electrostatic field smoothing and screening |
| `OptimizationConfig` | Random starts, basin-hopping, L-BFGS tolerance |
| `ValidationConfig` | Minimum distance, energy thresholds |
| `QuantumConfig` | Zero-point energy (ZPE) and Hessian settings |

---

## Input Data Format

Crystal structures should be provided in **CIF** format. Sample CIFs are in `data/cifs/`.

---

## Output

| Format | Description |
|---|---|
| CSV | Ranked list of muon sites with coordinates and energies |
| JSONL | Per-site physics breakdown |