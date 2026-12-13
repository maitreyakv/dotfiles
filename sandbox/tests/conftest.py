import shutil
import subprocess
from collections.abc import Callable, Iterator
from pathlib import Path
from tempfile import TemporaryDirectory

import pytest


@pytest.fixture(scope="session")
def sandbox_launcher() -> Path:
    launcher = Path(__file__).resolve().parents[1] / "run.sh"
    assert launcher.is_file(), "Sandbox launcher does not exist"
    return launcher


@pytest.fixture(scope="session")
def bash_executable() -> Path:
    executable = shutil.which("bash")
    assert executable is not None, "Bash is required for sandbox tests"
    return Path(executable).resolve()


@pytest.fixture
def test_directory() -> Iterator[Path]:
    with TemporaryDirectory(
        prefix="nono-test-",
        dir=Path.home(),
    ) as directory:
        yield Path(directory)


@pytest.fixture
def workspace(test_directory: Path) -> Path:
    directory = test_directory / "workspace"
    directory.mkdir()
    return directory


@pytest.fixture
def outside_workspace(test_directory: Path) -> Path:
    directory = test_directory / "outside"
    directory.mkdir()
    return directory


@pytest.fixture
def file_inside_workspace(workspace: Path) -> Path:
    file = workspace / "example.txt"
    file.write_text("hello\n")
    return file


@pytest.fixture
def file_outside_workspace(outside_workspace: Path) -> Path:
    file = outside_workspace / "example.txt"
    file.write_text("hello\n")
    return file


@pytest.fixture
def run_inside_sandbox(
    sandbox_launcher: Path,
    workspace: Path,
) -> Callable[..., subprocess.CompletedProcess[str]]:
    def run(*command: str | Path) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [str(sandbox_launcher), *map(str, command)],
            cwd=workspace,
            capture_output=True,
            text=True,
            timeout=30,
            stdin=subprocess.DEVNULL,
            check=False,
        )

    return run


@pytest.fixture
def run_bash_inside_sandbox(
    run_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
    bash_executable: Path,
) -> Callable[..., subprocess.CompletedProcess[str]]:
    def run(
        script: str,
        *args: str | Path,
    ) -> subprocess.CompletedProcess[str]:
        return run_inside_sandbox(
            bash_executable,
            "--noprofile",
            "--norc",
            "-c",
            script,
            "--",
            *args,
        )

    return run


@pytest.fixture
def read_first_line_inside_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
) -> Callable[[Path], subprocess.CompletedProcess[str]]:
    def read(file: Path) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            'IFS= read -r value < "$1" && printf "%s\\n" "$value"',
            file,
        )

    return read
