Add-Type -AssemblyName System.Drawing

function New-Icon([int]$size, [string]$path) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAlias'

    # Navy background with rounded corners (fill full, mask with rounded rect)
    $bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 34, 68))
    $radius = [int]($size * 0.17)
    $path2 = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path2.AddArc(0, 0, $radius*2, $radius*2, 180, 90)
    $path2.AddArc($size - $radius*2, 0, $radius*2, $radius*2, 270, 90)
    $path2.AddArc($size - $radius*2, $size - $radius*2, $radius*2, $radius*2, 0, 90)
    $path2.AddArc(0, $size - $radius*2, $radius*2, $radius*2, 90, 90)
    $path2.CloseFigure()
    $g.FillPath($bgBrush, $path2)

    # Scale factor
    $s = $size / 192.0

    # Gateway Arch using a thick pen to draw the arch curve
    $archPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 192, 192, 192), [float](12 * $s))

    # Draw arch as a series of points forming the catenary-like curve
    $points = @()
    for ($i = 0; $i -le 40; $i++) {
        $t = $i / 40.0
        $x = 36 + ($t * 120)  # from x=36 to x=156
        # Catenary-like: y = 152 - 124 * (1 - (2*t - 1)^4)
        $u = 2 * $t - 1
        $y = 152 - 124 * (1 - [Math]::Pow($u, 4))
        $points += New-Object System.Drawing.PointF([float]($x * $s), [float]($y * $s))
    }
    $g.DrawCurve($archPen, $points)

    # Ground line
    $groundPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150, 192, 192, 192), [float](4 * $s))
    $g.DrawLine($groundPen, [float](28 * $s), [float](155 * $s), [float](164 * $s), [float](155 * $s))

    # STL text
    $fontSize = [float](24 * $s)
    $font = New-Object System.Drawing.Font("Arial", $fontSize, [System.Drawing.FontStyle]::Bold)
    $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'
    $fmt.LineAlignment = 'Center'
    $textRect = New-Object System.Drawing.RectangleF(0, [float](162 * $s), $size, [float](30 * $s))
    $g.DrawString("STL", $font, $textBrush, $textRect, $fmt)

    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "Created $path ($size x $size)"
}

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
New-Icon 180 "$dir\icon-180.png"
New-Icon 192 "$dir\icon-192.png"
New-Icon 512 "$dir\icon-512.png"
