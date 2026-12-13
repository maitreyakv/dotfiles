#!/usr/bin/env bash
set -euo pipefail

exec nono run \
  --allow-cwd \
  --read /nix/store \
  --block-net \
  --no-rollback \
  -- "$@"
