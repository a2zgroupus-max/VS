# A2Z Discharge Creator

**Status**: ✅ Ready for Distribution  
**Latest Version**: 0.1.0 (Offline-capable Electron app)  
**Download**: [GitHub Releases](https://github.com/a2zgroupus-max/VS/releases)

## Quick Links

- **📥 Installation**: See [DISTRIBUTION.md](DISTRIBUTION.md) for Windows installer & setup
- **🆘 Troubleshooting**: See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues
- **📦 Package Managers**: See [PACKAGE-MANAGERS.md](PACKAGE-MANAGERS.md) for Winget/Chocolatey registration
- **📝 Changelog**: See [CHANGELOG.md](CHANGELOG.md) for version history

## Quickstart

Build and run locally (requires .NET 8 SDK):

```powershell
cd src/A2ZDischargeCreator
dotnet build
dotnet run -- "John Doe" "2025-12-09"
```

Generated files are placed in `discharges/` relative to the `src/A2ZDischargeCreator` folder.

## Verifying the EXE

If you have the download URL for the original EXE, use the `scripts/verify-exe.ps1` script to (re)download and verify the file is a valid Windows PE.

```powershell
# Usage
# .\scripts\verify-exe.ps1 -Url 'https://example.com/path/to/A2ZDischargeCreator.exe' -OutFile "$env:USERPROFILE\Downloads\A2Z Discharge Creator.exe"

# Example
.
```

## Analyzing and Decompiling the EXE

If you have a valid EXE and want to inspect or decompile it (for code recovery or maintenance), I added scripts to analyze and decompile a valid .NET EXE using ILSpy. Please confirm that you have the right to decompile the binary — I will not decompile third-party proprietary code without permission.

1) Use `scripts/verify-exe.ps1` to redownload and verify the file is a PE executable (MZ header).
2) Run `scripts/analyze-exe.ps1 -ExePath 'C:\Path\To\A2Z Discharge Creator.exe'` to check for .NET markers and possible HTML (error pages) inside the downloaded file.
3) If `analyze-exe` indicates it's a .NET assembly, run `scripts/decompile-exe.ps1 -ExePath 'C:\Path\To\A2Z Discharge Creator.exe' -OutDir '.\decompiled'` to produce a decompiled source folder.

Note: The decompilation script will attempt to install `ilspycmd` as a dotnet global tool if needed, but the machine must have the .NET SDK installed. If the EXE is native (C/C++), ILSpy won't decompile it; use native tools like Ghidra, IDA, or RetDec instead.

## Distribution

**→ [See DISTRIBUTION.md](DISTRIBUTION.md) for end-user installation and usage guides.**

