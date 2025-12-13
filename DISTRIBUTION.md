# Distribution Guide — A2Z Discharge Creator

## Standalone Installer

**File**: `A2ZDischargeCreator-Setup.exe` (95 MB)

### Installation (Windows)

1. **Download** the latest installer from [GitHub Releases](https://github.com/a2zgroupus-max/VS/releases)
2. **Run** `A2ZDischargeCreator-Setup.exe`
3. **Follow** the installation wizard
4. **Launch** from Start Menu or Desktop shortcut

### System Requirements

- **OS**: Windows 7 SP1 or later (32-bit or 64-bit)
- **Architecture**: x64 (Intel/AMD 64-bit processor)
- **Disk Space**: ~500 MB
- **RAM**: 2 GB recommended
- **No** additional .NET runtime or Node.js needed (bundled in installer)

### Uninstall

- Go to **Settings** > **Apps** > **Apps & features**
- Find **A2Z Discharge Creator**
- Click **Uninstall**

Or use the **Uninstall** shortcut in the Start Menu.

---

## Usage

### Running the App

- **Start Menu**: Look for "A2Z Discharge Creator" folder
- **Desktop**: Use the shortcut (if created during install)
- **Command line**: `"C:\Program Files\A2ZDischargeCreator\A2ZDischargeCreator.exe"`

### Generating Discharge Summaries

1. Enter patient name and discharge date in the form
2. Click **Generate** to preview the discharge summary
3. Use **Save as PDF** to export a printable document
4. Use **Save as TXT** to export as plain text

Files are saved to `%USERPROFILE%\discharges\` by default.

### Offline Operation

The installer includes all required web assets (React, Babel, html2pdf.js) bundled locally. No internet connection required after installation.

---

## Distribution Channels

### GitHub Releases
- **URL**: https://github.com/a2zgroupus-max/VS/releases
- **Files**: Installer + source ZIP packages
- **Updates**: Track via releases or RSS feed

### Package Managers (Optional)

To make the installer available via Windows package managers (Winget, Chocolatey), use the manifests in the [packages/](packages/) directory.

#### Windows Package Manager (Winget)
- **Installation**: `winget install A2ZGroupUS.A2ZDischargeCreator`
- **Status**: Manifests ready — see [packages/README.md](packages/README.md) for submission steps
- **Submission**: Fork microsoft/winget-pkgs and create PR (1-2 week approval)

#### Chocolatey
- **Installation**: `choco install a2z-discharge-creator`
- **Status**: Manifests ready — see [packages/README.md](packages/README.md) for submission steps
- **Submission**: Use Chocolatey API to push package (1-2 day approval)

#### Helper Script
```bash
./scripts/register-package-managers.sh
```
This interactive script provides step-by-step guidance for registering with both package managers.

---

## Support & Feedback

- Report issues on GitHub: https://github.com/a2zgroupus-max/VS/issues
- Check the [README](README.md) for build/development instructions
- See [CHANGELOG](CHANGELOG.md) for version history
- **Troubleshooting**: See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues and solutions

---

## License

This software is licensed under the MIT License. See [LICENSE](LICENSE) file for details.

All bundled libraries (React, Babel, html2pdf.js) retain their original licenses.

---

## Security & Code Signing

The installer **is not currently code-signed**. To sign with your own certificate:

1. Obtain a code-signing certificate from a trusted CA (Sectigo, DigiCert, etc.)
2. Add GitHub Secrets (`CODE_SIGNING_CERT`, `CODE_SIGNING_PASSWORD`)
3. On next push, the CI will automatically sign the installer
4. Download the signed version from the workflow artifacts

See [scripts/sign-installer.sh](scripts/sign-installer.sh) for manual signing.

---

**Version**: 0.1.0  
**Release Date**: December 13, 2025  
**Built with**: Electron, React, .NET 8.0, Node.js 20
