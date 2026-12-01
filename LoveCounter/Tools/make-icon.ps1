# Generates LoveCounter/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
# Requires Windows PowerShell (System.Drawing).

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'LoveCounter\Assets.xcassets\AppIcon.appiconset'
$outFile = Join-Path $outDir 'AppIcon-1024.png'

$size = 1024
$bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

$rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
$c1 = [System.Drawing.Color]::FromArgb(255, 255, 108, 150)
$c2 = [System.Drawing.Color]::FromArgb(255, 148, 108, 255)
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, 45.0)
$g.FillRectangle($bg, $rect)

$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse(170, 130, 700, 700)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
$glow.CenterColor = [System.Drawing.Color]::FromArgb(70, 255, 255, 255)
$glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
$g.FillPath($glow, $glowPath)

$heart = New-Object System.Drawing.Drawing2D.GraphicsPath
$heart.StartFigure()
$heart.AddBezier(512, 880, 372, 780, 176, 636, 176, 452)
$heart.AddBezier(176, 452, 176, 320, 268, 232, 384, 232)
$heart.AddBezier(384, 232, 448, 232, 496, 268, 512, 312)
$heart.AddBezier(512, 312, 528, 268, 576, 232, 640, 232)
$heart.AddBezier(640, 232, 756, 232, 848, 320, 848, 452)
$heart.AddBezier(848, 452, 848, 636, 652, 780, 512, 880)
$heart.CloseFigure()

$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 255, 255))
$g.FillPath($white, $heart)

if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$bmp.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$bmp.Dispose()
Write-Output "wrote $outFile"
