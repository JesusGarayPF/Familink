# Lanzador de la app Familink: abre la app en el emulador de Android,
# la version de escritorio (nodo familiar) o las dos, sin usar la terminal.
#
#   Doble clic en "Lanzador Familia.lnk" (carpeta del proyecto).
#   powershell -File lanzador.ps1 -Prueba   -> comprueba rutas y sale.
param([switch]$Prueba)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$Project = Split-Path $PSScriptRoot -Parent
$Config = @{
    Project    = $Project
    Flutter    = 'C:\dev\flutter\bin\flutter.bat'
    Sdk        = 'C:\dev\android-sdk'
    Adb        = 'C:\dev\android-sdk\platform-tools\adb.exe'
    Emulator   = 'C:\dev\android-sdk\emulator\emulator.exe'
    App        = 'R:\app'
    Package    = 'es.familia.red_familiar'
    DesktopExe = 'R:\app\build\windows\x64\runner\Debug\red_familiar.exe'
    Avd        = 'Familia'
    Avd2       = 'Familia2'
    AvdHome    = 'C:\dev\avd'
    # Cada emulador en su puerto fijo, para poder hablar con uno u otro.
    Port       = 5554
    Port2      = 5556
}
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio1\jbr'
$env:ANDROID_HOME = $Config.Sdk
$env:ANDROID_SDK_ROOT = $Config.Sdk
$env:ANDROID_AVD_HOME = 'C:\dev\avd'

# Las herramientas de Android y Dart fallan con la tilde de la ruta del
# usuario: se trabaja desde la unidad virtual R:.
if (-not (Test-Path 'R:\app')) { subst R: $Project | Out-Null }

if ($Prueba) {
    foreach ($k in 'Flutter', 'Adb', 'Emulator', 'App') {
        '{0,-9} {1}  {2}' -f $k, (Test-Path $Config[$k]), $Config[$k]
    }
    'Escritorio compilado: {0}' -f (Test-Path $Config.DesktopExe)
    'AVD: {0}' -f (Test-Path "C:\dev\avd\$($Config.Avd).ini")
    exit 0
}

