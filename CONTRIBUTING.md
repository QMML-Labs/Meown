# Contributing to Meown

## Development Setup

```bash
git clone https://github.com/your-org/meown.git  # TODO: set your fork URL
cd meown
python -m venv .venv
source .venv/bin/activate  # or .venv\Scripts\activate on Windows
pip install -e ".[dev]"
```

## Before Committing

- Run tests: `pytest`
- Format code: `black src/ tests/`
- Lint: `ruff check src/`

## Pull Request Process

1. Create a feature branch (`git checkout -b feature/your-feature`)
2. Make your changes
3. Ensure all tests pass
4. Submit a PR with a clear description of the changes
