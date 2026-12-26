param([string]$Prefixe,[string]$Sortie,[int]$Cols=3,[int]$L=800)
Add-Type -AssemblyName System.Drawing
$f=@(Get-ChildItem "D:\planetatium\captures\$Prefixe*.png" | Sort-Object Name); $H=[int]($L*9/16); $r=[math]::Ceiling($f.Count/$Cols)
$b=New-Object System.Drawing.Bitmap ($L*$Cols),($H*$r); $g=[System.Drawing.Graphics]::FromImage($b); $g.InterpolationMode='HighQualityBicubic'; $p=New-Object System.Drawing.Font 'Arial',14
for($i=0;$i -lt $f.Count;$i++){ $m=[System.Drawing.Image]::FromFile($f[$i].FullName); $x=($i%$Cols)*$L; $y=[math]::Floor($i/$Cols)*$H; $g.DrawImage($m,$x,$y,$L,$H); $g.DrawString($f[$i].BaseName,$p,[System.Drawing.Brushes]::Lime,$x+5,$y+$H-24); $m.Dispose() }
$b.Save($Sortie); $g.Dispose(); $b.Dispose()
