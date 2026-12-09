# Instala Familink para este usuario de Windows (sin pedir permisos de
# administrador): copia la app a %LOCALAPPDATA%\Programs\Familink, crea los
# accesos directos y la abre. Lo ejecuta el instalador (familink-instalador.exe)
# desde la carpeta temporal donde se descomprime.
#
# Los datos de la familia NO van aqui: estan en Documentos (los guarda la app),
# asi que instalar una version nueva encima no borra nada.
#
# Solo caracteres ASCII: Windows PowerShell 5.1 lee mal los acentos.
$ErrorActionPreference = 'Stop'
try {
  $zip = Join-Path $PSScriptRoot 'familink.zip'
  $dest = Join-Path $env:LOCALAPPDATA 'Programs\Familink'
  $exe = Join-Path $dest 'red_familiar.exe'

  # Si la app esta abierta (al actualizar), se cierra primero.
  Get-Process red_familiar -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Milliseconds 1500

  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  New-Item -ItemType Directory -Force $dest | Out-Null
  Expand-Archive -LiteralPath $zip -DestinationPath $dest -Force

  # Accesos directos en el escritorio y en el menu Inicio.
  $shell = New-Object -ComObject WScript.Shell
  foreach ($dir in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    $lnk = $shell.CreateShortcut((Join-Path $dir 'Familink.lnk'))
    $lnk.TargetPath = $exe
    $lnk.WorkingDirectory = $dest
    $lnk.IconLocation = "$exe,0"
    $lnk.Description = 'Familink, la app de la familia'
    $lnk.Save()
  }

  # Para que aparezca en Configuracion > Aplicaciones (y se pueda quitar).
  $version = (Get-Content (Join-Path $dest 'version.txt') -ErrorAction SilentlyContinue | Select-Object -First 1)
  $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Familink'
  New-Item -Path $key -Force | Out-Null
  $uninstall = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $dest 'desinstalar.ps1') + '"'
  $values = @{
    DisplayName = 'Familink'
    DisplayVersion = "$version"
    Publisher = 'Familia'
    DisplayIcon = $exe
    InstallLocation = $dest
    UninstallString = $uninstall
    NoModify = 1
    NoRepair = 1
  }
  foreach ($k in $values.Keys) {
    $type = if ($values[$k] -is [int]) { 'DWord' } else { 'String' }
    New-ItemProperty -Path $key -Name $k -Value $values[$k] -PropertyType $type -Force | Out-Null
  }

  Start-Process -FilePath $exe -WorkingDirectory $dest
} catch {
  Add-Type -AssemblyName System.Windows.Forms
  [System.Windows.Forms.MessageBox]::Show("No se ha podido instalar Familink.`n`n$($_.Exception.Message)", 'Familink') | Out-Null
  exit 1
}