The standalone installer (`A2ZDischargeCreator-Setup.exe`) is available on [GitHub Releases](https://github.com/a2zgroupus-max/VS/releases) and includes:
- Windows x64 (7 SP1 or later)
- Bundled web assets (React, Babel, html2pdf.js) — no internet required
- Automatic updates via GitHub Releases
- Code-signing infrastructure ready (add GitHub Secrets to enable)

## Tests and CI

The project includes:
- **xUnit test suite** with automated test runner
- **GitHub Actions CI/CD** workflow for build, test, and package automation
- **Code signing support** (osslsigncode + Authenticode)
- **Electron packager** for cross-platform desktop app

See [.github/workflows/ci.yml](.github/workflows/ci.yml) for automation details.

## Decompilation & Analysis Tools

The repository includes utilities for analyzing and decompiling the original EXE (with appropriate permissions):

### Verify EXE
```powershell
./scripts/verify-exe.ps1 -Url 'https://example.com/path/to/A2Z Discharge Creator.exe'
```

### Analyze EXE
```powershell
./scripts/analyze-exe.ps1 -ExePath 'C:\Path\To\A2Z Discharge Creator.exe'
```

### Decompile EXE
```powershell
./scripts/decompile-exe.ps1 -ExePath 'C:\Path\To\A2Z Discharge Creator.exe' -OutDir '.\decompiled'
```

**Note**: Decompilation requires .NET SDK and valid permissions for the binary.

## Web UI snapshot and Electron wrapper

I detected that the EXE you provided is an HTML snapshot (the file starts with `<!DOCTYPE html>`). I created a snapshot in `web/index.html`. If you'd like a local Windows wrapper for that UI (Electron), I scaffolded an Electron project in `electron/`.

To run the Electron wrapper (requires Node.js):

```powershell
cd electron
npm install
npm start
```

To package it into a Windows EXE (requires electron-packager):

```powershell
cd electron
npm install
npm run pack
```

To download referenced CDN assets into `web/assets/` for offline running, use:

```powershell
# Basic usage
.
\scripts\extract-web-assets.ps1 -HtmlFile 'web/index.html' -OutDir 'web/assets'

# Optional flags
# -Overwrite  : Redownload and replace already-existing assets
# -DryRun     : Print what would be downloaded but do not perform HTTP requests
# -AcceptAll  : Continue even if errors occur (non-interactive automation)
.
\scripts\extract-web-assets.ps1 -HtmlFile 'web/index.html' -OutDir 'web/assets' -DryRun
.
\scripts\extract-web-assets.ps1 -HtmlFile 'web/index.html' -OutDir 'web/assets' -Overwrite
```

Note: A snapshot of the web UI is not a full application. Rebuilding a complete app requires the web source code or a proper packaged binary.

### Making an offline Electron package

To produce an offline Electron build (downloads assets into `web/assets` and rewrites HTML to use local assets):

```powershell
cd C:\Users\Mitchell\Documents\VS
# Restore the actual HTML from your saved EXE (if needed)
.
\scripts\restore-html-from-exe.ps1 -ExeFile 'C:\Users\Mitchell\Downloads\A2Z Discharge Creator.exe' -OutHtml 'web/index.html'
\scripts\make-electron-offline.ps1 -HtmlFile 'web/index.html' -AssetsDir 'web/assets' -Backup -Overwrite -AcceptAll
\scripts\make-electron-offline.ps1 -HtmlFile 'web/index.html' -AssetsDir 'web/assets' -Backup -DryRun -AcceptAll
### Automation wrapper

Use `scripts/automate-all.ps1` to run the entire flow (verify/download -> restore -> extract -> package) without prompts.
Options:
- `-ExeUrl` : URL to download the EXE from
- `-ExeLocal`: Local EXE path (default: Downloads folder)
- `-HtmlOut` : Output HTML path
- `-AssetsDir`: Destination for CDN assets
- `-Overwrite`, `-DryRun`, `-AcceptAll` flags
- `-RunElectron` : Start the electron app after building (requires `npm` installed)
- `-AutoSave` : If used with `-RunElectron`, sets `AUTO_SAVE=true` for Electron, which bypasses save dialogs and writes to `discharges/` by default.

Example (dry-run + no prompts):
```powershell
.
\scripts\automate-all.ps1 -ExeLocal 'C:\Users\Mitchell\Downloads\A2Z Discharge Creator.exe' -HtmlOut 'web/index.html' -AssetsDir 'web/assets' -DryRun -AcceptAll
```

Example (run electron and auto-save):
```powershell
.
\scripts\automate-all.ps1 -ExeLocal 'C:\Users\Mitchell\Downloads\A2Z Discharge Creator.exe' -HtmlOut 'web/index.html' -AssetsDir 'web/assets' -Overwrite -AcceptAll -RunElectron -AutoSave
```

cd electron
npm install
npm start # or npm start-offline to run the offline index when available

If you want to package the app as a Windows EXE locally (this requires Node.js and development environment):

```powershell
cd electron
npm install
npm run pack-offline
```

- Usage notes (electron offline)

- Click 'Generate' in the UI to produce a discharge summary preview.
- Once generated, use 'Save as PDF' to save a printable PDF. In Electron, this uses an off-screen renderer to produce a clean PDF. If you open the UI in a browser, a client-side fallback with html2pdf.js is used.
- Use 'Save as TXT' to save a lightweight text version of the discharge file. In Electron this uses the OS save dialog to pick the destination (default: `discharges/` in the repo).

If you want the desktop app to call the existing C# console to produce files instead of saving them directly, tell me and I will add an IPC hook to launch `dotnet run` or invoke a compiled exe to generate discharge files server-side.

## VS Code workspace settings

If you use VS Code and rely on the dotnet acquisition extension to install the .NET SDK, I adjusted the workspace settings to increase the extension install timeout to avoid failures on slow network connections:

```json
{
  "dotnetAcquisitionExtension.installTimeoutValue": 180
}
```

This is stored in `.vscode/settings.json` in the workspace and can be modified if you need a longer or shorter timeout.

### Recommended VS Code extensions

If you're editing this project with Visual Studio Code, I recommend the following extensions to make development smoother:

- `ms-dotnettools.csharp` — C# language support and debugging
- `ms-dotnettools.vscode-dotnet-runtime` — helpful for runtime discovery
- `ms-vscode.powershell` — recommended for editing and running the included PowerShell scripts

Create `.vscode/extensions.json` in the workspace to enable these recommendations automatically.

