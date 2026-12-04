# 건강한 여행노트 — 청록 바다 + 선셋 오렌지: 대문 1920x600 / 프로필 600x600 / 모바일 커버 1080x1080 / 메뉴 위젯 170x400
# 노을 하늘 + 해 + 바다 물결 + 야자수 + 비행기 점선 + 심박 하트 + 노을빛 금속 글자
# 주의: PowerShell 변수는 대소문자를 가리지 않는다 → 반복문 변수 이름이 위 이름과 겹치지 않게
param([string]$Title = "건강한 여행노트", [string]$Line1 = "건강한", [string]$Line2 = "여행노트",
      [string]$Kicker = "HEALTHY TRAVEL NOTE", [string]$PWord = "T R A V E L", [string]$PKick = "HEALTH & TRIP",
      [string]$Menus = "건강정보,여행정보,맛집,꿀팁")
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "design\blog_healthtravel"
New-Item -ItemType Directory -Force $out | Out-Null
$font = "Malgun Gothic"
function Col($h) { [Drawing.ColorTranslator]::FromHtml($h) }
function Alp($a, $c) { [Drawing.Color]::FromArgb($a, $c) }
function PF($x, $y) { New-Object Drawing.PointF ([single]$x), ([single]$y) }
$skyTop = Col "#03242F"; $skyMid = Col "#0B5566"; $skyWarm = Col "#F47B4A"; $skyGlow = Col "#FFC27A"
$seaTop = Col "#0E7C86"; $seaDeep = Col "#03303A"; $band = Col "#031E27"
$gLight = Col "#FFF6E3"; $gMid = Col "#FFD27A"; $gDark = Col "#F2703A"; $gLow = Col "#FFE9C2"; $gEdge = Col "#3A1408"
$coral = Col "#FF6A5C"; $mint = Col "#7FF0E6"; $cream = Col "#FFF4E0"; $silh = Col "#04161D"
$center = New-Object Drawing.StringFormat; $center.Alignment = 'Center'; $center.LineAlignment = 'Center'
$clear = [Drawing.Color]::FromArgb(0, 0, 0, 0)

