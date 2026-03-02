#!/usr/bin/env bash
set -euo pipefail

# One-click installer for OpenClaw (fork)
# Usage: curl -fsSL https://<your-domain>/install.sh | bash

PACKAGE_NAME="${OPENCLAW_INSTALL_PACKAGE:-openclaw}"
INSTALL_TAG="${OPENCLAW_VERSION:-latest}"

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

require_node() {
  if ! command_exists node; then
    echo "ERROR: Node.js is required (>=22)." >&2
    echo "Install Node 22+ and re-run this installer." >&2
    exit 1
  fi
  local major
  major="$(node -p 'process.versions.node.split(".")[0]')"
  if [[ "$major" -lt 22 ]]; then
    echo "ERROR: Node.js >=22 is required. Found: $(node -v)" >&2
    exit 1
  fi
}

require_npm() {
  if ! command_exists npm; then
    echo "ERROR: npm is required (bundled with Node)." >&2
    exit 1
  fi
}

install_package() {
  if [[ "$INSTALL_TAG" == "latest" ]]; then
    npm install -g "$PACKAGE_NAME"
  else
    npm install -g "${PACKAGE_NAME}@${INSTALL_TAG}"
  fi
}

main() {
  require_node
  require_npm

  echo "==> Installing ${PACKAGE_NAME}@${INSTALL_TAG}"
  install_package

  echo "==> Installed"
  if command_exists "$PACKAGE_NAME"; then
    "$PACKAGE_NAME" --version || true
  else
    # Fallback: try main entry
    NPM_ROOT="$(npm root -g 2>/dev/null || true)"
    if [[ -n "$NPM_ROOT" && -f "$NPM_ROOT/$PACKAGE_NAME/dist/entry.js" ]]; then
      node "$NPM_ROOT/$PACKAGE_NAME/dist/entry.js" --version || true
    fi
  fi
}

main "$@"
