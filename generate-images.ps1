Add-Type -AssemblyName System.Drawing

function New-Canvas($width, $height) {
  $bmp = [System.Drawing.Bitmap]::new($width, $height)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  return @{ Bitmap = $bmp; Graphics = $g }
}

function New-LinearBrush($rect, $c1, $c2, $angle) {
  return [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, $c1, $c2, [single]$angle)
}

function Fill-Background($g, $width, $height, $c1, $c2, $angle) {
  $rect = [System.Drawing.Rectangle]::new(0, 0, $width, $height)
  $brush = New-LinearBrush $rect $c1 $c2 $angle
  $g.FillRectangle($brush, $rect)
  $brush.Dispose()
}

function Add-Glow($g, $x, $y, $size, $color) {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $path.AddEllipse($x, $y, $size, $size)
  $brush = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
  $brush.CenterColor = $color
  $brush.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, $color))
  $g.FillEllipse($brush, $x, $y, $size, $size)
  $brush.Dispose()
  $path.Dispose()
}

function Add-NoiseDots($g, $width, $height, $count, $baseColor) {
  for ($i = 0; $i -lt $count; $i++) {
    $size = Get-Random -Minimum 2 -Maximum 8
    $x = Get-Random -Minimum 0 -Maximum $width
    $y = Get-Random -Minimum 0 -Maximum $height
    $alpha = Get-Random -Minimum 20 -Maximum 90
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb($alpha, $baseColor))
    $g.FillEllipse($brush, $x, $y, $size, $size)
    $brush.Dispose()
  }
}

function Draw-FieldRows($g, $width, $height, $top, $bottom, $lineColor) {
  $pen = [System.Drawing.Pen]::new($lineColor, 3)
  for ($i = 0; $i -lt 16; $i++) {
    $y = $top + (($bottom - $top) / 15 * $i)
    $g.DrawBezier(
      $pen,
      0, [int]$y,
      [int]($width * 0.28), [int]($y - 14),
      [int]($width * 0.72), [int]($y + 14),
      $width, [int]($y + 4)
    )
  }
  $pen.Dispose()
}

function Draw-FieldPatch($g, $x, $y, $width, $height, $c1, $c2, $lineColor) {
  $rect = [System.Drawing.Rectangle]::new($x, $y, $width, $height)
  $brush = New-LinearBrush $rect $c1 $c2 90
  $g.FillRectangle($brush, $rect)
  $brush.Dispose()
  $pen = [System.Drawing.Pen]::new($lineColor, 2)
  for ($i = 0; $i -lt 8; $i++) {
    $yy = $y + (($height / 8) * $i)
    $g.DrawBezier(
      $pen,
      $x, [int]$yy,
      [int]($x + ($width * 0.3)), [int]($yy - 6),
      [int]($x + ($width * 0.7)), [int]($yy + 6),
      $x + $width, [int]$yy
    )
  }
  $pen.Dispose()
}

function Draw-Leaf($g, $x, $y, $width, $height, $fillColor, $strokeColor) {
  $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
  $path.AddBezier($x, $y + $height, $x, $y + ($height * 0.35), $x + ($width * 0.2), $y, $x + ($width * 0.5), $y)
  $path.AddBezier($x + ($width * 0.5), $y, $x + ($width * 0.9), $y, $x + $width, $y + ($height * 0.35), $x + $width, $y + $height)
  $path.CloseFigure()
  $brush = [System.Drawing.SolidBrush]::new($fillColor)
  $pen = [System.Drawing.Pen]::new($strokeColor, 3)
  $g.FillPath($brush, $path)
  $g.DrawPath($pen, $path)
  $g.DrawLine($pen, [int]($x + ($width * 0.5)), [int]($y + 8), [int]($x + ($width * 0.5)), [int]($y + $height - 8))
  $brush.Dispose()
  $pen.Dispose()
  $path.Dispose()
}

function Draw-Phone($g, $x, $y, $width, $height) {
  $outerBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(235, 15, 22, 34))
  $innerBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 248, 248, 245))
  $accentBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 46, 110, 74))
  $mutedBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 226, 234, 226))
  $warningBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 211, 109, 59))
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(40, 255, 255, 255), 2)

  $g.FillRectangle($outerBrush, $x, $y, $width, $height)
  $g.FillRectangle($innerBrush, $x + 14, $y + 14, $width - 28, $height - 28)
  $g.FillRectangle($mutedBrush, $x + 30, $y + 38, $width - 60, 46)
  $g.FillRectangle($accentBrush, $x + 30, $y + 102, $width - 60, 120)
  $g.FillRectangle($mutedBrush, $x + 30, $y + 238, [int](($width - 72) / 2), 92)
  $g.FillRectangle($mutedBrush, $x + 42 + [int](($width - 72) / 2), $y + 238, [int](($width - 72) / 2), 92)
  $g.FillRectangle($warningBrush, $x + 30, $y + 348, $width - 60, 28)

  for ($i = 0; $i -lt 4; $i++) {
    $barHeight = 24 + ($i * 18)
    $g.FillRectangle([System.Drawing.Brushes]::White, $x + 46 + ($i * 26), $y + 170 - $barHeight, 16, $barHeight)
  }

  $g.DrawRectangle($pen, $x, $y, $width, $height)

  $pen.Dispose()
  $warningBrush.Dispose()
  $mutedBrush.Dispose()
  $accentBrush.Dispose()
  $innerBrush.Dispose()
  $outerBrush.Dispose()
}

