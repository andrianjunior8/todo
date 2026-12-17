# Membuat logo FokusTodo (icon.png + icon.ico) dan shortcut di Desktop.
# Jalankan: powershell -ExecutionPolicy Bypass -File install.ps1
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---------- Gambar logo 256x256 ----------
$S = 256
$bmp = New-Object System.Drawing.Bitmap $S, $S
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)

# Kotak membulat dengan gradasi
$r = 56
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(8, 8, $r, $r, 180, 90)
$path.AddArc($S - 8 - $r, 8, $r, $r, 270, 90)
$path.AddArc($S - 8 - $r, $S - 8 - $r, $r, $r, 0, 90)
$path.AddArc(8, $S - 8 - $r, $r, $r, 90, 90)
$path.CloseFigure()
$rect = New-Object System.Drawing.Rectangle 0, 0, $S, $S
$grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, ([System.Drawing.Color]::FromArgb(99,102,241)), ([System.Drawing.Color]::FromArgb(34,197,94)), 45
$g.FillPath($grad, $path)

# Lingkaran jam
$white = [System.Drawing.Color]::White
$penRing = New-Object System.Drawing.Pen $white, 14
$g.DrawEllipse($penRing, 48, 48, 160, 160)

# Tanda centang
$penCheck = New-Object System.Drawing.Pen $white, 22
$penCheck.StartCap = 'Round'; $penCheck.EndCap = 'Round'; $penCheck.LineJoin = 'Round'
$pts = [System.Drawing.Point[]]@(
  (New-Object System.Drawing.Point 88, 130),
  (New-Object System.Drawing.Point 118, 160),
  (New-Object System.Drawing.Point 172, 100)
)
$g.DrawLines($penCheck, $pts)

# Titik oranye (istirahat) di pojok kanan atas
$orange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245,158,11))
$g.FillEllipse($orange, 182, 26, 48, 48)
$g.DrawEllipse((New-Object System.Drawing.Pen $white, 6), 182, 26, 48, 48)
$g.Dispose()

$png = Join-Path $dir 'icon.png'
$bmp.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

# ---------- Konversi PNG -> ICO (PNG tersemat) ----------
$pngBytes = [System.IO.File]::ReadAllBytes($png)
$ico = Join-Path $dir 'icon.ico'
$fs = [System.IO.File]::Create($ico)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]1)     # header
$bw.Write([Byte]0); $bw.Write([Byte]0); $bw.Write([Byte]0); $bw.Write([Byte]0) # 256x256
$bw.Write([UInt16]1); $bw.Write([UInt16]32)
$bw.Write([UInt32]$pngBytes.Length); $bw.Write([UInt32]22)
$bw.Write($pngBytes)
$bw.Close()

# ---------- Shortcut Desktop ----------
$browser = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

$html = Join-Path $dir 'index.html'
$url = 'file:///' + ($html -replace '\\', '/' -replace ' ', '%20')
$desktop = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktop 'FokusTodo.lnk'

$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($lnkPath)
if ($browser) {
  $lnk.TargetPath = $browser
  $lnk.Arguments = "--app=`"$url`" --window-size=900,900"
} else {
  $lnk.TargetPath = $html
}
$lnk.WorkingDirectory = $dir
$lnk.IconLocation = "$ico,0"
$lnk.Description = 'FokusTodo - todo list dengan timer & sesi istirahat'
$lnk.Save()

Write-Host "Logo  : $ico"
Write-Host "Shortcut: $lnkPath"
Write-Host "Browser : $browser"
