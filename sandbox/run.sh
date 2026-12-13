#!/usr/bin/env bash
set -euo pipefail

workspace_permission="--allow"

if [[ "${1:-}" == "--read-only" ]]; then
  workspace_permission="--read"
  shift
fi

exec nono run \
  --allow-cwd \
  "$workspace_permission" "$(pwd -P)" \
  --read /nix/store \
  --block-net \
  --no-rollback \
  -- "$@"