function Draw-Tablet($g, $x, $y, $width, $height) {
  $frameBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(220, 12, 18, 30))
  $screenBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 241, 244, 240))
  $panelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 224, 235, 223))
  $greenBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 62, 120, 79))
  $orangeBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 220, 128, 62))
  $redBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 193, 58, 52))

  $g.FillRectangle($frameBrush, $x, $y, $width, $height)
  $g.FillRectangle($screenBrush, $x + 14, $y + 14, $width - 28, $height - 28)
  $g.FillRectangle($panelBrush, $x + 36, $y + 36, 170, $height - 72)
  $g.FillRectangle($greenBrush, $x + 230, $y + 44, $width - 270, 120)
  $g.FillRectangle($panelBrush, $x + 230, $y + 184, [int](($width - 288) / 2), 138)
  $g.FillRectangle($panelBrush, $x + 246 + [int](($width - 288) / 2), $y + 184, [int](($width - 288) / 2), 138)
  $g.FillRectangle($orangeBrush, $x + 230, $y + 342, $width - 270, 82)

  for ($i = 0; $i -lt 5; $i++) {
    $bw = 28
    $bh = 24 + ($i * 14)
    $bx = $x + 258 + ($i * 42)
    $by = $y + 130 - $bh
    $g.FillRectangle([System.Drawing.Brushes]::White, $bx, $by, $bw, $bh)
  }

  $g.FillEllipse($redBrush, $x + 74, $y + 74, 88, 88)
  $g.FillEllipse([System.Drawing.Brushes]::White, $x + 104, $y + 104, 28, 28)

  $redBrush.Dispose()
  $orangeBrush.Dispose()
  $greenBrush.Dispose()
  $panelBrush.Dispose()
  $screenBrush.Dispose()
  $frameBrush.Dispose()
}

function Draw-WorldNodes($g, $width, $height) {
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(70, 255, 255, 255), 3)
  $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(230, 255, 248, 236))
  $points = @(
    @{X=220;Y=230}, @{X=420;Y=150}, @{X=620;Y=260}, @{X=900;Y=180},
    @{X=1180;Y=260}, @{X=1380;Y=170}, @{X=1520;Y=340}, @{X=1250;Y=500},
    @{X=980;Y=560}, @{X=700;Y=470}, @{X=430;Y=560}, @{X=250;Y=430}
  )
  for ($i = 0; $i -lt ($points.Count - 1); $i++) {
    $g.DrawLine($pen, $points[$i].X, $points[$i].Y, $points[$i + 1].X, $points[$i + 1].Y)
  }
  $g.DrawLine($pen, $points[0].X, $points[0].Y, $points[3].X, $points[3].Y)
  $g.DrawLine($pen, $points[2].X, $points[2].Y, $points[8].X, $points[8].Y)
  $g.DrawLine($pen, $points[5].X, $points[5].Y, $points[9].X, $points[9].Y)
  foreach ($pt in $points) {
    $g.FillEllipse($brush, $pt.X - 10, $pt.Y - 10, 20, 20)
  }
  $pen.Dispose()
  $brush.Dispose()
}

function Draw-NewsCards($g, $x, $y, $width, $height) {
  $cardBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(230, 255, 250, 246))
  $accentBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 193, 58, 52))
  $greenBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 54, 118, 70))
  for ($i = 0; $i -lt 3; $i++) {
    $cardX = $x + ($i * ([int]($width / 3) + 12))
    $cardW = [int]($width / 3)
    if ($i % 2 -eq 0) {
      $stripeBrush = $accentBrush
    }
    else {
      $stripeBrush = $greenBrush
    }
    $g.FillRectangle($cardBrush, $cardX, $y, $cardW - 12, $height)
    $g.FillRectangle($stripeBrush, $cardX + 18, $y + 20, 120, 14)
    for ($r = 0; $r -lt 5; $r++) {
      $g.FillRectangle([System.Drawing.Brushes]::Gainsboro, $cardX + 18, $y + 54 + ($r * 28), $cardW - 48, 10)
    }
  }
  $greenBrush.Dispose()
  $accentBrush.Dispose()
  $cardBrush.Dispose()
}

