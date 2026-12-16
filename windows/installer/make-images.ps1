# SPDX-License-Identifier: GPL-3.0-or-later
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$out = Join-Path $PSScriptRoot 'images'
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force $out | Out-Null

$logo = [System.Drawing.Bitmap]::FromFile((Join-Path $root 'assets\logo\lanna.png'))
$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile((Join-Path $root 'assets\fonts\Newsreader.ttf'))
$serif = $fonts.Families[0]

function Get-Color([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

$themes = @{
    light = @{
        page = '#FBF7EE'; panel = '#EFE7D8'; ink = '#2B2723'; accent = '#A6483C'
        primary = '#A6483C'; primaryDisabled = '#E4DBCC'; border = '#CFC6B6'; borderDisabled = '#E4DBCC'
        disc = $null
    }
    dark = @{
        page = '#121116'; panel = '#0D0D10'; ink = '#E9E4DA'; accent = '#E8968D'
        primary = '#E8968D'; primaryDisabled = '#2A2831'; border = '#3A3842'; borderDisabled = '#26242C'
        disc = '#F0E6DF'
    }
}

function New-Canvas([int]$w, [int]$h, $format) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, $format
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    return $bmp, $g
}

function Draw-Cat($g, $theme, [single]$x, [single]$y, [single]$size) {
    if ($theme.disc) {
        $g.FillEllipse((New-Object System.Drawing.SolidBrush (Get-Color $theme.disc)), $x, $y, $size, $size)
        $inset = $size * 0.12
        $g.DrawImage($logo, $x + $inset, $y + $inset, $size - 2 * $inset, $size - 2 * $inset)
    } else {
        $g.DrawImage($logo, $x, $y, $size, $size)
    }
}

function New-RoundedPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

$argb = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
$rgb = [System.Drawing.Imaging.PixelFormat]::Format24bppRgb
$png = [System.Drawing.Imaging.ImageFormat]::Png
$bmpFormat = [System.Drawing.Imaging.ImageFormat]::Bmp

foreach ($name in $themes.Keys) {
    $theme = $themes[$name]

    foreach ($w in 164, 205, 246, 328, 410) {
        $s = $w / 164
        $h = [int][Math]::Round(314 * $s)
        $bmp, $g = New-Canvas $w $h $argb
        $g.Clear((Get-Color $theme.panel))
        $cat = 136 * $s
        $catY = 60 * $s
        Draw-Cat $g $theme (($w - $cat) / 2) $catY $cat
        $font = New-Object System.Drawing.Font $serif, ([single](24 * $s)), ([System.Drawing.FontStyle]::Regular), ([System.Drawing.GraphicsUnit]::Pixel)
        $center = New-Object System.Drawing.StringFormat
        $center.Alignment = 'Center'
        $textY = $catY + $cat + 10 * $s
        $g.DrawString('Lanna', $font, (New-Object System.Drawing.SolidBrush (Get-Color $theme.ink)), (New-Object System.Drawing.RectangleF 0, $textY, $w, (40 * $s)), $center)
        $lineW = 28 * $s
        $g.FillRectangle((New-Object System.Drawing.SolidBrush (Get-Color $theme.accent)), (($w - $lineW) / 2), ($textY + 40 * $s), $lineW, [Math]::Max(2, 2 * $s))
        $bmp.Save((Join-Path $out "wizard-$name-$w.png"), $png)
        $g.Dispose(); $bmp.Dispose()
    }

    foreach ($w in 55, 69, 83, 110, 138) {
        $bmp, $g = New-Canvas $w $w $argb
        $g.Clear([System.Drawing.Color]::Transparent)
        $cat = [Math]::Round($w * 0.7)
        Draw-Cat $g $theme (($w - $cat) / 2) (($w - $cat) / 2) $cat
        $bmp.Save((Join-Path $out "small-$name-$w.png"), $png)
        $g.Dispose(); $bmp.Dispose()
    }

    $kinds = @{
        primary = @{ fill = $theme.primary; border = $null }
        primarydisabled = @{ fill = $theme.primaryDisabled; border = $null }
        secondary = @{ fill = $null; border = $theme.border }
        secondarydisabled = @{ fill = $null; border = $theme.borderDisabled }
    }
    foreach ($kind in $kinds.Keys) {
        foreach ($scale in 100, 125, 150, 200, 250) {
            $s = $scale / 100
            $w = [int][Math]::Round(104 * $s)
            $h = [int][Math]::Round(34 * $s)
            $bmp, $g = New-Canvas $w $h $rgb
            $g.Clear((Get-Color $theme.page))
            $stroke = [Math]::Max(1, [Math]::Round($s))
            $half = $stroke / 2
            $path = New-RoundedPath $half $half ($w - $stroke - 1) ($h - $stroke - 1) (8 * $s)
            $style = $kinds[$kind]
            if ($style.fill) { $g.FillPath((New-Object System.Drawing.SolidBrush (Get-Color $style.fill)), $path) }
            if ($style.border) { $g.DrawPath((New-Object System.Drawing.Pen (Get-Color $style.border), $stroke), $path) }
            $bmp.Save((Join-Path $out "button-$name-$kind-$scale.bmp"), $bmpFormat)
            $g.Dispose(); $bmp.Dispose()
        }
    }
}

$logo.Dispose()
Get-ChildItem $out | Measure-Object -Property Length -Sum | ForEach-Object { "$($_.Count) imágenes, $([Math]::Round($_.Sum / 1KB)) KB" }
