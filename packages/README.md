# Package Manager Registration Guide

This directory contains manifests for registering **A2Z Discharge Creator** with Windows package managers.

## Winget Registration

### Prerequisites
- GitHub account
- Fork of https://github.com/microsoft/winget-pkgs

### Steps

1. **Fork the Winget Repository**
   ```bash
   # Fork https://github.com/microsoft/winget-pkgs
   ```

2. **Create Manifest Directory**
   ```bash
   cd winget-pkgs
   mkdir -p manifests/a/A2ZGroupUS/A2ZDischargeCreator/0.1.0
   ```

3. **Copy Manifest**
   ```bash
   cp packages/winget/A2ZGroupUS.A2ZDischargeCreator.yaml \
      winget-pkgs/manifests/a/A2ZGroupUS/A2ZDischargeCreator/0.1.0/
   ```

4. **Calculate SHA256 Checksum**
   ```powershell
   # Download the installer and calculate SHA256
   $file = "A2ZDischargeCreator-Setup.exe"
   (Get-FileHash -Path $file -Algorithm SHA256).Hash
   ```

5. **Update Manifest with Checksum**
   - Replace `InstallerSha256: 0000...0000` with the actual SHA256 hash

6. **Validate Manifest**
   ```bash
   # Use winget's validation tool
   # See: https://github.com/microsoft/winget-pkgs/blob/master/doc/cli/commands/validate.md
   ```

7. **Create Pull Request**
   - Push to your fork: `git checkout -b add-a2zdischarge`
   - Commit: `git commit -m "Add A2Z Discharge Creator v0.1.0"`
   - Create PR against microsoft/winget-pkgs

8. **Wait for Review**
   - Microsoft maintainers will validate and merge (typically 1-2 weeks)
   - Once merged, users can install via: `winget install A2ZGroupUS.A2ZDischargeCreator`

---

## Chocolatey Registration

### Prerequisites
- Chocolatey account at https://community.chocolatey.org/users/account
- Package must be moderation-approved first

### Steps

1. **Calculate SHA256 Checksum**
   ```powershell
   $file = "A2ZDischargeCreator-Setup.exe"
   (Get-FileHash -Path $file -Algorithm SHA256).Hash
   ```

2. **Update Files**
   - Update `tools/chocolateyInstall.ps1` with actual SHA256 checksum
   - Ensure `url` points to the correct GitHub release URL

3. **Pack the Package**
   ```bash
   cd packages/chocolatey
   choco pack a2z-discharge-creator.nuspec
   # Produces: a2z-discharge-creator.0.1.0.nupkg
   ```

4. **Push to Chocolatey**
   ```bash
   choco push a2z-discharge-creator.0.1.0.nupkg \
      --key <YOUR_CHOCOLATEY_API_KEY>
   # Replace <YOUR_CHOCOLATEY_API_KEY> with your account API key from
   # https://community.chocolatey.org/users/account
   ```

5. **Moderation**
   - Chocolatey team will review (typically 1-2 days)
   - Package must pass automated checks:
     - Valid .nupkg format
     - Installer accessibility
     - Installation works correctly
     - No malware/security issues

6. **Approval & Availability**
   - Once approved, users can install via: `choco install a2z-discharge-creator`

---

## Manual Package Verification (Before Submission)

### Test Winget Installation (if already published)
```bash
winget install A2ZGroupUS.A2ZDischargeCreator
```

### Test Chocolatey Installation (if already published)
```powershell
choco install a2z-discharge-creator
```

---

## After Publishing

### Update Package Versions

When you release a new version (e.g., v0.2.0):

**Winget:**
1. Create new directory: `manifests/a/A2ZGroupUS/A2ZDischargeCreator/0.2.0/`
2. Update manifest with new version and installer URL
3. Submit PR to microsoft/winget-pkgs

**Chocolatey:**
1. Update `a2z-discharge-creator.nuspec` version
2. Update checksum in `tools/chocolateyInstall.ps1`
3. Re-pack and push: `choco pack && choco push a2z-discharge-creator.0.2.0.nupkg --key <KEY>`

---

## Resources

- **Winget Documentation**: https://github.com/microsoft/winget-pkgs/wiki
- **Chocolatey Documentation**: https://docs.chocolatey.org/en-us/create/create-packages
- **Chocolatey API Keys**: https://community.chocolatey.org/users/account

---

## Current Status

- ✅ Manifests created and ready for submission
- ⏳ **Next Step**: Calculate SHA256 checksum and update both manifests
- ⏳ **Then**: Submit to Winget and Chocolatey repositories

See [DISTRIBUTION.md](../../DISTRIBUTION.md) for end-user distribution channels.