function Save-Image($canvas, $path) {
  $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $canvas.Graphics.Dispose()
  $canvas.Bitmap.Dispose()
}

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$img = Join-Path $root 'images'

# hero-home
$canvas = New-Canvas 1920 1080
$g = $canvas.Graphics
Fill-Background $g 1920 1080 ([System.Drawing.Color]::FromArgb(22, 30, 34)) ([System.Drawing.Color]::FromArgb(67, 110, 63)) 15
Add-Glow $g 1240 60 520 ([System.Drawing.Color]::FromArgb(120, 246, 190, 112))
Draw-FieldRows $g 1920 1080 610 1030 ([System.Drawing.Color]::FromArgb(110, 184, 132, 86))
Draw-FieldPatch $g 0 700 920 380 ([System.Drawing.Color]::FromArgb(54, 82, 45)) ([System.Drawing.Color]::FromArgb(92, 138, 72)) ([System.Drawing.Color]::FromArgb(120, 205, 170, 98))
Draw-Phone $g 1220 250 300 560
Draw-Tablet $g 930 300 620 420
Draw-Leaf $g 180 250 210 250 ([System.Drawing.Color]::FromArgb(220, 86, 152, 84)) ([System.Drawing.Color]::FromArgb(160, 233, 236, 226))
Add-NoiseDots $g 1920 1080 80 ([System.Drawing.Color]::FromArgb(255, 244, 240, 230))
Save-Image $canvas (Join-Path $img 'hero-home.png')

# operations-network
$canvas = New-Canvas 1600 1000
$g = $canvas.Graphics
Fill-Background $g 1600 1000 ([System.Drawing.Color]::FromArgb(20, 42, 36)) ([System.Drawing.Color]::FromArgb(66, 122, 68)) 12
Add-Glow $g 1120 120 360 ([System.Drawing.Color]::FromArgb(95, 238, 192, 136))
Draw-FieldPatch $g 0 560 760 440 ([System.Drawing.Color]::FromArgb(47, 86, 54)) ([System.Drawing.Color]::FromArgb(82, 135, 73)) ([System.Drawing.Color]::FromArgb(110, 196, 149, 92))
Draw-Tablet $g 120 180 760 460
Draw-Phone $g 1060 210 250 470
Draw-Leaf $g 1160 650 120 150 ([System.Drawing.Color]::FromArgb(230, 94, 168, 93)) ([System.Drawing.Color]::FromArgb(170, 245, 242, 232))
Add-NoiseDots $g 1600 1000 50 ([System.Drawing.Color]::FromArgb(255, 245, 240, 228))
Save-Image $canvas (Join-Path $img 'operations-network.png')

# service-field
$canvas = New-Canvas 1920 1080
$g = $canvas.Graphics
Fill-Background $g 1920 1080 ([System.Drawing.Color]::FromArgb(29, 28, 24)) ([System.Drawing.Color]::FromArgb(106, 140, 69)) 18
Add-Glow $g 1320 120 420 ([System.Drawing.Color]::FromArgb(120, 255, 200, 120))
Draw-FieldPatch $g 0 620 1920 460 ([System.Drawing.Color]::FromArgb(72, 108, 58)) ([System.Drawing.Color]::FromArgb(116, 156, 82)) ([System.Drawing.Color]::FromArgb(130, 214, 182, 100))
Draw-Leaf $g 240 240 190 220 ([System.Drawing.Color]::FromArgb(230, 104, 166, 86)) ([System.Drawing.Color]::FromArgb(170, 240, 236, 226))
Draw-Leaf $g 430 300 130 160 ([System.Drawing.Color]::FromArgb(220, 118, 178, 98)) ([System.Drawing.Color]::FromArgb(150, 240, 236, 226))
Draw-Tablet $g 1080 230 620 390
Add-NoiseDots $g 1920 1080 60 ([System.Drawing.Color]::FromArgb(255, 247, 243, 230))
Save-Image $canvas (Join-Path $img 'service-field.png')

# mobile-platform
$canvas = New-Canvas 1600 1000
$g = $canvas.Graphics
Fill-Background $g 1600 1000 ([System.Drawing.Color]::FromArgb(20, 33, 52)) ([System.Drawing.Color]::FromArgb(50, 106, 128)) 18
Add-Glow $g 1180 100 360 ([System.Drawing.Color]::FromArgb(110, 132, 216, 233))
Draw-Tablet $g 140 200 840 500
Draw-Phone $g 1120 160 270 540
for ($i = 0; $i -lt 6; $i++) {
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(60, 255, 255, 255), 2)
  $g.DrawArc($pen, 90 + ($i * 22), 760 + ($i * 6), 1260, 180, 200, 120)
  $pen.Dispose()
}
Add-NoiseDots $g 1600 1000 40 ([System.Drawing.Color]::FromArgb(255, 242, 247, 248))
Save-Image $canvas (Join-Path $img 'mobile-platform.png')