# ------------------------------------------------------------ Trabajo
# Se ejecuta en segundo plano para que la ventana no se congele. Escribe
# su progreso en una cola que la ventana va mostrando.
$Worker = {
    param($Sync, $Config, $Task, $Rebuild)

    function Log([string]$m) { $Sync.Queue.Enqueue($m) }

    function Run([string]$cmd, [string]$cwd) {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = 'cmd.exe'
        $psi.Arguments = "/c $cmd"
        $psi.WorkingDirectory = $cwd
        $psi.UseShellExecute = $false
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.CreateNoWindow = $true
        $p = [System.Diagnostics.Process]::Start($psi)
        $err = $p.StandardError.ReadToEndAsync()
        while (-not $p.StandardOutput.EndOfStream) {
            $line = $p.StandardOutput.ReadLine()
            if ($line -and $line.Trim() -and $line -notmatch 'Kotlin Gradle Plugin|KGP|built-in-kotlin|plugin author|changelogs of these|If no such version|issue against a plugin|Future versions of Flutter') {
                Log ('   ' + $line.Trim())
            }
        }
        $p.WaitForExit()
        if ($p.ExitCode -ne 0) {
            $e = $err.Result
            if ($e) { Log ('   ' + $e.Trim()) }
            throw "Ha fallado: $cmd"
        }
    }

    # Habla con un emulador concreto (por su puerto).
    function Adb([string]$line, [int]$port = $Config.Port) {
        $out = & $Config.Adb -s "emulator-$port" $line.Split(' ') 2>$null
        return ($out | Out-String).Trim()
    }

    function Start-Emulator([string]$avd = $Config.Avd, [int]$port = $Config.Port) {
        $devices = (& $Config.Adb devices 2>$null | Out-String)
        if ($devices -match "emulator-$port\s+device") { Log "El móvil $avd ya estaba encendido."; Fix-EmulatorWindow; return }
        Log "Encendiendo el móvil $avd..."
        # Lo que escribe el emulador va a un archivo: si se cierra solo, ahí
        # está el motivo (p. ej. falta de espacio en el disco). Ya no se usa
        # «adb wait-for-device», que esperaba para siempre si no arrancaba.
        $log = Join-Path $env:TEMP "emulador-$avd.log"
        $emu = Start-Process -FilePath $Config.Emulator -ArgumentList "-avd $avd -port $port -no-metrics" `
            -WindowStyle Normal -PassThru -RedirectStandardOutput $log
        $limit = (Get-Date).AddMinutes(6)
        while ((Adb 'shell getprop sys.boot_completed' $port) -ne '1') {
            if ($emu.HasExited) {
                $why = Get-Content $log -ErrorAction SilentlyContinue | Where-Object { $_ -match 'FATAL|ERROR' } | Select-Object -Last 1
                if ($why -match 'Not enough space.*Available: ([\d.]+) MB.*need ([\d.]+) MB') {
                    throw ("No hay espacio en el disco para el móvil ${avd}: quedan $([int]$Matches[1]) MB y " +
                        "necesita $([int]$Matches[2]) MB. Libera espacio en C: y vuelve a probar.")
                }
                throw "El emulador $avd se ha cerrado al arrancar. $why"
            }
            if ((Get-Date) -gt $limit) { throw 'El emulador no ha terminado de arrancar en 6 minutos.' }
            Start-Sleep -Seconds 2
        }
        Log 'Emulador listo.'
        Fix-EmulatorWindow
    }

    # El segundo móvil se crea la primera vez copiando la configuración del
    # primero, pero con sus propios datos (vacío, sin familia).
    function Ensure-SecondAvd {
        $ini = Join-Path $Config.AvdHome "$($Config.Avd2).ini"
        if (Test-Path $ini) { return }
        Log 'Creando el segundo móvil (solo la primera vez)...'
        $dir = Join-Path $Config.AvdHome "$($Config.Avd2).avd"
        New-Item -ItemType Directory -Force $dir | Out-Null
        $conf = Get-Content (Join-Path $Config.AvdHome "$($Config.Avd).avd\config.ini")
        # Datos más pequeños que el primero (1,5 GB): solo sirve para restaurar
        # una copia y así cabe aunque el disco vaya justo.
        $conf = $conf | ForEach-Object {
            $_ -replace '^avd\.ini\.displayname=.*', "avd.ini.displayname=$($Config.Avd2)" -replace '^AvdId=.*', "AvdId=$($Config.Avd2)" `
               -replace '^disk\.dataPartition\.size=.*', 'disk.dataPartition.size=1536M'
        }
        $conf | Set-Content (Join-Path $dir 'config.ini') -Encoding ASCII
        @("avd.ini.encoding=UTF-8", "path=$dir", "path.rel=avd\$($Config.Avd2).avd", 'target=android-36') |
            Set-Content $ini -Encoding ASCII
    }

    # Copia las copias de seguridad del PC a Descargas del segundo móvil,
    # para poder elegirlas al restaurar.
    function Push-Backups([int]$port) {
        $zips = @()
        foreach ($d in "$env:USERPROFILE\Documents\Familia", "$env:USERPROFILE\Downloads") {
            if (Test-Path $d) { $zips += Get-ChildItem $d -Filter 'Familia*.zip' -File }
        }
        if (-not $zips) { Log 'No he encontrado copias (Familia*.zip) en Documentos\Familia ni en Descargas.'; return }
        foreach ($z in ($zips | Sort-Object LastWriteTime -Descending | Select-Object -First 3)) {
            & $Config.Adb -s "emulator-$port" push $z.FullName "/sdcard/Download/$($z.Name)" 2>$null | Out-Null
            Log "Copia puesta en Descargas del móvil: $($z.Name)"
        }
    }

    # El emulador ignora la posición guardada y, como su ventana es más alta
    # que la pantalla, se abre por encima del borde. La colocamos a mano.
    function Fix-EmulatorWindow {
        $limit = (Get-Date).AddSeconds(30)
        do {
            $wins = @(Get-Process | Where-Object { $_.Name -like 'qemu-system*' -and $_.MainWindowHandle -ne 0 } |
                    Sort-Object { $_.MainWindowTitle })
            if ($wins) { break }
            Start-Sleep -Milliseconds 500
        } while ((Get-Date) -lt $limit)
        if (-not $wins) { Log 'No encuentro la ventana del emulador.'; return }
        if (-not ('LanzadorWin' -as [type])) {
            Add-Type @"
using System; using System.Runtime.InteropServices;
public class LanzadorWin {
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
}
"@
        }
        Add-Type -AssemblyName System.Windows.Forms
        # Pantalla donde está ahora (o la principal) y su zona útil (sin la barra de tareas).
        $area = [System.Windows.Forms.Screen]::FromHandle($wins[0].MainWindowHandle).WorkingArea
        if ($area.Width -le 0) { $area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea }
        # Tamaño que cabe entero con margen, con la forma del móvil (20:9).
        $h = [Math]::Min(820, $area.Height - 40)
        $w = [int]($h * 1220 / 2712) + 16
        $gap = 24
        $total = $wins.Count * $w + ($wins.Count - 1) * $gap
        $x0 = $area.Left + [int](($area.Width - $total) / 2)
        $y = $area.Top + [int](($area.Height - $h) / 2)
        # El emulador a veces vuelve a moverse al terminar de pintar su marco:
        # se coloca dos veces, con una pausa en medio. Si hay dos móviles,
        # quedan uno al lado del otro.
        foreach ($i in 1..2) {
            for ($k = 0; $k -lt $wins.Count; $k++) {
                $hw = $wins[$k].MainWindowHandle
                [void][LanzadorWin]::ShowWindow($hw, 9)
                [void][LanzadorWin]::SetWindowPos($hw, [IntPtr]::Zero, $x0 + $k * ($w + $gap), $y, $w, $h, 0x0004)
            }
            if ($i -eq 1) { Start-Sleep -Seconds 2 }
        }
        foreach ($p in $wins) { [void][LanzadorWin]::SetForegroundWindow($p.MainWindowHandle) }
        Log $(if ($wins.Count -gt 1) { 'Ventanas de los emuladores colocadas una al lado de otra.' } else { 'Ventana del emulador centrada en la pantalla.' })
    }

    function Open-Android([string]$avd = $Config.Avd, [int]$port = $Config.Port) {
        Start-Emulator $avd $port
        $installed = (Adb "shell pm list packages $($Config.Package)" $port) -match $Config.Package
        $apk = Join-Path $Config.App 'build\app\outputs\flutter-apk\app-debug.apk'
        if ($Rebuild -or -not $installed) {
            if ($Rebuild -or -not (Test-Path $apk)) {
                Log 'Compilando la app de Android (1-3 minutos)...'
                Run "$($Config.Flutter) build apk --debug" $Config.App
            }
            Log 'Instalando en el emulador...'
            Run "$($Config.Adb) -s emulator-$port install -r build\app\outputs\flutter-apk\app-debug.apk" $Config.App
        }
        Log 'Abriendo la app en el emulador.'
        Adb "shell monkey -p $($Config.Package) -c android.intent.category.LAUNCHER 1" $port | Out-Null
    }

    function Open-SecondPhone {
        Ensure-SecondAvd
        Open-Android $Config.Avd2 $Config.Port2
        Push-Backups $Config.Port2
        Log 'En el segundo móvil: «Restaurar desde una copia» y elige el .zip de Descargas.'
        Log 'El primer móvil y sus datos no se tocan.'
    }

    function Open-Desktop {
        $running = Get-Process -Name 'red_familiar' -ErrorAction SilentlyContinue
        if ($running -and -not $Rebuild) { Log 'La version de escritorio ya esta abierta.'; return }
        if ($Rebuild -or -not (Test-Path $Config.DesktopExe)) {
            if ($running) { Log 'Cerrando la version de escritorio para recompilarla...'; $running | Stop-Process -Force; Start-Sleep 1 }
            Log 'Compilando la version de escritorio (1-3 minutos)...'
            Run "$($Config.Flutter) build windows --debug" $Config.App
        }
        Log 'Abriendo la version de escritorio.'
        Start-Process -FilePath $Config.DesktopExe -WorkingDirectory (Split-Path $Config.DesktopExe)
    }

    try {
        switch ($Task) {
            'android' { Open-Android }
            'desktop' { Open-Desktop }
            'both' { Open-Desktop; Open-Android }
            'fixwindow' { Fix-EmulatorWindow }
            'second' { Open-SecondPhone }
        }
        Log 'Hecho.'
        $Sync.Result = 'ok'
    } catch {
        Log ('ERROR: ' + $_.Exception.Message)
        $Sync.Result = 'error'
    } finally {
        $Sync.Done = $true
    }
}

