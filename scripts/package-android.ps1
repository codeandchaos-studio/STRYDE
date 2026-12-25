param(
  [string]$Version = "1.0.0"
)

$ErrorActionPreference = "Stop"
$env:ANDROID_HOME = "C:\Users\Dharshan.V\AppData\Local\Android\Sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
$flutter = "C:\flutter\flutter\bin\flutter.bat"

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

try {
  Write-Host "Installing packages..."
  & $flutter pub get

  Write-Host "Building universal release APK..."
  & $flutter build apk --release --build-name="$Version"

  Write-Host "Building arm64-v8a release APK..."
  & $flutter build apk --release --split-per-abi --target-platform android-arm64 --build-name="$Version"

  $releaseDir = Join-Path $root "release"
  New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null

  $uniOut = Join-Path $releaseDir "STRYDE-$Version.apk"
  $armOut = Join-Path $releaseDir "STRYDE-arm64-v8a-$Version.apk"

  Copy-Item (Join-Path $root "build\app\outputs\flutter-apk\app-release.apk") $uniOut -Force
  Copy-Item (Join-Path $root "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk") $armOut -Force

  $sumLines = @()
  foreach ($f in @($uniOut, $armOut)) {
    $h = (Get-FileHash -Path $f -Algorithm SHA256).Hash.ToLower()
    $name = Split-Path -Leaf $f
    $sumLines += "$h  $name"
  }
  $sumLines | Out-File -FilePath (Join-Path $releaseDir "SHA256SUMS.txt") -Encoding ascii

  Write-Host "Release artifacts written to $releaseDir"
  Get-ChildItem $releaseDir | Select-Object Name, Length | Format-Table -AutoSize
} finally {
  Pop-Location
}
