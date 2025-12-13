#!/usr/bin/env bash
set -euo pipefail

# Sign a Windows executable using osslsigncode (Authenticode code signing)
# Requires: a PFX certificate file and optional password
#
# Usage:
#   ./scripts/sign-installer.sh /path/to/installer.exe /path/to/cert.pfx [password]
#
# To obtain a certificate:
#   1. Purchase from a trusted CA (Sectigo, DigiCert, etc.)
#   2. Export as PFX with private key (includes password)
#
# Example (using Windows signtool on Windows):
#   signtool sign /f mycert.pfx /p mypassword /t http://timestamp.sectigo.com /fd sha256 installer.exe

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <installer.exe> <cert.pfx> [password]"
  echo ""
  echo "Example:"
  echo "  ./scripts/sign-installer.sh electron/dist/A2ZDischargeCreator-Setup.exe mycert.pfx mysecretpassword"
  exit 1
fi

INSTALLER="$1"
CERT_FILE="$2"
CERT_PASSWORD="${3:-}"

if [ ! -f "$INSTALLER" ]; then
  echo "Error: Installer not found: $INSTALLER"
  exit 1
fi

if [ ! -f "$CERT_FILE" ]; then
  echo "Error: Certificate not found: $CERT_FILE"
  exit 1
fi

if [ -z "$CERT_PASSWORD" ]; then
  echo "Warning: No password provided. You may be prompted for the certificate password."
  osslsigncode sign -pkcs12 "$CERT_FILE" -in "$INSTALLER" -out "$INSTALLER.signed" -t http://timestamp.sectigo.com -h sha256
else
  osslsigncode sign -pkcs12 "$CERT_FILE" -pass "$CERT_PASSWORD" -in "$INSTALLER" -out "$INSTALLER.signed" -t http://timestamp.sectigo.com -h sha256
fi

if [ -f "$INSTALLER.signed" ]; then
  mv "$INSTALLER.signed" "$INSTALLER"
  echo "✓ Successfully signed: $INSTALLER"
  echo "  Timestamp server: http://timestamp.sectigo.com"
  echo "  Hash algorithm: SHA256"
else
  echo "✗ Signing failed"
  exit 1
fi