function Canvas($w, $h) {
  $b = New-Object Drawing.Bitmap $w, $h; $g = [Drawing.Graphics]::FromImage($b)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'
  return $b, $g
}
# 노을빛 금속 붓 (크림 → 금 → 오렌지 → 금 → 크림)
function SunBrush($rect, $angle) {
  $lb = New-Object Drawing.Drawing2D.LinearGradientBrush $rect, $gLight, $gLow, $angle
  $cb = New-Object Drawing.Drawing2D.ColorBlend 6
  $cb.Colors = @($gLight, $gMid, $gDark, $gMid, $gLight, $gLow)
  $cb.Positions = @([single]0, [single]0.38, [single]0.55, [single]0.7, [single]0.9, [single]1)
  $lb.InterpolationColors = $cb; return $lb
}
# 노을 하늘 + 해 + 바다. $hz = 수평선 높이, $sx/$sr = 해 위치·크기
function Scene($g, $w, $h, $hz, $sx, $sr, $seed) {
  $sk = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.RectangleF 0, -1, $w, ($hz + 2)), $skyTop, $skyWarm, 90.0
  $cb = New-Object Drawing.Drawing2D.ColorBlend 5
  $cb.Colors = @($skyTop, $skyMid, (Col "#3E7A7E"), $skyWarm, $skyGlow)
  $cb.Positions = @([single]0, [single]0.42, [single]0.68, [single]0.9, [single]1)
  $sk.InterpolationColors = $cb
  $g.FillRectangle($sk, 0, 0, $w, $hz)
  # 별빛
  $rnd = New-Object Random $seed
  for ($i = 0; $i -lt [int]($w / 14); $i++) {
    $px = $rnd.Next(0, $w); $py = $rnd.Next(0, [int]($hz * 0.5)); $ps = $rnd.Next(1, 3)
    $g.FillEllipse((New-Object Drawing.SolidBrush (Alp ($rnd.Next(60, 170)) $cream)), $px, $py, $ps, $ps)
  }
  # 해 빛무리 + 해
  $gp = New-Object Drawing.Drawing2D.GraphicsPath; $gp.AddEllipse($sx - $sr*3.2, $hz - $sr*3.2, $sr*6.4, $sr*6.4)
  $gb = New-Object Drawing.Drawing2D.PathGradientBrush $gp; $gb.CenterColor = (Alp 150 $skyGlow); $gb.SurroundColors = @($clear)
  $g.FillPath($gb, $gp)
  $sun = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.RectangleF ($sx - $sr), ($hz - $sr - 1), ($sr*2), ($sr*2 + 2)), (Col "#FFF1C9"), $coral, 90.0
  $g.FillEllipse($sun, $sx - $sr, $hz - $sr, $sr*2, $sr*2)
  # 해에 걸친 가는 띠 (노을 느낌)
  for ($k = 1; $k -le 3; $k++) { $g.FillRectangle((New-Object Drawing.SolidBrush (Alp 90 $skyWarm)), $sx - $sr, $hz - $sr*0.22*$k - 2, $sr*2, 2 + $k) }
  # 바다
  $sea = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.RectangleF 0, ($hz - 1), $w, ($h - $hz + 2)), $seaTop, $seaDeep, 90.0
  $g.FillRectangle($sea, 0, $hz, $w, $h - $hz)
  $g.FillRectangle((New-Object Drawing.SolidBrush (Alp 200 $skyGlow)), 0, $hz, $w, 2)
  # 해 그림자 (물 위 반짝임)
  for ($ry = $hz + 6; $ry -lt $h; $ry += 9) {
    $t = ($ry - $hz) / [math]::Max(1, ($h - $hz)); $rw = $sr * (1.6 - $t * 0.9) * (0.7 + $rnd.NextDouble() * 0.6)
    $g.FillRectangle((New-Object Drawing.SolidBrush (Alp ([int](190 * (1 - $t))) $gMid)), $sx - $rw/2 + $rnd.Next(-10, 10), $ry, $rw, 3)
  }
  # 물결
  for ($wv = 0; $wv -lt 4; $wv++) {
    $wy = $hz + ($h - $hz) * (0.25 + $wv * 0.2); $pts = @()
    for ($wx = 0; $wx -le $w; $wx += 10) { $pts += PF $wx ($wy + [math]::Sin($wx / 90 + $wv) * 3) }
    $g.DrawCurve((New-Object Drawing.Pen (Alp 60 $mint), 1.5), $pts)
  }
}
# 야자수 실루엣
function Palm($g, [double]$bx, [double]$by, [double]$s, [double]$lean) {
  $topX = $bx + $lean * $s; $topY = $by - $s
  $tp = New-Object Drawing.Pen $silh, ($s * 0.055); $tp.StartCap = 'Round'; $tp.EndCap = 'Round'
  $g.DrawBezier($tp, (PF $bx $by), (PF ($bx + $lean*$s*0.1) ($by - $s*0.4)), (PF ($topX - $lean*$s*0.2) ($by - $s*0.8)), (PF $topX $topY))
  foreach ($ang in @(-170, -140, -105, -70, -35, -8, 200)) {
    $rad = $ang * [math]::PI / 180; $L = $s * 0.55
    $dx = [math]::Cos($rad); $dy = [math]::Sin($rad); $nx = -$dy; $ny = $dx; $lw = $s * 0.07
    $tipX = $topX + $dx*$L; $tipY = $topY + $dy*$L + $L*0.45
    $m1x = $topX + $dx*$L*0.4; $m1y = $topY + $dy*$L*0.4 + $L*0.05
    $m2x = $topX + $dx*$L*0.75; $m2y = $topY + $dy*$L*0.75 + $L*0.22
    $lp = New-Object Drawing.Drawing2D.GraphicsPath
    $lp.AddBezier((PF $topX $topY), (PF ($m1x + $nx*$lw) ($m1y + $ny*$lw)), (PF ($m2x + $nx*$lw*0.6) ($m2y + $ny*$lw*0.6)), (PF $tipX $tipY))
    $lp.AddBezier((PF $tipX $tipY), (PF ($m2x - $nx*$lw*0.6) ($m2y - $ny*$lw*0.6)), (PF ($m1x - $nx*$lw) ($m1y - $ny*$lw)), (PF $topX $topY))
    $g.FillPath((New-Object Drawing.SolidBrush $silh), $lp)
  }
  $g.FillEllipse((New-Object Drawing.SolidBrush $silh), $topX - $s*0.05, $topY - $s*0.02, $s*0.1, $s*0.1)
}
# 비행기 (위에서 본 모양)
function Plane($g, [double]$cx, [double]$cy, [double]$s, [double]$deg) {
  $st = $g.Save(); $g.TranslateTransform($cx, $cy); $g.RotateTransform($deg)
  $br = New-Object Drawing.SolidBrush $cream
  $g.FillEllipse($br, -$s, -$s*0.12, $s*2, $s*0.24)
  $g.FillPolygon($br, @((PF ($s*0.15) 0), (PF (-$s*0.25) (-$s*0.95)), (PF (-$s*0.45) (-$s*0.95)), (PF (-$s*0.2) 0), (PF (-$s*0.45) ($s*0.95)), (PF (-$s*0.25) ($s*0.95))))
  $g.FillPolygon($br, @((PF (-$s*0.7) 0), (PF (-$s*0.92) (-$s*0.38)), (PF (-$s*1.02) (-$s*0.38)), (PF (-$s*0.9) 0), (PF (-$s*1.02) ($s*0.38)), (PF (-$s*0.92) ($s*0.38))))
  $g.Restore($st)
}
function FlightPath($g, $p1, $c1, $c2, $p2) {
  $pn = New-Object Drawing.Pen (Alp 170 $cream), 2.2; $pn.DashStyle = 'Dash'; $pn.DashPattern = @([single]4, [single]4)
  $g.DrawBezier($pn, $p1, $c1, $c2, $p2)
}
# 지도 핀
function Pin($g, $cx, $cy, $s) {
  $pp = New-Object Drawing.Drawing2D.GraphicsPath
  $pp.AddArc($cx - $s*0.5, $cy - $s*1.3, $s, $s, 140, 260); $pp.AddLine((PF ($cx + $s*0.38) ($cy - $s*0.6)), (PF $cx $cy)); $pp.CloseFigure()
  $g.FillPath((New-Object Drawing.SolidBrush $coral), $pp); $g.DrawPath((New-Object Drawing.Pen (Alp 200 $cream), 1.5), $pp)
  $g.FillEllipse((New-Object Drawing.SolidBrush $cream), $cx - $s*0.18, $cy - $s*0.98, $s*0.36, $s*0.36)
}
function Heart($g, $cx, $cy, $s) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $p.AddBezier((PF $cx ($cy + $s*0.62)), (PF ($cx - $s*1.05) ($cy + $s*0.02)), (PF ($cx - $s*0.72) ($cy - $s*0.78)), (PF $cx ($cy - $s*0.32)))
  $p.AddBezier((PF $cx ($cy - $s*0.32)), (PF ($cx + $s*0.72) ($cy - $s*0.78)), (PF ($cx + $s*1.05) ($cy + $s*0.02)), (PF $cx ($cy + $s*0.62)))
  $p.CloseFigure()
  $halo = New-Object Drawing.Drawing2D.GraphicsPath; $halo.AddEllipse($cx - $s*1.4, $cy - $s*1.3, $s*2.8, $s*2.6)
  $gb = New-Object Drawing.Drawing2D.PathGradientBrush $halo; $gb.CenterColor = (Alp 90 $coral); $gb.SurroundColors = @($clear); $g.FillPath($gb, $halo)
  $bnd = $p.GetBounds()
  $g.FillPath((SunBrush (New-Object Drawing.RectangleF $bnd.X, ($bnd.Y - 1), $bnd.Width, ($bnd.Height + 2)) 90.0), $p)
  $g.DrawPath((New-Object Drawing.Pen (Alp 230 $gLight), 2), $p)
  $y = $cy - $s * 0.05
  $pts = @((PF ($cx - $s*0.62) $y), (PF ($cx - $s*0.22) $y), (PF ($cx - $s*0.1) ($y + $s*0.18)), (PF ($cx + $s*0.04) ($y - $s*0.36)),
    (PF ($cx + $s*0.18) ($y + $s*0.22)), (PF ($cx + $s*0.28) $y), (PF ($cx + $s*0.62) $y))
  $pn = New-Object Drawing.Pen (Col "#5A1E0C"), ($s * 0.07); $pn.LineJoin = 'Round'; $pn.StartCap = 'Round'; $pn.EndCap = 'Round'; $g.DrawLines($pn, $pts)
}
function Diamond($g, $cx, $cy, $s) {
  $pts = @((PF $cx ($cy-$s)), (PF ($cx+$s) $cy), (PF $cx ($cy+$s)), (PF ($cx-$s) $cy))
  $g.FillPolygon((SunBrush (New-Object Drawing.RectangleF ($cx-$s), ($cy-$s), ($s*2), ($s*2)) 90.0), $pts)
}
function DecoFrame($g, $x, $y, $w, $h, $gapW) {
  $pen1 = New-Object Drawing.Pen (SunBrush (New-Object Drawing.RectangleF $x, $y, $w, $h) 0.0), 2.4
  $pen2 = New-Object Drawing.Pen (Alp 140 $gMid), 1
  $cx = $x + $w / 2
  foreach ($inset in @(@(0, $pen1), @(10, $pen2))) {
    $d = $inset[0]; $pn = $inset[1]; $x1 = $x + $d; $y1 = $y + $d; $x2 = $x + $w - $d; $y2 = $y + $h - $d; $rr = 26
    $g.DrawLine($pn, ($x1 + $rr), $y1, ($cx - $gapW/2), $y1); $g.DrawLine($pn, ($cx + $gapW/2), $y1, ($x2 - $rr), $y1)
    $g.DrawArc($pn, ($x2 - $rr*2), $y1, ($rr*2), ($rr*2), 270, 90); $g.DrawLine($pn, $x2, ($y1 + $rr), $x2, ($y2 - $rr))
    $g.DrawArc($pn, ($x2 - $rr*2), ($y2 - $rr*2), ($rr*2), ($rr*2), 0, 90); $g.DrawLine($pn, ($x2 - $rr), $y2, ($x1 + $rr), $y2)
    $g.DrawArc($pn, $x1, ($y2 - $rr*2), ($rr*2), ($rr*2), 90, 90); $g.DrawLine($pn, $x1, ($y2 - $rr), $x1, ($y1 + $rr))
    $g.DrawArc($pn, $x1, $y1, ($rr*2), ($rr*2), 180, 90)
  }
  Diamond $g $cx ($y + $h) 9
}
function SunText($g, $text, $size, $rect, $fat) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $p.AddString($text, (New-Object Drawing.FontFamily $font), [int][Drawing.FontStyle]::Bold, $size, $rect, $center)
  foreach ($gw in @(34, 22, 12)) { $pn = New-Object Drawing.Pen (Alp 20 $skyGlow), $gw; $pn.LineJoin = 'Round'; $g.DrawPath($pn, $p) }
  $sh = $p.Clone(); $mx = New-Object Drawing.Drawing2D.Matrix; $mx.Translate(0, [single]($size * 0.06)); $sh.Transform($mx)
  $g.FillPath((New-Object Drawing.SolidBrush (Alp 190 (Col "#02131A"))), $sh)
  $bnd = $p.GetBounds()
  $sb = SunBrush (New-Object Drawing.RectangleF $bnd.X, ($bnd.Y - 1), $bnd.Width, ($bnd.Height + 2)) 90.0
  $edge = New-Object Drawing.Pen $gEdge, ($fat + 3); $edge.LineJoin = 'Round'; $g.DrawPath($edge, $p)
  if ($fat -gt 0) { $pn = New-Object Drawing.Pen $sb, $fat; $pn.LineJoin = 'Round'; $g.DrawPath($pn, $p) }
  $g.FillPath($sb, $p)
  $g.DrawPath((New-Object Drawing.Pen (Alp 130 ([Drawing.Color]::White)), 1), $p)
}
function SpacedWidth($g, $text, $size, $gap) {
  $f = New-Object Drawing.Font $font, $size, ([Drawing.FontStyle]::Bold)
  $ws = @($text.ToCharArray() | ForEach-Object { $g.MeasureString([string]$_, $f).Width * 0.72 })
  return ($ws | Measure-Object -Sum).Sum + $gap * ($ws.Count - 1)
}
function Spaced($g, $text, $size, $cy, $w, $col, $gap) {
  $f = New-Object Drawing.Font $font, $size, ([Drawing.FontStyle]::Bold)
  $ws = @($text.ToCharArray() | ForEach-Object { $g.MeasureString([string]$_, $f).Width * 0.72 })
  $sx = ($w - (SpacedWidth $g $text $size $gap)) / 2
  for ($i = 0; $i -lt $ws.Count; $i++) {
    $g.DrawString([string]$text[$i], $f, (New-Object Drawing.SolidBrush $col), (New-Object Drawing.RectangleF $sx, ($cy - $size), ($ws[$i] + $size), ($size * 2)), (New-Object Drawing.StringFormat))
    $sx += $ws[$i] + $gap
  }
}
function Subtitle($g, $cy, $w, $size) {
  $sf = New-Object Drawing.Font $font, $size, ([Drawing.FontStyle]::Bold)
  $parts = @(@("몸도 마음도 가볍게, ", $cream), @("건강 & 여행 정보", $gMid), @("를 한 곳에", $cream))
  $fmt = [Drawing.StringFormat]::GenericTypographic.Clone(); $fmt.FormatFlags = $fmt.FormatFlags -bor [Drawing.StringFormatFlags]::MeasureTrailingSpaces
  $tw = ($parts | ForEach-Object { $g.MeasureString($_[0], $sf, 3000, $fmt).Width } | Measure-Object -Sum).Sum
  $sx = ($w - $tw) / 2
  # 글자 뒤 살짝 어두운 띠 (노을 위에서도 잘 읽히게)
  $bgp = New-Object Drawing.Drawing2D.GraphicsPath; $bh = $size * 1.9; $bx = $sx - 30; $bw = $tw + 60; $by = $cy - $bh/2
  $bgp.AddArc($bx, $by, $bh, $bh, 90, 180); $bgp.AddArc($bx + $bw - $bh, $by, $bh, $bh, 270, 180); $bgp.CloseFigure()
  $g.FillPath((New-Object Drawing.SolidBrush (Alp 120 $band)), $bgp)
  foreach ($pt in $parts) {
    $g.DrawString($pt[0], $sf, (New-Object Drawing.SolidBrush (Alp 160 $silh)), $sx + 1.5, ($cy - $size * 0.62 + 2), $fmt)
    $g.DrawString($pt[0], $sf, (New-Object Drawing.SolidBrush $pt[1]), $sx, ($cy - $size * 0.62), $fmt); $sx += $g.MeasureString($pt[0], $sf, 3000, $fmt).Width
  }
}

