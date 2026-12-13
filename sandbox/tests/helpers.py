import os
from pathlib import Path
from subprocess import CompletedProcess

PROBE_STARTED = "SANDBOX_PROBE_STARTED"


def assert_operation_succeeded(result: CompletedProcess[str]) -> None:
    assert PROBE_STARTED in result.stdout.splitlines(), result
    assert result.returncode == 0, result.stderr


def assert_permission_denied(result: CompletedProcess[str]) -> None:
    assert PROBE_STARTED in result.stdout.splitlines(), result
    assert result.returncode != 0, result
    assert "Permission denied" in result.stderr, result.stderr


def assert_file_can_be_opened_for_append(file: Path) -> None:
    descriptor = os.open(file, os.O_WRONLY | os.O_APPEND)
    os.close(descriptor)
