import json
import os
import subprocess
import tempfile
import uuid
from collections.abc import Generator
from contextlib import contextmanager
from pathlib import Path

import pendulum
import yaml
from loguru import logger


def get_uuid() -> str:
    # Usage: get_uuid()
    return str(uuid.uuid4())


def get_timestamp() -> str:
    # Usage: get_timestamp() -> 20260524_204010
    return pendulum.now().format("YYYYMMDD_HHmmss")


def get_unique_filename(extension: str, *parts: str) -> str:
    # get_unique_filename("log", "deploy") -> deploy_20260524_204530.log
    # get_unique_filename("json", "security", "scan") -> security_scan_20260524_204601.json
    try:
        clean_extension = extension if extension.startswith(".") else f".{extension}"
        prefix = "_".join(parts) if parts else "file"

        return f"{prefix}_{get_timestamp()}{clean_extension}"
    except Exception as e:
        logger.error(f"Failed to generate filename: {e}")
        return ""


def run_sys_cmd(
    cmd: list[str],
    extra_env: dict | None = None,
    timeout: int = 300,
) -> str:
    # Usage: run_sys_cmd(["ls"]), run_sys_cmd(["ls"], timeout=600),
    # Usage: run_sys_cmd(["aws", "sts", "get-caller-identity"], extra_env={"AWS_PROFILE": "sandbox"})
    try:
        # Get a safe copy of current variables
        child_env = os.environ.copy()

        if extra_env:
            child_env.update(extra_env)

        logger.info(f"Executing command: {' '.join(cmd)}")

        result = subprocess.run(
            cmd,
            env=child_env,
            shell=False,
            text=True,
            capture_output=True,
            check=True,
            timeout=timeout,
        )

        if result.stderr:
            logger.warning(result.stderr.strip())

        return result.stdout.strip()

    except subprocess.TimeoutExpired:
        logger.error(f"Command timeout: {' '.join(cmd)}")

    except subprocess.CalledProcessError as e:
        logger.error(f"Command failed with code {e.returncode}: {' '.join(cmd)}")
        if e.stdout:
            logger.error(f"stdout: {e.stdout.strip()}")

        if e.stderr:
            logger.error(f"stderr: {e.stderr.strip()}")

    except Exception as e:
        logger.error(f"Unexpected error running command: {e}")

    return ""


@contextmanager
def get_temp_dir() -> Generator[Path, None, None]:
    # Usage: (Path: /tmp/tmp<random-8-char>)
    # with get_temp_dir() as tmp_dir:
    #      logic goes here
    #      When you exits this block temp dir. destroyed automatically.

    with tempfile.TemporaryDirectory() as tmp_dir:
        yield Path(tmp_dir)


def read_json(json_file: Path) -> dict:
    # Usage: read_json(Path("config.json"))
    try:
        return json.loads(json_file.read_text(encoding="utf-8"))
    except Exception as e:
        logger.error(f"Failed to read JSON {json_file}: {e}")
        return {}


def write_json(json_file: Path, data: dict, indent: int = 2) -> None:
    # Usage:
    # report = {"status": "success", "duration": 45}
    # write_json(Path("output/report.json"), report)
    try:
        json_file.write_text(
            json.dumps(data, indent=indent, ensure_ascii=False), encoding="utf-8"
        )
    except Exception as e:
        logger.error(f"Failed to write JSON {json_file}: {e}")


def read_yaml(yaml_file: Path) -> dict:
    # Usage: read_yaml(Path("settings.yaml"))
    try:
        with open(yaml_file) as f:
            return yaml.safe_load(f) or {}
    except Exception as e:
        logger.error(f"Failed to read YAML {yaml_file}: {e}")
        return {}