# ── 1) 대문 1920 x 600 ──
$bmp, $g = Canvas 1920 600
Scene $g 1920 600 430 1560 95 7
Palm $g 150 500 330 0.35
Palm $g 300 505 230 -0.25
Palm $g 1840 500 300 -0.15
FlightPath $g (PF 360 150) (PF 380 110) (PF 420 95) (PF 462 92)
FlightPath $g (PF 1458 96) (PF 1510 92) (PF 1560 100) (PF 1608 118)
Plane $g 1625 124 24 20
Pin $g 360 170 34
Pin $g 1560 230 26
$kw = SpacedWidth $g $Kicker 15 11
DecoFrame $g 470 72 980 380 ($kw + 110)
Spaced $g $Kicker 15 82 1920 $gMid 11
Heart $g 960 40 30
SunText $g $Title 106 (New-Object Drawing.RectangleF 0, 120, 1920, 180) 4
Subtitle $g 338 1920 23
$g.FillRectangle((New-Object Drawing.SolidBrush (Alp 230 $band)), 0, 496, 1920, 104)
$g.FillRectangle((SunBrush (New-Object Drawing.RectangleF 0, 494, 1920, 3) 0.0), 0, 494, 1920, 3)
$menuList = $Menus.Split(","); $mw = @()
foreach ($mn in $menuList) { $pp = New-Object Drawing.Drawing2D.GraphicsPath; $pp.AddString($mn, (New-Object Drawing.FontFamily $font), 1, 32, (PF 0 0), [Drawing.StringFormat]::GenericTypographic); $mw += $pp.GetBounds().Width }
$gap = 150; $mx = (1920 - (($mw | Measure-Object -Sum).Sum + $gap * ($menuList.Count - 1))) / 2
for ($i = 0; $i -lt $menuList.Count; $i++) {
  $pp = New-Object Drawing.Drawing2D.GraphicsPath
  $pp.AddString($menuList[$i], (New-Object Drawing.FontFamily $font), 1, 32, (PF $mx 532), [Drawing.StringFormat]::GenericTypographic)
  $bnd = $pp.GetBounds()
  $g.DrawPath((New-Object Drawing.Pen $gEdge, 3), $pp)
  $g.FillPath((SunBrush (New-Object Drawing.RectangleF $bnd.X, ($bnd.Y - 1), $bnd.Width, ($bnd.Height + 2)) 90.0), $pp)
  if ($i -lt $menuList.Count - 1) { Diamond $g ($mx + $mw[$i] + $gap / 2) 552 7 }
  $mx += $mw[$i] + $gap
}
$bmp.Save((Join-Path $out "healthtravel_banner_1920x600.png"), [Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# ── 2) 프로필 600 x 600 ──
$bmp, $g = Canvas 600 600
$g.Clear($skyTop)
$cp = New-Object Drawing.Drawing2D.GraphicsPath; $cp.AddEllipse(40, 40, 520, 520)
$st = $g.Save(); $g.SetClip($cp)
Scene $g 600 600 330 300 70 21
Palm $g 120 420 200 0.3
Palm $g 490 425 170 -0.3
FlightPath $g (PF 90 250) (PF 160 90) (PF 380 70) (PF 470 140)
Plane $g 470 140 16 35
$g.FillRectangle((New-Object Drawing.SolidBrush (Alp 120 $band)), 40, 400, 520, 160)
$g.Restore($st)
$g.DrawEllipse((New-Object Drawing.Pen (Alp 50 $skyGlow), 18), 40, 40, 520, 520)
$g.DrawEllipse((New-Object Drawing.Pen (SunBrush (New-Object Drawing.RectangleF 40, 40, 520, 520) 45.0), 6), 40, 40, 520, 520)
$g.DrawEllipse((New-Object Drawing.Pen (Alp 160 $gMid), 1.2), 58, 58, 484, 484)
foreach ($dp in @(@(300, 40), @(560, 300), @(300, 560), @(40, 300))) { Diamond $g $dp[0] $dp[1] 10 }
Heart $g 300 190 62
SunText $g $Line1 56 (New-Object Drawing.RectangleF 0, 268, 600, 80) 3
SunText $g $Line2 66 (New-Object Drawing.RectangleF 0, 338, 600, 92) 3
$g.FillRectangle((SunBrush (New-Object Drawing.RectangleF 230, 452, 140, 2) 0.0), 230, 452, 140, 2); Diamond $g 300 453 4
Spaced $g $PKick 12 480 600 $gMid 4
$bmp.Save((Join-Path $out "healthtravel_profile_600.png"), [Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# ── 3) 모바일 커버 1080 x 1080 ──
$bmp, $g = Canvas 1080 1080
Scene $g 1080 1080 640 790 110 33
Palm $g 45 1040 380 0.12
Palm $g 1050 1050 330 -0.1
FlightPath $g (PF 140 330) (PF 240 140) (PF 760 120) (PF 900 250)
Plane $g 900 250 24 40
Pin $g 200 300 30
$g.FillRectangle((New-Object Drawing.SolidBrush (Alp 90 $band)), 110, 110, 860, 860)
$kw = SpacedWidth $g $Kicker 14 8
DecoFrame $g 110 110 860 860 ($kw + 70)
Spaced $g $Kicker 14 120 1080 $gMid 8
Heart $g 540 270 110
SunText $g $Line1 118 (New-Object Drawing.RectangleF 0, 400, 1080, 150) 4
SunText $g $Line2 118 (New-Object Drawing.RectangleF 0, 540, 1080, 150) 4
Subtitle $g 728 1080 25
$chips = @($Menus.Split(","))
for ($i = 0; $i -lt $chips.Count; $i++) {
  $colN = $i % 2; $rowN = [math]::Floor($i / 2)
  $cx = 540 + ($colN - 0.5) * 290; $cy = 790 + $rowN * 80
  $rp = New-Object Drawing.Drawing2D.GraphicsPath; $rp.AddArc(($cx - 125), $cy, 62, 62, 90, 180); $rp.AddArc(($cx + 63), $cy, 62, 62, 270, 180); $rp.CloseFigure()
  $g.FillPath((New-Object Drawing.SolidBrush (Alp 215 $band)), $rp)
  $g.DrawPath((New-Object Drawing.Pen (SunBrush (New-Object Drawing.RectangleF ($cx - 125), $cy, 250, 62) 90.0), 2), $rp)
  $g.DrawString($chips[$i], (New-Object Drawing.Font $font, 22, ([Drawing.FontStyle]::Bold)), (New-Object Drawing.SolidBrush $gLow), (New-Object Drawing.RectangleF ($cx - 125), $cy, 250, 64), $center)
}
$bmp.Save((Join-Path $out "healthtravel_mobile_1080.png"), [Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# ── 4) 메뉴 위젯 170 x 400 (버튼 4개, 한 칸 100px) ──
$bmp, $g = Canvas 170 400
$wb = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.RectangleF 0, 0, 170, 400), $skyTop, $seaDeep, 90.0
$g.FillRectangle($wb, 0, 0, 170, 400)
$icons = @("heart", "plane", "dish", "bulb")
for ($i = 0; $i -lt 4; $i++) {
  $y0 = $i * 100
  $rp = New-Object Drawing.Drawing2D.GraphicsPath; $rr = 14; $bx = 8; $by = $y0 + 8; $bw = 154; $bh = 84
  $rp.AddArc($bx, $by, $rr*2, $rr*2, 180, 90); $rp.AddArc($bx + $bw - $rr*2, $by, $rr*2, $rr*2, 270, 90)
  $rp.AddArc($bx + $bw - $rr*2, $by + $bh - $rr*2, $rr*2, $rr*2, 0, 90); $rp.AddArc($bx, $by + $bh - $rr*2, $rr*2, $rr*2, 90, 90); $rp.CloseFigure()
  $fb = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.RectangleF $bx, $by, $bw, $bh), (Col "#0D6874"), (Col "#06343F"), 90.0
  $g.FillPath($fb, $rp)
  $g.DrawPath((New-Object Drawing.Pen (SunBrush (New-Object Drawing.RectangleF $bx, $by, $bw, $bh) 90.0), 2), $rp)
  $ix = 85; $iy = $y0 + 33
  switch ($icons[$i]) {
    "heart" { Heart $g $ix ($iy + 2) 17 }
    "plane" { Plane $g $ix $iy 17 -30 }
    "dish"  { $g.FillPie((SunBrush (New-Object Drawing.RectangleF ($ix-20), ($iy-14), 40, 28) 90.0), ($ix - 20), ($iy - 14), 40, 28, 180, 180); $g.FillRectangle((New-Object Drawing.SolidBrush $gMid), $ix - 24, $iy + 1, 48, 3); $g.FillEllipse((New-Object Drawing.SolidBrush $gLight), $ix - 3, $iy - 19, 6, 6) }
    "bulb"  { $g.FillEllipse((SunBrush (New-Object Drawing.RectangleF ($ix-12), ($iy-16), 24, 24) 90.0), $ix - 12, $iy - 16, 24, 24); $g.FillRectangle((New-Object Drawing.SolidBrush $cream), $ix - 6, $iy + 7, 12, 7)
              foreach ($ra in @(-150, -90, -30)) { $rad = $ra * [math]::PI / 180; $g.DrawLine((New-Object Drawing.Pen $gMid, 2), ($ix + [math]::Cos($rad)*17), ($iy - 4 + [math]::Sin($rad)*17), ($ix + [math]::Cos($rad)*22), ($iy - 4 + [math]::Sin($rad)*22)) } }
  }
  $g.DrawString($menuList[$i], (New-Object Drawing.Font $font, 15, ([Drawing.FontStyle]::Bold)), (New-Object Drawing.SolidBrush $gLow), (New-Object Drawing.RectangleF 0, ($y0 + 52), 170, 34), $center)
}
$bmp.Save((Join-Path $out "healthtravel_menu_170x400.png"), [Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
"ok"
