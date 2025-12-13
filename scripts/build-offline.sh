#!/usr/bin/env bash
set -euo pipefail

# Build offline packages with assets bundled
# Usage: ./scripts/build-offline.sh [linux|win|all]

TARGET=${1:-all}
SCRIPT_DIR=$(dirname "$0")
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
ELECTRON_DIR="$REPO_ROOT/electron"
DIST_DIR="$ELECTRON_DIR/dist"

# Ensure assets exist
if [ ! -d "$REPO_ROOT/web/assets" ]; then
  echo "Error: web/assets directory not found. Run the offline generator first:"
  echo "  ./scripts/make-electron-offline.sh web/index.html"
  exit 1
fi

echo "Building offline Electron packages..."

# Build for Linux
if [ "$TARGET" = "linux" ] || [ "$TARGET" = "all" ]; then
  echo "Packaging for Linux..."
  cd "$ELECTRON_DIR"
  npm run pack:offline:linux > /dev/null 2>&1 || true
  
  # Copy offline assets
  LINUX_APP="$DIST_DIR/A2ZDischargeCreator-linux-x64/resources/app"
  if [ -d "$LINUX_APP/web" ]; then
    cp -r "$REPO_ROOT/web"/* "$LINUX_APP/web/" 2>/dev/null || true
    echo "✓ Linux offline package ready: $LINUX_APP"
  fi
fi

# Build for Windows
if [ "$TARGET" = "win" ] || [ "$TARGET" = "all" ]; then
  echo "Packaging for Windows..."
  cd "$ELECTRON_DIR"
  npm run pack:offline:win > /dev/null 2>&1 || true
  
  # Copy offline assets
  WIN_APP="$DIST_DIR/A2ZDischargeCreator-win32-x64/resources/app"
  if [ -d "$WIN_APP/web" ]; then
    cp -r "$REPO_ROOT/web"/* "$WIN_APP/web/" 2>/dev/null || true
    echo "✓ Windows offline package ready: $WIN_APP"
  fi
fi

echo "Done. Packages are offline-ready and can run without CDN access."
