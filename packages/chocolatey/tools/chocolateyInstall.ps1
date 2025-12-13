$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$installerPath = Join-Path $toolsDir "A2ZDischargeCreator-Setup.exe"

# Download the installer from GitHub Releases
$url = "https://github.com/a2zgroupus-max/VS/releases/download/v0.1.0-9cff060/A2ZDischargeCreator-Setup.exe"
$checksum = "aa87a143095848cbd0a510d7cb3fbacf2dae9150265e0ea9370877aeeb0c8987"

$packageArgs = @{
    packageName   = 'a2z-discharge-creator'
    fileType      = 'exe'
    url           = $url
    silentArgs    = '/S'
    validExitCodes= @(0, 1641, 3010)
    softwareName  = 'A2Z Discharge Creator*'
    checksum      = $checksum
    checksumType  = 'sha256'
}

Install-ChocolateyPackage @packageArgs
