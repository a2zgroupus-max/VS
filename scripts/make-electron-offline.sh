#!/usr/bin/env bash
set -euo pipefail

# Wrapper to run the PowerShell make-electron-offline.ps1 from Linux/macOS if pwsh is available.
# Usage: ./scripts/make-electron-offline.sh [path/to/index.html]

HTML_FILE=${1:-web/index.html}
SCRIPT_DIR=$(dirname "$0")
PS_SCRIPT="$SCRIPT_DIR/make-electron-offline.ps1"

if ! command -v pwsh >/dev/null 2>&1; then
  echo "PowerShell Core (pwsh) not found. To run the existing PowerShell offline generator install PowerShell (pwsh) or run the .ps1 on Windows."
  echo "You can install pwsh on Ubuntu via: sudo apt-get install -y powershell"
  exit 2
fi

pwsh -NoProfile -ExecutionPolicy Bypass -File "$PS_SCRIPT" -HtmlFile "$HTML_FILE" -Overwrite -AcceptAll

echo "Offline generation complete. See generated index.offline.html next to $HTML_FILE"
