<#
  make-scanline-portrait.ps1
  Converts any portrait image (.png or .jpg) into the horizontal-scanline
  pixelated art style used on the ePortfolio Home page (Reference 2 style,
  rendered on Reference 1's #F7F5EE cream canvas with #141413 ink).

  Zero external dependencies: uses Windows built-in .NET System.Drawing.

  Usage:
    powershell -ExecutionPolicy Bypass -File .\tools\make-scanline-portrait.ps1 `
      -InputPath "path\to\photo.jpg" `
      -OutputPath ".\assets\portrait.png"
#>

param(
  [Parameter(Mandatory = $true)]
  [string]$InputPath,

  [Parameter(Mandatory = $false)]
  [string]$OutputPath = ".\assets\portrait.png",

  [int]$Width = 720,
  [int]$Height = 720,
  [int]$RowHeight = 6,     # Height of each horizontal scanline band (in pixels)
  [int]$CellWidth = 4      # Horizontal pixel-step width for crisp blocky edges
)

Add-Type -AssemblyName System.Drawing

# Resolve full paths so .NET handles relative paths reliably
$resolvedInput = (Resolve-Path $InputPath).Path
$outDir = Split-Path -Parent $OutputPath
if ($outDir -and -not (Test-Path $outDir)) {
  New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
$resolvedOutput = Join-Path (Resolve-Path $outDir).Path (Split-Path -Leaf $OutputPath)

# 1. Load source photo and scale cleanly (keeps full head + hair intact, anchored to bottom)
$srcRaw = [System.Drawing.Image]::FromFile($resolvedInput)
$srcScaled = New-Object System.Drawing.Bitmap($Width, $Height)
$gSrc = [System.Drawing.Graphics]::FromImage($srcScaled)
$gSrc.Clear([System.Drawing.Color]::White)
$gSrc.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

$scale = [Math]::Min(($Width * 0.78) / $srcRaw.Width, ($Height * 0.86) / $srcRaw.Height)
$drawW = [int]($srcRaw.Width * $scale)
$drawH = [int]($srcRaw.Height * $scale)
$offsetX = [int](($Width - $drawW) * 0.28)
$offsetY = [int]($Height - $drawH)
$gSrc.DrawImage($srcRaw, $offsetX, $offsetY, $drawW, $drawH)
$gSrc.Dispose()
$srcRaw.Dispose()

# 2. Prepare the output canvas using Reference 1's palette (#F7F5EE background, #141413 ink)
$outBmp = New-Object System.Drawing.Bitmap($Width, $Height)
$gOut = [System.Drawing.Graphics]::FromImage($outBmp)
$bgColor = [System.Drawing.Color]::FromArgb(247, 245, 238)   # #F7F5EE
$inkColor = [System.Drawing.Color]::FromArgb(20, 20, 19)     # #141413
$gOut.Clear($bgColor)
$inkBrush = New-Object System.Drawing.SolidBrush($inkColor)

# 3. Walk row by row, measuring average brightness per horizontal cell
$rows = [int][Math]::Floor($Height / $RowHeight)
$cols = [int][Math]::Floor($Width / $CellWidth)

for ($r = 0; $r -lt $rows; $r++) {
  $y0 = $r * $RowHeight
  $rightmostSubjectX = -1

  for ($c = 0; $c -lt $cols; $c++) {
    $x0 = $c * $CellWidth

    # Compute average perceived brightness (0.0 = black, 1.0 = white) inside this cell
    $sumLum = 0.0
    $samples = 0
    for ($sy = 0; $sy -lt $RowHeight; $sy += 2) {
      for ($sx = 0; $sx -lt $CellWidth; $sx += 2) {
        $px = $srcScaled.GetPixel($x0 + $sx, $y0 + $sy)
        # Standard Rec. 709 luminance formula (how bright human eyes see RGB)
        $lum = (0.2126 * $px.R + 0.7152 * $px.G + 0.0722 * $px.B) / 255.0
        $sumLum += $lum
        $samples++
      }
    }
    $avgLum = $sumLum / $samples

    # Skip pure white background & very bright highlights (Reference 2 high-key lit look)
    if ($avgLum -gt 0.87) {
      continue
    }

    # Track the rightmost dark pixel in this row
    $rightmostSubjectX = $x0 + $CellWidth

    # Map brightness to line thickness using a high-key curve:
    # - Light skin tones stay crisp 1px horizontal lines (airy like Reference 2)
    # - Mid shadows become 2-3px lines
    # - Deep blacks (eyes, hair, dark shirt) become bold 4-5px blocks with a clean 1px gap
    $darkness = (0.87 - $avgLum) / 0.87
    $curved = [Math]::Pow($darkness, 1.75)

    $maxBar = $RowHeight - 1
    $barH = [int][Math]::Round($curved * $maxBar)
    if ($barH -lt 1 -and $darkness -gt 0.06) { $barH = 1 }
    if ($barH -le 0) { continue }

    # Gently thin the bottom 4 rows so the shoulders fade cleanly into the page
    if ($r -ge ($rows - 4) -and $barH -gt 1) {
      $fade = ($r - ($rows - 5))
      $barH = [Math]::Max(1, $barH - $fade)
    }

    # Center each horizontal bar vertically inside its scanline row
    $barY = $y0 + [int][Math]::Floor(($RowHeight - $barH) / 2)
    $gOut.FillRectangle($inkBrush, $x0, $barY, $CellWidth, $barH)
  }

  # 4. Add Reference 2's signature trailing horizontal lines on the upper-right side
  if ($r -ge 6 -and $r -le [int]($rows * 0.50)) {
    # Gentle diagonal sweep from upper-right with subtle stepped pixel jitter
    $progress = ($r - 6) / [Math]::Max(1, ($rows * 0.44))
    $jitter = (($r * 37) % 19) - 9
    $trailStart = [int]($Width * (0.64 + 0.18 * $progress) + $jitter * 2)
    if ($rightmostSubjectX -gt 0) {
      $trailStart = [Math]::Max($trailStart, $rightmostSubjectX + 32)
    }
    if ($trailStart -lt ($Width - 16)) {
      $lineY = $y0 + [int][Math]::Floor($RowHeight / 2)
      $gOut.FillRectangle($inkBrush, $trailStart, $lineY, $Width - $trailStart, 1)
    }
  }
}

# 5. Save final PNG and clean up GDI+ handles
$outBmp.Save($resolvedOutput, [System.Drawing.Imaging.ImageFormat]::Png)
$inkBrush.Dispose()
$gOut.Dispose()
$outBmp.Dispose()
$srcScaled.Dispose()

Write-Output "Saved scanline portrait to: $resolvedOutput"
