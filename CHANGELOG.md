# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2025-12-13

### Added
- Electron wrapper for A2Z Discharge Creator web UI with offline support
- Windows installer (NSIS) for easy distribution and installation
- Linux and Windows offline packages with bundled CDN assets (React, Babel, html2pdf.js)
- npm packaging scripts: `pack:linux`, `pack:win`, `pack:offline:linux`, `pack:offline:win`
- PowerShell and Bash scripts for asset extraction and offline HTML generation
- GitHub Actions CI/CD workflow: build, test, package, and sign on push/PR
- Code signing support using osslsigncode (Authenticode) with GitHub Secrets integration
- Auto-save functionality for generated discharge files (configurable via env vars)
- PDF and text export from the Electron app using native Windows dialogs

### Technical Details
- **Runtime**: .NET 8.0, Node.js 20+, Electron 25.x
- **Dependencies**: React 18, Babel 7, html2pdf.js, electron-packager, NSIS
- **License**: MIT
- **Tested on**: Ubuntu 24.04 LTS, Windows (via Electron)

### Build Instructions
See [README.md](README.md) for complete setup and build instructions.

### Signing
Windows installer signing is automated via GitHub Actions if `CODE_SIGNING_CERT` and `CODE_SIGNING_PASSWORD` secrets are provided.
Use `./scripts/sign-installer.sh` for local signing.
