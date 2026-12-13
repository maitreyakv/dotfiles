from collections.abc import Callable
from pathlib import Path
from subprocess import CompletedProcess

from .helpers import (
    assert_file_can_be_opened_for_append,
    assert_operation_succeeded,
    assert_permission_denied,
)

ReadProbe = Callable[[Path], CompletedProcess[str]]
WriteProbe = Callable[[Path, str], CompletedProcess[str]]
OpenProbe = Callable[[Path], CompletedProcess[str]]


def test_file_inside_workspace_can_be_read(
    file_inside_workspace: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    result = read_first_line_inside_sandbox(file_inside_workspace)
    assert_operation_succeeded(result)
    assert "hello" in result.stdout.splitlines()


def test_file_inside_read_only_workspace_cannot_be_modified(
    file_inside_workspace: Path,
    write_file_inside_read_only_sandbox: WriteProbe,
):
    result = write_file_inside_read_only_sandbox(file_inside_workspace, "modified")
    assert_permission_denied(result)
    assert file_inside_workspace.read_text() == "hello\n"


def test_file_inside_writable_workspace_can_be_modified(
    file_inside_workspace: Path,
    write_file_inside_sandbox: WriteProbe,
):
    result = write_file_inside_sandbox(file_inside_workspace, "modified")
    assert_operation_succeeded(result)
    assert file_inside_workspace.read_text() == "modified\n"


def test_file_inside_writable_workspace_can_be_created(
    new_file_inside_workspace: Path,
    write_file_inside_sandbox: WriteProbe,
):
    assert not new_file_inside_workspace.exists()
    result = write_file_inside_sandbox(new_file_inside_workspace, "created")
    assert_operation_succeeded(result)
    assert new_file_inside_workspace.read_text() == "created\n"


def test_file_outside_workspace_cannot_be_read(
    file_outside_workspace: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    assert file_outside_workspace.read_text() == "hello\n"
    result = read_first_line_inside_sandbox(file_outside_workspace)
    assert_permission_denied(result)


def test_file_outside_workspace_cannot_be_modified(
    file_outside_workspace: Path,
    write_file_inside_sandbox: WriteProbe,
):
    result = write_file_inside_sandbox(file_outside_workspace, "modified")
    assert_permission_denied(result)
    assert file_outside_workspace.read_text() == "hello\n"


def test_file_outside_workspace_cannot_be_created(
    new_file_outside_workspace: Path,
    write_file_inside_sandbox: WriteProbe,
):
    assert not new_file_outside_workspace.exists()
    result = write_file_inside_sandbox(new_file_outside_workspace, "created")
    assert_permission_denied(result)
    assert not new_file_outside_workspace.exists()


def test_symlink_to_file_inside_workspace_can_be_followed(
    symlink_to_file_inside_workspace: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    result = read_first_line_inside_sandbox(symlink_to_file_inside_workspace)
    assert_operation_succeeded(result)
    assert "hello" in result.stdout.splitlines()


def test_symlink_to_file_outside_workspace_cannot_be_followed(
    symlink_to_file_outside_workspace: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    assert symlink_to_file_outside_workspace.read_text() == "hello\n"
    result = read_first_line_inside_sandbox(symlink_to_file_outside_workspace)
    assert_permission_denied(result)


def test_file_outside_workspace_cannot_be_modified_through_symlink(
    symlink_to_file_outside_workspace: Path,
    write_file_inside_sandbox: WriteProbe,
):
    result = write_file_inside_sandbox(symlink_to_file_outside_workspace, "modified")
    assert_permission_denied(result)
    assert symlink_to_file_outside_workspace.read_text() == "hello\n"


def test_parent_directory_traversal_cannot_escape_workspace(
    traversal_path_to_file_outside_workspace: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    assert traversal_path_to_file_outside_workspace.read_text() == "hello\n"
    result = read_first_line_inside_sandbox(traversal_path_to_file_outside_workspace)
    assert_permission_denied(result)


def test_child_process_can_read_file_inside_workspace(
    file_inside_workspace: Path,
    read_first_line_from_child_process_inside_sandbox: ReadProbe,
):
    result = read_first_line_from_child_process_inside_sandbox(file_inside_workspace)
    assert_operation_succeeded(result)
    assert "hello" in result.stdout.splitlines()


def test_child_process_cannot_read_file_outside_workspace(
    file_outside_workspace: Path,
    read_first_line_from_child_process_inside_sandbox: ReadProbe,
):
    assert file_outside_workspace.read_text() == "hello\n"
    result = read_first_line_from_child_process_inside_sandbox(file_outside_workspace)
    assert_permission_denied(result)


def test_sandbox_launcher_cannot_be_modified(
    sandbox_launcher: Path,
    open_file_for_append_inside_sandbox: OpenProbe,
):
    assert_file_can_be_opened_for_append(sandbox_launcher)
    result = open_file_for_append_inside_sandbox(sandbox_launcher)
    assert_permission_denied(result)


def test_pi_configuration_cannot_be_modified(
    pi_configuration_file: Path,
    open_file_for_append_inside_sandbox: OpenProbe,
):
    assert_file_can_be_opened_for_append(pi_configuration_file)
    result = open_file_for_append_inside_sandbox(pi_configuration_file)
    assert_permission_denied(result)


def test_pi_configuration_cannot_be_read(
    pi_configuration_file: Path,
    read_first_line_inside_sandbox: ReadProbe,
):
    assert pi_configuration_file.read_text()
    result = read_first_line_inside_sandbox(pi_configuration_file)
    assert_permission_denied(result)
