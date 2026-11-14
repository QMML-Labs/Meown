# Contributing to Meown (publish repository)

This repository is the **PyPI publish repo**. It intentionally contains **no application source code** — only packaging metadata, the README, and the prebuilt binary wheel(s) under `dist/`. This keeps the shipped artifact (compiled `.pyd` only) and this repository free of Python source.

- **Source code** lives in the private development tree (Cython + MSVC build on Windows).
- **End users** install the published wheel with `pip install meown`.

## Adding a new release

1. Build the wheel from the private source tree on **Windows** with **CPython 3.11** (Cython 3.2.8 + MSVC + Windows SDK):
   ```powershell
   python -m build --wheel --no-isolation --outdir dist
   ```
2. Confirm the wheel contains **only** `.pyd` (no `.py` except empty `__init__.py`, no `.c`) and passes `twine check`.
3. Copy the resulting `meown-<version>-cp311-cp311-win_amd64.whl` into `dist/`, and remove any older wheels from `dist/` so they are not re-uploaded.
4. Bump `version` in `pyproject.toml` (must be higher than any version already on PyPI).
5. Commit and push, then run the **Publish to PyPI** workflow (manual dispatch) with the confirmation input set to `PUBLISH`.

## Notes

- PyPI rejects re-uploading an existing version. Never reuse a version number.
- The publish workflow only uploads what is in `dist/`; it does not compile.
- Do not commit application source to this repository.