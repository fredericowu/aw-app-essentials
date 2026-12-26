#!/usr/bin/env bash
# Installs pytest into the workspace's system python3 via apt (python3-pytest).
# apt rather than pip: Ubuntu's python3 is PEP 668 "externally managed", so a
# bare `pip install` is refused, and a venv would not be on every caller's PATH.
# Idempotent — safe to re-run (on install, and on every reconcile pass after
# workspace recreation).
set -euo pipefail

if command -v pytest >/dev/null 2>&1; then
  echo "pytest already installed: $(pytest --version 2>&1 | head -1)"
  exit 0
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "install_pytest.sh: no apt-get on this system — unsupported base image" >&2
  exit 1
fi

# The container's default user (ubuntu) is non-root — apt-get needs root, so
# re-exec ourselves under sudo. -E keeps $HOME etc. pointed at ubuntu's, not
# root's.
if [ "$(id -u)" -ne 0 ]; then
  exec sudo -E bash "$0" "$@"
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends python3 python3-pytest

pytest --version