# ------------------------------------------------------------ Ventana
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Familink - Lanzador'
$form.Size = New-Object System.Drawing.Size(560, 600)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 249, 247)

$title = New-Object System.Windows.Forms.Label
$title.Text = 'Familink'
$title.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 20)
$title.ForeColor = [System.Drawing.Color]::FromArgb(46, 107, 94)
$title.Location = New-Object System.Drawing.Point(24, 16)
$title.AutoSize = $true
$form.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = 'Elige dónde abrir la app'
$subtitle.Location = New-Object System.Drawing.Point(27, 60)
$subtitle.AutoSize = $true
$form.Controls.Add($subtitle)

function New-BigButton([string]$text, [int]$y) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point(24, $y)
    $b.Size = New-Object System.Drawing.Size(496, 52)
    $b.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 11)
    $b.FlatStyle = 'Flat'
    $b.BackColor = [System.Drawing.Color]::FromArgb(46, 107, 94)
    $b.ForeColor = [System.Drawing.Color]::White
    $b.FlatAppearance.BorderSize = 0
    $b.Cursor = 'Hand'
    $form.Controls.Add($b)
    return $b
}

$btnAndroid = New-BigButton 'Móvil  ·  Abrir en el emulador de Android' 96
$btnDesktop = New-BigButton 'PC  ·  Abrir la versión de escritorio (servidor)' 156
$btnBoth = New-BigButton 'Las dos a la vez' 216
$btnBoth.BackColor = [System.Drawing.Color]::FromArgb(79, 154, 134)

