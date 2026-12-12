param(
  [string]$Publisher = 'CN=Rafstoran Test',
  [string]$CertificateThumbprint
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

$release = 'build\windows\x64\runner\Release'
if (-not (Test-Path "$release\backoffice.exe")) { throw 'Build first: flutter build windows --release' }
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\d+\.\d+\.\d+)').Matches[0].Groups[1].Value
$layout = 'build\windows\msix'
$package = 'build\windows\rafstoran-backoffice.msix'
Remove-Item $layout, $package -Recurse -Force -ErrorAction SilentlyContinue

Copy-Item $release $layout -Recurse
Copy-Item windows\packaging\Assets "$layout\Assets" -Recurse
(Get-Content windows\packaging\AppxManifest.xml -Raw).Replace('$(Version)', "$version.0").Replace('$(Publisher)', $Publisher) |
  Set-Content "$layout\AppxManifest.xml" -Encoding utf8

$kit = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64\makeappx.exe' |
  Sort-Object FullName | Select-Object -Last 1 | Split-Path
& "$kit\makeappx.exe" pack /o /d $layout /p $package
if ($LASTEXITCODE) { throw 'makeappx failed' }

if (-not $CertificateThumbprint) {
  $certificate = New-SelfSignedCertificate -Type Custom -Subject $Publisher -KeyUsage DigitalSignature `
    -FriendlyName 'Rafstoran test signing' -CertStoreLocation Cert:\CurrentUser\My `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
  $CertificateThumbprint = $certificate.Thumbprint
  Export-Certificate -Cert $certificate -FilePath build\windows\rafstoran-test.cer | Out-Null
}
& "$kit\signtool.exe" sign /fd SHA256 /sha1 $CertificateThumbprint /s My $package
if ($LASTEXITCODE) { throw 'signtool failed' }
Write-Output "Packaged $package ($version.0, $Publisher)"
