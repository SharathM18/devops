# Automation scripts suite

## Setup 1 ([pyproject.toml](pyproject.toml))

```bash
uv sync --no-dev                               # Automatically crates .venv and install core deps
uv pip install -e .                            # Install core only + registers CLI cmd

uv run automate --help                         # top level help
uv run automate script1 --help                 # script1 specific help

# Run a Script
uv run automate script1 \
  --path ./settings.yaml \
  --paths ./settings.yaml \
  --paths ./pyproject.toml \
  --out-dir ./output \
  --log-level INFO \
  --number-value 5 \
  --boolean-value

uv run automate script2 \
  --out-dir ./output \
  --log-level INFO \
  --number-value 5
```

## Development commands for Lint

```
chmod +x lint.sh
uv run bash lint.sh
```

## Setup 2 ([pyproject1.toml](pyproject1.toml))

```bash
python -m venv venv
source venv/bin/activate

python -m pip install -e .             # Install core deps.
python -m pip install -e . --extra-index-url https://pypi.org/simple   # If above CMD fails, use this
python -m pip install -e ".[dev]"      # Install with dev. deps.
python -m pip install -e ".[all]"      # Install all = dev + core

which automate

automate --help                        # Show help
automate script1 --help                # help for custom script

automate --install-completion          # Enable auto-completion
source ~/.bashrc                       # Restart terminal

# Run a Script
automate script1 \
  --path ./settings.yaml \
  --paths ./settings.yaml \
  --paths ./pyproject.toml \
  --out-dir ./output \
  --log-level INFO \
  --number-value 5 \
  --boolean-value

automate script2 \
  --out-dir ./output \
  --log-level INFO \
  --number-value 5
```

## Modern Python Stack

| Tool / Package | Usage                            |
| -------------- | -------------------------------- |
| Loguru         | Logging                          |
| Pendulum       | Date and time handling           |
| Paramiko       | SSH remote server automation     |
| Typer          | CLI application development      |
| PyYAML         | YAML file parsing                |
| orjson         | JSON file parsing (ultra-fast, third-party library, and It natively handles Datetime, UUID, and NumPy object)               |
| csv or pandas         | CSV file parsing                |
| Ruff           | Linting and formatting           |
| Mypy           | Static type checking             |
| Pre-commit     | Git hook automation              |
| HTTPX          | Cleaner sync + async support     |
| pathlib        | Object-oriented filesystem paths |
| pyproject.toml | Package Building                 |
| uv / venv      | Virtual Environment              |
|shiv|to make Package/ binaries with deps|