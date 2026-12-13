#!/usr/bin/env bash
set -euo pipefail

sandbox="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

exec nono run \
  --profile "$sandbox/profile.json" \
  --allow-cwd \
  --block-net \
  --no-rollback \
  -- "$@"
