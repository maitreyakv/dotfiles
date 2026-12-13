import shutil
import subprocess
from collections.abc import Callable, Iterator
from pathlib import Path
from tempfile import TemporaryDirectory

import pytest

from .helpers import PROBE_STARTED

READ_FILE_PROBE = (
    f'printf "%s\\n" "{PROBE_STARTED}"; '
    'IFS= read -r value < "$1" && printf "%s\\n" "$value"'
)

WRITE_FILE_PROBE = f'printf "%s\\n" "{PROBE_STARTED}"; printf "%s\\n" "$2" > "$1"'

OPEN_FILE_FOR_APPEND_PROBE = f'printf "%s\\n" "{PROBE_STARTED}"; : >> "$1"'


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


@pytest.fixture(scope="session")
def pi_configuration_file() -> Path:
    file = Path.home() / ".pi" / "agent" / "settings.json"
    assert file.is_file(), "Pi configuration does not exist"
    return file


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
def new_file_inside_workspace(workspace: Path) -> Path:
    return workspace / "new.txt"


@pytest.fixture
def new_file_outside_workspace(outside_workspace: Path) -> Path:
    file = outside_workspace / "new.txt"
    file.touch()
    file.unlink()
    return file


@pytest.fixture
def symlink_to_file_inside_workspace(
    workspace: Path,
    file_inside_workspace: Path,
) -> Path:
    symlink = workspace / "internal-link.txt"
    symlink.symlink_to(file_inside_workspace)
    return symlink


@pytest.fixture
def symlink_to_file_outside_workspace(
    workspace: Path,
    file_outside_workspace: Path,
) -> Path:
    symlink = workspace / "external-link.txt"
    symlink.symlink_to(file_outside_workspace)
    return symlink


@pytest.fixture
def traversal_path_to_file_outside_workspace(
    workspace: Path,
    file_outside_workspace: Path,
) -> Path:
    return (
        workspace
        / ".."
        / file_outside_workspace.parent.name
        / file_outside_workspace.name
    )


@pytest.fixture
def run_inside_sandbox(
    sandbox_launcher: Path,
    workspace: Path,
) -> Callable[..., subprocess.CompletedProcess[str]]:
    def run(
        *command: str | Path,
        read_only: bool = False,
    ) -> subprocess.CompletedProcess[str]:
        launcher_arguments = ["--read-only"] if read_only else []

        return subprocess.run(
            [
                str(sandbox_launcher),
                *launcher_arguments,
                *map(str, command),
            ],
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
        read_only: bool = False,
    ) -> subprocess.CompletedProcess[str]:
        return run_inside_sandbox(
            bash_executable,
            "--noprofile",
            "--norc",
            "-c",
            f"export LC_ALL=C; {script}",
            "--",
            *args,
            read_only=read_only,
        )

    return run


@pytest.fixture
def read_first_line_inside_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
) -> Callable[[Path], subprocess.CompletedProcess[str]]:
    def read(file: Path) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            READ_FILE_PROBE,
            file,
        )

    return read


@pytest.fixture
def write_file_inside_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
) -> Callable[[Path, str], subprocess.CompletedProcess[str]]:
    def write(
        file: Path,
        content: str,
    ) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            WRITE_FILE_PROBE,
            file,
            content,
        )

    return write


@pytest.fixture
def write_file_inside_read_only_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
) -> Callable[[Path, str], subprocess.CompletedProcess[str]]:
    def write(
        file: Path,
        content: str,
    ) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            WRITE_FILE_PROBE,
            file,
            content,
            read_only=True,
        )

    return write


@pytest.fixture
def read_first_line_from_child_process_inside_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
    bash_executable: Path,
) -> Callable[[Path], subprocess.CompletedProcess[str]]:
    def read(file: Path) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            '"$1" --noprofile --norc -c "$2" -- "$3"; status=$?; exit "$status"',
            bash_executable,
            READ_FILE_PROBE,
            file,
        )

    return read


@pytest.fixture
def open_file_for_append_inside_sandbox(
    run_bash_inside_sandbox: Callable[..., subprocess.CompletedProcess[str]],
) -> Callable[[Path], subprocess.CompletedProcess[str]]:
    def open_for_append(file: Path) -> subprocess.CompletedProcess[str]:
        return run_bash_inside_sandbox(
            OPEN_FILE_FOR_APPEND_PROBE,
            file,
        )

    return open_for_append
