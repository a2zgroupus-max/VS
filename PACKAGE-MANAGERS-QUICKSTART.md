# Quick Start: Package Manager Registration

## One-Line Summaries

| Platform | Status | Installation | Approval Time | Effort |
|----------|--------|---------------|---------------|--------|
| **Winget** | ✅ Ready | `winget install A2ZGroupUS.A2ZDischargeCreator` | 1-2 weeks | ~30 min |
| **Chocolatey** | ✅ Ready | `choco install a2z-discharge-creator` | 1-2 days | ~15 min |
| **GitHub** | ✅ Live | Manual download | N/A | Done |

---

## Quick Steps

### 🚀 Winget (Recommended for broad adoption)

```bash
# 1. Fork repository
git clone https://github.com/YOUR_USERNAME/winget-pkgs.git && cd winget-pkgs

# 2. Create manifest directory
mkdir -p manifests/a/A2ZGroupUS/A2ZDischargeCreator/0.1.0

# 3. Copy manifest
cp /path/to/A2ZGroupUS.A2ZDischargeCreator.yaml \
   manifests/a/A2ZGroupUS/A2ZDischargeCreator/0.1.0/

# 4. Create PR
git checkout -b add-a2zdischarge
git add . && git commit -m "Add A2Z Discharge Creator 0.1.0"
git push origin add-a2zdischarge

# Then open PR on GitHub
```

### 🍫 Chocolatey (Fastest approval)

```powershell
# 1. Set API key
choco config set apiKey <YOUR_KEY_FROM_CHOCOLATEY.ORG>

# 2. Navigate to package directory
cd packages/chocolatey

# 3. Pack and push
choco pack a2z-discharge-creator.nuspec
choco push a2z-discharge-creator.0.1.0.nupkg
```

---

## Checksum Reference

```
SHA256: aa87a143095848cbd0a510d7cb3fbacf2dae9150265e0ea9370877aeeb0c8987
File:   A2ZDischargeCreator-Setup.exe (95 MB)
URL:    https://github.com/a2zgroupus-max/VS/releases/download/v0.1.0-9cff060/A2ZDischargeCreator-Setup.exe
```

---

## Resource Links

| Resource | Link |
|----------|------|
| Winget Submission | https://github.com/microsoft/winget-pkgs |
| Winget Wiki | https://github.com/microsoft/winget-pkgs/wiki |
| Chocolatey Account | https://community.chocolatey.org/users/account |
| Chocolatey Docs | https://docs.chocolatey.org |
| Installer Release | https://github.com/a2zgroupus-max/VS/releases/tag/v0.1.0-9cff060 |

---

## Full Documentation

- [PACKAGE-MANAGERS.md](PACKAGE-MANAGERS.md) — Complete registration guide
- [packages/README.md](packages/README.md) — Technical details
- [scripts/register-package-managers.sh](scripts/register-package-managers.sh) — Interactive helper

---

**Status**: All manifests created, checksums verified, ready for submission.

**Next**: Choose a platform and follow the quick steps above!
