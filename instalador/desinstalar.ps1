# Quita Familink de este usuario: la app, los accesos directos y su entrada en
# Aplicaciones. Los datos de la familia (en Documentos) se quedan: si se vuelve
# a instalar, aparece todo como estaba.
#
# Solo caracteres ASCII: Windows PowerShell 5.1 lee mal los acentos.
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Familink'
Get-Process red_familiar -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 1500
foreach ($dir in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
  Remove-Item (Join-Path $dir 'Familink.lnk') -Force -ErrorAction SilentlyContinue
}
Remove-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Familink' -Recurse -Force -ErrorAction SilentlyContinue
# Este mismo script esta dentro de la carpeta: se borra desde fuera.
Start-Process cmd.exe -ArgumentList "/c timeout /t 2 >nul & rmdir /s /q `"$dest`"" -WindowStyle Hidden
