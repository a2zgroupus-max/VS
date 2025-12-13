# Troubleshooting Guide

## Issue: Blank White Window When Opening the App

**Status**: ✅ **FIXED** (Updated with v0.1.0 builds)

### Root Cause
The app was loading external CDN resources (Tailwind CSS, Google Fonts, Lucide Icons) that weren't available offline, causing the UI to fail to render.

### Solution
- Removed all external CDN dependencies (`fonts.googleapis.com`, `cdn.tailwindcss.com`, `unpkg.com`)
- Added comprehensive offline CSS fallbacks for all UI components
- Rebuilt installer with corrected HTML files

### If You Have an Older Build

**Upgrade to the latest version:**
1. Download the new installer: [GitHub Releases](https://github.com/a2zgroupus-max/VS/releases)
2. Uninstall the old version (Control Panel → Add/Remove Programs)
3. Install the new version

**Or, manually fix your installation:**
1. Locate your installation folder: `C:\Program Files\A2ZDischargeCreator`
2. Delete the `resources\app\web` folder
3. Download the latest web files from: [web folder](https://github.com/a2zgroupus-max/VS/tree/feature/build-packaging/web)
4. Copy them to `resources\app\web`
5. Restart the app

---

## Issue: App Won't Start

### Check System Requirements
- **OS**: Windows 7 SP1 or later (x64)
- **RAM**: 2 GB minimum
- **Disk Space**: 500 MB free

### Solution
1. **Uninstall completely:**
   ```
   Control Panel → Programs and Features → A2Z Discharge Creator → Uninstall
   ```

2. **Delete leftover files:**
   ```
   C:\Program Files\A2ZDischargeCreator (delete entire folder)
   C:\Users\<YourName>\AppData\Roaming\A2ZDischargeCreator (if exists, delete)
   ```

3. **Reinstall:**
   - Download latest installer
   - Run Setup.exe
   - Complete the installation wizard

---

## Issue: Error Messages or Crashes

### Enable Debug Console
1. Press **Ctrl+Shift+I** while the app is open
2. Check the "Console" tab for error messages
3. Share the errors in [GitHub Issues](https://github.com/a2zgroupus-max/VS/issues)

### Common Errors

**Error: "Can't find React"**
- Means the assets folder is missing
- Solution: Reinstall the app

**Error: "Failed to load file"**
- Means the installer didn't extract properly
- Solution: Try reinstalling, or manually copy files (see above)

---

## Issue: Can't Save PDFs/TXT Files

### Permissions Issue
1. **Check folder permissions:**
   - Default location: `C:\Users\<YourName>\discharges\`
   - Right-click → Properties → Security → Edit → Ensure your user has "Full Control"

2. **Try saving to a different location:**
   - Click "Save as PDF/TXT"
   - Choose `C:\Users\<YourName>\Downloads\` instead

### Disk Space
- Ensure your disk has at least 100 MB free space

---

## Issue: Offline Mode Not Working

### Verify Assets Are Present
1. Locate: `C:\Program Files\A2ZDischargeCreator\resources\app\web\assets\`
2. You should see 4 files:
   - `react.production.min.js` (100+ KB)
   - `react-dom.production.min.js` (60+ KB)
   - `babel.min.js` (100+ KB)
   - `html2pdf.bundle.min.js` (150+ KB)

### If Files Are Missing
1. Uninstall the app
2. Download the latest installer from [GitHub Releases](https://github.com/a2zgroupus-max/VS/releases)
3. Reinstall

---

## Issue: Performance is Slow

### Solutions
1. **Close other applications** to free up RAM
2. **Restart Windows** to clear memory cache
3. **Disable browser extensions** (if running in development mode)

### System Requirements for Optimal Performance
- **CPU**: Intel/AMD processor from 2010 or newer
- **RAM**: 4 GB or more recommended
- **SSD**: Install on solid-state drive for faster load times

---

## Logs & Support

### Accessing Application Logs
1. Press **Ctrl+Shift+I** to open Developer Tools
2. Go to **Console** tab
3. Look for messages starting with `✅` (success) or `⚠️` (warnings)

### Creating a Bug Report
1. **Note the error:** Copy any error messages from the console
2. **Note what you did:** Steps to reproduce the issue
3. **Include system info:**
   - Windows version (Settings → System → About)
   - RAM available (Task Manager → Performance)
4. **Open an issue:** [GitHub Issues](https://github.com/a2zgroupus-max/VS/issues/new)

### Contact Support
- **Email**: [project repository](https://github.com/a2zgroupus-max/VS)
- **GitHub Issues**: [Report a bug](https://github.com/a2zgroupus-max/VS/issues)

---

## Tips & Tricks

### Keyboard Shortcuts
- **Ctrl+Shift+I** — Open Developer Console
- **Ctrl+R** — Refresh the page
- **Ctrl+P** — Print the discharge summary

### Known Limitations
- App requires initial installation (can't run from USB stick directly)
- Batch operations not yet supported (one patient at a time)
- Export formats limited to PDF and TXT (no Word documents)

### Performance Optimization
- Keep Windows updated for best compatibility
- Run the installer as Administrator for proper permissions
- Disable antivirus scanning of the app folder (if it's slow)

---

## More Help?

- **README**: [Main documentation](../README.md)
- **DISTRIBUTION**: [Installation guide](../DISTRIBUTION.md)
- **GitHub Issues**: [Ask a question](https://github.com/a2zgroupus-max/VS/issues)
- **GitHub Discussions**: [Share feedback](https://github.com/a2zgroupus-max/VS/discussions)

---

**Last Updated**: December 13, 2025  
**Version**: 0.1.0  
**Status**: ✅ Blank Window Issue Fixed
