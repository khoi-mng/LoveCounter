# Generates LoveCounter/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
# Palette: dark green -> baby yellow, balanced roughly half and half.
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

# Palette: forest green -> leaf green -> baby yellow
$forest = [System.Drawing.Color]::FromArgb(255, 10, 56, 36)
$leaf   = [System.Drawing.Color]::FromArgb(255, 56, 122, 77)
$yellow = [System.Drawing.Color]::FromArgb(255, 255, 240, 163)

# Balanced gradient: dark green holds the top-left, baby yellow the bottom-right.
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $forest, $yellow, 45.0)
$blend = New-Object System.Drawing.Drawing2D.ColorBlend(5)
$blend.Colors = [System.Drawing.Color[]]@($forest, $forest, $leaf, $yellow, $yellow)
$blend.Positions = [single[]]@(0.0, 0.14, 0.50, 0.86, 1.0)
$bg.InterpolationColors = $blend
$g.FillRectangle($bg, $rect)

$glowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$glowPath.AddEllipse(170, 110, 700, 700)
$glow = New-Object System.Drawing.Drawing2D.PathGradientBrush($glowPath)
$glow.CenterColor = [System.Drawing.Color]::FromArgb(40, 255, 255, 255)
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

# Soft dark green drop shadow under the heart so the white stays readable
# where the gradient turns baby yellow.
$shadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(9, 6, 40, 25))
for ($i = 0; $i -lt 24; $i++) {
    $g.TranslateTransform(0, 2.5)
    $g.FillPath($shadow, $heart)
}
$g.ResetTransform()

$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 255, 255))
$g.FillPath($white, $heart)

if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$bmp.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$bmp.Dispose()
Write-Output "wrote $outFile"