$chk = New-Object System.Windows.Forms.CheckBox
$chk.Text = 'Recompilar con los últimos cambios del código (tarda más)'
$chk.Location = New-Object System.Drawing.Point(26, 280)
$chk.AutoSize = $true
$form.Controls.Add($chk)

function New-SmallButton([string]$text, [int]$y) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point(24, $y)
    $b.Size = New-Object System.Drawing.Size(496, 32)
    $b.FlatStyle = 'Flat'
    $b.ForeColor = [System.Drawing.Color]::FromArgb(46, 107, 94)
    $b.Cursor = 'Hand'
    $form.Controls.Add($b)
    return $b
}

$btnSecond = New-SmallButton 'Segundo móvil vacío (para restaurar una copia sin tocar el primero)' 310
$btnFix = New-SmallButton 'Centrar las ventanas de los emuladores' 348

$log = New-Object System.Windows.Forms.TextBox
$log.Multiline = $true
$log.ReadOnly = $true
$log.ScrollBars = 'Vertical'
$log.Font = New-Object System.Drawing.Font('Consolas', 9)
$log.BackColor = [System.Drawing.Color]::White
$log.Location = New-Object System.Drawing.Point(24, 392)
$log.Size = New-Object System.Drawing.Size(496, 124)
$form.Controls.Add($log)

$status = New-Object System.Windows.Forms.Label
$status.Text = 'Listo.'
$status.Location = New-Object System.Drawing.Point(24, 524)
$status.Size = New-Object System.Drawing.Size(496, 24)
$form.Controls.Add($status)

$Sync = [hashtable]::Synchronized(@{ Queue = [System.Collections.Concurrent.ConcurrentQueue[string]]::new(); Done = $true; Result = '' })
$script:ps = $null

function Start-Task([string]$task) {
    foreach ($b in $btnAndroid, $btnDesktop, $btnBoth, $btnFix, $btnSecond) { $b.Enabled = $false }
    $chk.Enabled = $false
    $log.Clear()
    $status.Text = 'Trabajando...'
    $Sync.Done = $false
    $script:ps = [powershell]::Create()
    [void]$script:ps.AddScript($Worker).AddArgument($Sync).AddArgument($Config).AddArgument($task).AddArgument($chk.Checked)
    [void]$script:ps.BeginInvoke()
}

$btnAndroid.Add_Click({ Start-Task 'android' })
$btnDesktop.Add_Click({ Start-Task 'desktop' })
$btnBoth.Add_Click({ Start-Task 'both' })
$btnFix.Add_Click({ Start-Task 'fixwindow' })
$btnSecond.Add_Click({ Start-Task 'second' })

# Vuelca el progreso en la ventana.
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 250
$timer.Add_Tick({
    $line = $null
    while ($Sync.Queue.TryDequeue([ref]$line)) { $log.AppendText($line + [Environment]::NewLine) }
    if ($Sync.Done -and -not $btnAndroid.Enabled) {
        foreach ($b in $btnAndroid, $btnDesktop, $btnBoth, $btnFix, $btnSecond) { $b.Enabled = $true }
        $chk.Enabled = $true
        $status.Text = if ($Sync.Result -eq 'ok') { 'Hecho. Puedes cerrar esta ventana.' } else { 'Algo ha fallado: mira el registro de arriba.' }
        if ($script:ps) { $script:ps.Dispose(); $script:ps = $null }
    }
})
$timer.Start()

[void]$form.ShowDialog()
