param(
    [string]$ResourceDir = (Join-Path $PSScriptRoot '..\SOURCE\IDE_SourceCode\Resource')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class AnsiBrandNative {
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool DestroyIcon(IntPtr hIcon);
}
'@

function Convert-BlueToRed([System.Drawing.Bitmap]$Bitmap) {
    for ($y = 0; $y -lt $Bitmap.Height; $y++) {
        for ($x = 0; $x -lt $Bitmap.Width; $x++) {
            $c = $Bitmap.GetPixel($x, $y)
            # Preserve white background, navy text and antialiased grey pixels.
            $max = [Math]::Max($c.R, [Math]::Max($c.G, $c.B))
            $min = [Math]::Min($c.R, [Math]::Min($c.G, $c.B))
            if ($max - $min -gt 22 -and $min -lt 220 -and ($c.B -gt ($c.R + 12) -or $c.G -gt ($c.R + 12))) {
                $strength = [Math]::Min(1.0, [Math]::Max(0.0, ($max - $min) / 255.0))
                $r = [Math]::Min(255, [int]($max * 0.95 + 18 * $strength))
                $g = [Math]::Min(255, [int]($max * 0.42))
                $b = [Math]::Min(255, [int]($max * 0.38))
                $Bitmap.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($c.A, $r, $g, $b))
            }
        }
    }
}

$ansiBmp = Join-Path $ResourceDir 'HMG-ANSI.bmp'
$tmpBmp = "$ansiBmp.tmp"
$bmp = [System.Drawing.Bitmap]::new($ansiBmp)
try {
    Convert-BlueToRed $bmp
    $bmp.Save($tmpBmp, [System.Drawing.Imaging.ImageFormat]::Bmp)
} finally { $bmp.Dispose() }
Move-Item -LiteralPath $tmpBmp -Destination $ansiBmp -Force

$ansiIco = Join-Path $ResourceDir 'HMG-ANSI_icon.ico'
$tmpIco = "$ansiIco.tmp"

# Preserve every size in the ICO directory. Windows chooses among these
# entries for title bars, taskbar, DPI scaling and Explorer views.
$icoBytes = [IO.File]::ReadAllBytes($ansiIco)
$imageCount = [BitConverter]::ToUInt16($icoBytes, 4)
$images = New-Object System.Collections.Generic.List[byte[]]
$sizes = New-Object System.Collections.Generic.List[object]
for ($i = 0; $i -lt $imageCount; $i++) {
    $entry = 6 + (16 * $i)
    $width = $icoBytes[$entry]; if ($width -eq 0) { $width = 256 }
    $height = $icoBytes[$entry + 1]; if ($height -eq 0) { $height = 256 }
    $length = [BitConverter]::ToUInt32($icoBytes, $entry + 8)
    $offset = [BitConverter]::ToUInt32($icoBytes, $entry + 12)
    $ms = [IO.MemoryStream]::new($icoBytes, $offset, $length, $false)
    $source = [Drawing.Bitmap]::new($ms)
    $frame = [Drawing.Bitmap]::new($source.Width, $source.Height, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($frame)
    $g.DrawImage($source, 0, 0, $source.Width, $source.Height)
    $g.Dispose(); $source.Dispose(); $ms.Dispose()
    Convert-BlueToRed $frame
    $out = [IO.MemoryStream]::new()
    $frame.Save($out, [Drawing.Imaging.ImageFormat]::Png)
    $images.Add($out.ToArray())
    $sizes.Add([pscustomobject]@{ Width = $width; Height = $height })
    $out.Dispose(); $frame.Dispose()
}

$icoOut = [IO.MemoryStream]::new()
$writer = [IO.BinaryWriter]::new($icoOut)
$writer.Write([UInt16]0); $writer.Write([UInt16]1); $writer.Write([UInt16]$imageCount)
$offset = 6 + (16 * $imageCount)
for ($i = 0; $i -lt $imageCount; $i++) {
    $w = $sizes[$i].Width; $h = $sizes[$i].Height
    $writer.Write([byte]$(if ($w -eq 256) { 0 } else { $w }))
    $writer.Write([byte]$(if ($h -eq 256) { 0 } else { $h }))
    $writer.Write([byte]0); $writer.Write([byte]0)
    $writer.Write([UInt16]1); $writer.Write([UInt16]32)
    $writer.Write([UInt32]$images[$i].Length); $writer.Write([UInt32]$offset)
    $offset += $images[$i].Length
}
for ($i = 0; $i -lt $imageCount; $i++) { $writer.Write($images[$i]) }
$writer.Flush()
[IO.File]::WriteAllBytes($tmpIco, $icoOut.ToArray())
$writer.Dispose(); $icoOut.Dispose()
Move-Item -LiteralPath $tmpIco -Destination $ansiIco -Force

Write-Host "ANSI branding updated: $ansiBmp"
Write-Host "ANSI branding updated: $ansiIco"