# culture-team
$canvas = New-Canvas 1920 1080
$g = $canvas.Graphics
Fill-Background $g 1920 1080 ([System.Drawing.Color]::FromArgb(36, 24, 23)) ([System.Drawing.Color]::FromArgb(153, 90, 56)) 18
Add-Glow $g 1280 90 430 ([System.Drawing.Color]::FromArgb(120, 255, 212, 170))
Draw-Tablet $g 1040 220 620 380
Draw-Leaf $g 190 250 160 200 ([System.Drawing.Color]::FromArgb(210, 195, 92, 67)) ([System.Drawing.Color]::FromArgb(150, 245, 236, 228))
Draw-Leaf $g 340 320 110 140 ([System.Drawing.Color]::FromArgb(220, 108, 158, 84)) ([System.Drawing.Color]::FromArgb(120, 245, 236, 228))
for ($i = 0; $i -lt 4; $i++) {
  $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(200, 245, 239, 232))
  $g.FillEllipse($brush, 420 + ($i * 110), 530 + (($i % 2) * 35), 72, 72)
  $brush.Dispose()
}
for ($i = 0; $i -lt 3; $i++) {
  $pen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(120, 255, 240, 225), 5)
  $g.DrawLine($pen, 456 + ($i * 110), 566, 1090, 390)
  $pen.Dispose()
}
Add-NoiseDots $g 1920 1080 50 ([System.Drawing.Color]::FromArgb(255, 247, 241, 231))
Save-Image $canvas (Join-Path $img 'culture-team.png')

# culture-values
$canvas = New-Canvas 1600 1000
$g = $canvas.Graphics
Fill-Background $g 1600 1000 ([System.Drawing.Color]::FromArgb(30, 34, 30)) ([System.Drawing.Color]::FromArgb(118, 110, 66)) 18
Add-Glow $g 1180 80 320 ([System.Drawing.Color]::FromArgb(105, 255, 221, 163))
Draw-NewsCards $g 120 210 980 350
Draw-Leaf $g 1190 210 170 210 ([System.Drawing.Color]::FromArgb(225, 93, 152, 78)) ([System.Drawing.Color]::FromArgb(160, 245, 241, 228))
Draw-Leaf $g 1290 420 120 150 ([System.Drawing.Color]::FromArgb(210, 190, 113, 63)) ([System.Drawing.Color]::FromArgb(120, 245, 241, 228))
for ($i = 0; $i -lt 4; $i++) {
  $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(210, 246, 244, 239))
  $g.FillRectangle($brush, 180 + ($i * 240), 640, 180, 90)
  $brush.Dispose()
}
Save-Image $canvas (Join-Path $img 'culture-values.png')

# news-update
$canvas = New-Canvas 1920 1080
$g = $canvas.Graphics
Fill-Background $g 1920 1080 ([System.Drawing.Color]::FromArgb(24, 31, 45)) ([System.Drawing.Color]::FromArgb(134, 71, 54)) 20
Add-Glow $g 1400 100 430 ([System.Drawing.Color]::FromArgb(110, 248, 197, 144))
Draw-NewsCards $g 150 220 1180 420
Draw-FieldPatch $g 0 760 1920 320 ([System.Drawing.Color]::FromArgb(55, 88, 59)) ([System.Drawing.Color]::FromArgb(93, 133, 76)) ([System.Drawing.Color]::FromArgb(110, 205, 169, 104))
Draw-Phone $g 1450 250 230 430
Save-Image $canvas (Join-Path $img 'news-update.png')

# contact-network
$canvas = New-Canvas 1920 1080
$g = $canvas.Graphics
Fill-Background $g 1920 1080 ([System.Drawing.Color]::FromArgb(22, 29, 35)) ([System.Drawing.Color]::FromArgb(72, 101, 120)) 18
Add-Glow $g 1480 110 400 ([System.Drawing.Color]::FromArgb(115, 225, 209, 181))
Draw-WorldNodes $g 1920 1080
Draw-Phone $g 1350 220 240 470
Draw-Leaf $g 250 680 140 180 ([System.Drawing.Color]::FromArgb(220, 89, 153, 84)) ([System.Drawing.Color]::FromArgb(150, 240, 242, 234))
Add-NoiseDots $g 1920 1080 40 ([System.Drawing.Color]::FromArgb(255, 244, 244, 240))
Save-Image $canvas (Join-Path $img 'contact-network.png')
