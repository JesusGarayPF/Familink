# Junta la version de escritorio ya compilada (flutter build windows --release)
# en un solo instalador: Para subir\familink-instalador.exe.
#
# Se hace con IExpress, que viene con Windows: un .exe que se descomprime y
# ejecuta instalar.ps1. Lo llama crear-instalador.cmd.
#
# Solo caracteres ASCII: Windows PowerShell 5.1 lee mal los acentos.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$release = Join-Path $root 'app\build\windows\x64\runner\Release'
$stage = Join-Path $root 'app\build\instalador'
$out = Join-Path $root 'Para subir'

if (-not (Test-Path (Join-Path $release 'red_familiar.exe'))) { throw "No esta compilada la version de escritorio: $release" }
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
$app = Join-Path $stage 'app'
New-Item -ItemType Directory -Force $app | Out-Null
Copy-Item (Join-Path $release '*') $app -Recurse

# Las bibliotecas de Visual C++ van junto a la app: asi funciona aunque el
# otro ordenador no las tenga instaladas.
$crt = Get-ChildItem 'C:\Program Files\Microsoft Visual Studio', 'C:\Program Files (x86)\Microsoft Visual Studio' -Recurse -Directory -Filter 'Microsoft.VC14*.CRT' -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -match '\\Redist\\MSVC\\[^\\]+\\x64\\' } |
  Sort-Object FullName -Descending | Select-Object -First 1
if ($null -eq $crt) { throw 'No se encuentran las bibliotecas de Visual C++ (Redist x64)' }
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
  Copy-Item (Join-Path $crt.FullName $dll) $app
}

$version = (Select-String -Path (Join-Path $root 'app\pubspec.yaml') -Pattern '^version:\s*([0-9.]+)').Matches[0].Groups[1].Value
Set-Content -Path (Join-Path $app 'version.txt') -Value $version -Encoding ascii
Copy-Item (Join-Path $PSScriptRoot 'desinstalar.ps1') $app
Copy-Item (Join-Path $PSScriptRoot 'instalar.ps1') $stage
Compress-Archive -Path (Join-Path $app '*') -DestinationPath (Join-Path $stage 'familink.zip') -CompressionLevel Optimal

$target = Join-Path $stage 'familink-instalador.exe'
$sed = @"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=0
HideExtractAnimation=0
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=%PostInstallCmd%
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=
DisplayLicense=
FinishMessage=
TargetName=$target
FriendlyName=Familink
AppLaunched=powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File instalar.ps1
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
FILE0="instalar.ps1"
FILE1="familink.zip"
[SourceFiles]
SourceFiles0=$stage\
[SourceFiles0]
%FILE0%=
%FILE1%=
"@
$sedFile = Join-Path $stage 'familink.sed'
Set-Content -Path $sedFile -Value $sed -Encoding ascii
Start-Process -FilePath "$env:WINDIR\System32\iexpress.exe" -ArgumentList '/N', '/Q', $sedFile -Wait
if (-not (Test-Path $target)) { throw 'IExpress no ha creado el instalador' }

if (-not (Test-Path $out)) { New-Item -ItemType Directory $out | Out-Null }
Copy-Item $target (Join-Path $out 'familink-instalador.exe') -Force
$mb = [math]::Round((Get-Item $target).Length / 1MB, 1)
Write-Host " Listo: Para subir\familink-instalador.exe ($mb MB, version $version)"
