#!/bin/bash
# Submit A2Z Discharge Creator to Winget and Chocolatey repositories
# This script provides step-by-step guidance for package manager registration

set -e

INSTALLER_SHA256="aa87a143095848cbd0a510d7cb3fbacf2dae9150265e0ea9370877aeeb0c8987"
VERSION="0.1.0"
RELEASE_TAG="v0.1.0-9cff060"
INSTALLER_URL="https://github.com/a2zgroupus-max/VS/releases/download/${RELEASE_TAG}/A2ZDischargeCreator-Setup.exe"

echo "=== A2Z Discharge Creator - Package Manager Registration Guide ==="
echo ""
echo "Installer SHA256: $INSTALLER_SHA256"
echo "Release URL: $INSTALLER_URL"
echo ""

# Function to register with Winget
register_winget() {
    echo "📦 WINGET REGISTRATION"
    echo "====================="
    echo ""
    echo "1. Fork the Winget repository:"
    echo "   https://github.com/microsoft/winget-pkgs"
    echo ""
    echo "2. Clone your fork:"
    echo "   git clone https://github.com/YOUR_USERNAME/winget-pkgs.git"
    echo "   cd winget-pkgs"
    echo ""
    echo "3. Create the manifest directory:"
    echo "   mkdir -p manifests/a/A2ZGroupUS/A2ZDischargeCreator/$VERSION"
    echo ""
    echo "4. Copy the manifest:"
    echo "   cp /workspaces/VS/packages/winget/A2ZGroupUS.A2ZDischargeCreator.yaml \\"
    echo "      manifests/a/A2ZGroupUS/A2ZDischargeCreator/$VERSION/"
    echo ""
    echo "5. Validate the manifest:"
    echo "   dotnet tool install --global YamlDotNet.CommandLine"
    echo "   # Follow Winget validation instructions at:"
    echo "   # https://github.com/microsoft/winget-pkgs/wiki/Manifest-Creation-Guide"
    echo ""
    echo "6. Commit and push:"
    echo "   git checkout -b add-a2zdischarge-creator"
    echo "   git add manifests/a/A2ZGroupUS/A2ZDischargeCreator/$VERSION/"
    echo "   git commit -m 'Add A2Z Discharge Creator $VERSION'"
    echo "   git push origin add-a2zdischarge-creator"
    echo ""
    echo "7. Create a Pull Request on GitHub and wait for approval (1-2 weeks)"
    echo ""
    echo "✅ Users will then be able to install via:"
    echo "   winget install A2ZGroupUS.A2ZDischargeCreator"
    echo ""
}

# Function to register with Chocolatey
register_chocolatey() {
    echo "🍫 CHOCOLATEY REGISTRATION"
    echo "=========================="
    echo ""
    echo "1. Create a Chocolatey account:"
    echo "   https://community.chocolatey.org/users/account"
    echo ""
    echo "2. Generate an API key:"
    echo "   Visit: https://community.chocolatey.org/users/account"
    echo "   Copy your API key (keep it secret!)"
    echo ""
    echo "3. Configure Chocolatey:"
    echo "   choco config set apiKey <YOUR_API_KEY>"
    echo ""
    echo "4. Navigate to the package directory:"
    echo "   cd /workspaces/VS/packages/chocolatey"
    echo ""
    echo "5. Pack the package:"
    echo "   choco pack a2z-discharge-creator.nuspec"
    echo ""
    echo "6. Push to Chocolatey:"
    echo "   choco push a2z-discharge-creator.${VERSION}.nupkg"
    echo ""
    echo "7. Wait for moderation approval (1-2 days)"
    echo ""
    echo "✅ Users will then be able to install via:"
    echo "   choco install a2z-discharge-creator"
    echo ""
}

# Function to verify checksums
verify_checksums() {
    echo "🔐 CHECKSUM VERIFICATION"
    echo "========================"
    echo ""
    echo "Installer SHA256:"
    echo "$INSTALLER_SHA256"
    echo ""
    echo "Manifests updated with SHA256:"
    echo "  - packages/winget/A2ZGroupUS.A2ZDischargeCreator.yaml"
    echo "  - packages/chocolatey/tools/chocolateyInstall.ps1"
    echo ""
}

# Display menu
while true; do
    echo "Choose an action:"
    echo "1. Show Winget registration steps"
    echo "2. Show Chocolatey registration steps"
    echo "3. Verify checksums"
    echo "4. Show all instructions"
    echo "5. Exit"
    echo ""
    read -p "Enter your choice (1-5): " choice

    case $choice in
        1)
            register_winget
            ;;
        2)
            register_chocolatey
            ;;
        3)
            verify_checksums
            ;;
        4)
            register_winget
            echo ""
            register_chocolatey
            verify_checksums
            ;;
        5)
            echo "Goodbye! 👋"
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
    clear
done
