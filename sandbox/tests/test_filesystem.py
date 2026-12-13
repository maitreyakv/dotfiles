from collections.abc import Callable
from pathlib import Path
from subprocess import CompletedProcess


def test_file_inside_workspace_can_be_read(
    file_inside_workspace: Path,
    read_first_line_inside_sandbox: Callable[[Path], CompletedProcess[str]],
):
    result = read_first_line_inside_sandbox(file_inside_workspace)
    assert result.returncode == 0, result.stderr
    assert "hello" in result.stdout.splitlines()
