param([switch]$VerifyOnly)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$reg=Import-Csv ../04_Assumptions/Phase_C_Register.csv
$hist=Import-Csv ../03_Historical_Financials/Historical_Operating_Statement_2024_2025.csv
$ref=Import-Csv Integrated_Projection_2026_2030_All_Scenarios.csv
$spec=(@{reg=$reg;hist=$hist}|ConvertTo-Json -Depth 5 -Compress | node .\Model_Layout.js)|ConvertFrom-Json
if(!$spec -or $ref.Count -ne 15){throw 'Source error'}
$names=@('Dashboard','Historical','Opening','Drivers','Downside','Base','Upside')
$dest=Join-Path $PSScriptRoot 'Naija_Harvest_Phase_D.xlsx'
function ColorCode($hex){[Convert]::ToInt32(($hex.Substring(4,2)+$hex.Substring(2,2)+$hex.Substring(0,2)),16)}
$navy=ColorCode '11304B'
$teal=ColorCode '007D77'
function AlertCells($address,$op,$value){
 $cf=$sh.Range($address).FormatConditions.Add(1,$op,$value)
 $cf.Interior.Color=ColorCode 'FFDAD6'
 $cf.Font.Color=ColorCode 'A71F27'
 $cf.Font.Bold=$true
}
function Recalc {
 $x.CalculateFullRebuild()
 if($x.CalculationState -ne 0 -or $x.Iteration){throw 'Calculation incomplete'}
}
function AssertNear($a,$b,$label,$tol=0.01){
 if($null -eq $a -or $a -is [int] -and $a -lt -2000000000 -or [math]::Abs([double]$a-[double]$b) -gt $tol){throw "$label expected $b got $a"}
}
$x=New-Object -ComObject Excel.Application
try{
 $x.Visible=$false
 $x.DisplayAlerts=$false
 $x.ScreenUpdating=$false
 $x.EnableEvents=$false
 if(!$VerifyOnly){
 $book=$x.Workbooks.Add(-4167)
 $x.Calculation=-4135
 $book.Sheets.Item(1).Name='Dashboard'
 foreach($n in $names[1..6]){$book.Worksheets.Add([Type]::Missing,$book.Sheets.Item($book.Sheets.Count)).Name=$n}
 foreach($n in $names){
  $sh=$book.Sheets.Item($n)
  $a=$spec.sheets.$n
  $count=$a.rows.Count
  $w=if($n -eq 'Drivers'){9}else{6}
  $data=New-Object 'object[,]' $count,$w
  for($i=0;$i -lt $count;$i++){
   $row=$a.rows[$i]
   for($j=0;$j -lt $row.Count;$j++){
    $v=$row[$j]
    if($v -is [long] -or $v -is [int]){$v=[double]$v}
    $data[$i,$j]=$v
   }
  }
  $range=$sh.Range('A1').Resize($count,$w)
  $range.Formula=$data
  $range.Font.Name='Calibri'
  $range.Font.Size=10
  $range.Font.Color=$navy
  $range.RowHeight=19
  $range.ColumnWidth=19
  $range.VerticalAlignment=-4108
  $range.NumberFormat='#,##0.00;[Red](#,##0.00);"-"'
  $sh.Range('A:A').ColumnWidth=33
  $sh.Activate()
  $win=$x.ActiveWindow
  $win.DisplayGridlines=$false
  $win.Zoom=85
  $win.SplitRow=4
  $win.SplitColumn=1
  $win.FreezePanes=$true
  $sh.Tab.Color=$teal
  foreach($r in @(1,2)+$a.bands){
   $bar=$range.Rows.Item($r)
   $bar.Interior.Color=if($r -eq 1){$navy}else{$teal}
   $bar.Font.Color=16777215
   $bar.Font.Bold=$true
   $bar.NumberFormat='General'
   $bar.RowHeight=23
   if($r -le 2){$bar.Merge();$bar.HorizontalAlignment=-4131}
  }
  $range.Rows.Item(1).Font.Size=16
  $range.Rows.Item(1).RowHeight=34
  foreach($r in $a.bold){
   $bar=$range.Rows.Item($r)
   $bar.Interior.Color=ColorCode 'DDF0EE'
   $bar.Font.Bold=$true
  }
  foreach($r in $a.pct){$sh.Range("B$r"+":F$r").NumberFormat='0.00%;[Red](0.00%);0.00%'}
  foreach($addr in $a.inputs){
   $q=$sh.Range($addr)
   $q.Font.Color=ColorCode '135AB8'
   $q.Interior.Color=ColorCode 'EAF3FF'
  }
  foreach($addr in $a.red){AlertCells $addr 6 '0'}
  foreach($addr in $a.gap){AlertCells $addr 5 '0'}
  if($n -eq 'Historical'){
   $sh.Range('B5:C6,B8:C9').Font.Color=ColorCode '157048'
   $sh.Range('B12:C17').Interior.Color=ColorCode 'F1F2F5'
  }elseif($n -eq 'Drivers'){
   $sh.Range('G:G').ColumnWidth=10
   $sh.Range('H:I').ColumnWidth=48
   $sh.Range('H5:I54').WrapText=$true
   $sh.Range('A5:I54').RowHeight=44
   $sh.Tab.Color=ColorCode '397BD0'
  }elseif($n -eq 'Opening'){
   foreach($r in 5..12){$sh.Range("D$r"+":F$r").Merge();$sh.Range("D$r").WrapText=$true;$range.Rows.Item($r).RowHeight=33}
   $sh.Tab.Color=ColorCode '397BD0'
  }elseif($n -eq 'Dashboard'){
   $sh.Range('B5:B7').NumberFormat='0'
   AlertCells 'F5:F7' 3 '="FAIL"'
   foreach($r in 52..57){$range.Rows.Item($r).Merge();$range.Rows.Item($r).WrapText=$true;$range.Rows.Item($r).RowHeight=29}
  }else{
   $sh.Range('B5:F7').NumberFormat='0.0000'
   AlertCells 'B65:F67' 3 '="FAIL"'
   AlertCells 'B66:F66' 3 '="AT RISK"'
   AlertCells 'B68:F68' 4 '="OK"'
  }
  Write-Output "Built $n"
 }
 $x.Iteration=$false
 $x.Calculation=-4105
 Recalc
 $sh=$book.Sheets.Item('Dashboard')
 $sh.Activate()
 $anchor=$sh.Range('A34:F49')
 $chart=$sh.ChartObjects().Add($anchor.Left,$anchor.Top,$anchor.Width,$anchor.Height).Chart
 $chart.ChartType=51
 $chart.HasTitle=$true
 $chart.ChartTitle.Text='Unfunded gap to minimum cash  |  NGN millions'
 foreach($i in 0..2){
  $line=$chart.SeriesCollection().NewSeries()
  $line.Name=$names[$i+4]
  $line.XValues=$sh.Range('B14:F14')
  $r=$i+15
  $line.Values=$sh.Range("B$r"+":F$r")
  $line.Format.Fill.ForeColor.RGB=ColorCode (@('C34D47','194D73','08A398')[$i])
 }
 $chart.HasLegend=$true
 $chart.Legend.Position=-4107
 $book.SaveAs($dest,51)
 $book.Close($false)
 }
 $book=$x.Workbooks.Open($dest,0,$true)
 $x.Iteration=$false
 Recalc
 if($book.LinkSources(1)){throw 'External link'}
 foreach($n in $names){
  $sh=$book.Sheets.Item($n)
  $sh.Activate()
  if($sh.CircularReference){throw "Circular $n"}
  $u=$sh.UsedRange.Value2
  foreach($v in $u){if($v -is [int] -and $v -lt -2000000000){throw "Excel error $n $v"}}
 }
 $drivers=$book.Sheets.Item('Drivers')
 $base=$book.Sheets.Item('Base')
 $fields=@($ref[0].PSObject.Properties.Name)[2..45]
 $results=@()
 foreach($n in $names[4..6]){
  $m=$book.Sheets.Item($n).Range('A1:F70').Value2
  foreach($col in 2..6){
   $year=2024+$col
   $t=@($ref|Where-Object {$_.Scenario -eq $n -and $_.Year -eq $year})
   if($t.Count -ne 1 -or $m[4,$col] -ne $year){throw 'Scenario key'}
   foreach($i in 0..43){
    $k=$fields[$i]
    $actual=$m[$spec.map[$i],$col]
    $expected=[double]$t[0].$k
    $tol=if($i -lt 3){1e-10}else{0.01}
    AssertNear $actual $expected "$n $year $k" $tol
    if($i -ge 38){AssertNear $actual 0 $k}
    $results+=[pscustomobject]@{Scenario=$n;Year=$year;Field=$k;Excel=$actual;Engine=$expected;AbsoluteDifference=[math]::Abs($actual-$expected);Tolerance=$tol}
   }
   if($m[65,$col] -ne 'PASS' -or $m[67,$col] -ne 'OK'){throw "Controls $n $year"}
  }
 }
 "PASS $($results.Count) comparisons including 90 checks"
 $v=$base.Range('A1:F70').Value2
 $other=$book.Sheets.Item('Downside').Range('B39').Value2
 foreach($test in 'BaseDSO','BaseFX','BaseVolume','SharedMaintenance','SharedDraw'){
  $cell=$drivers.Range('B'+$spec.keys.$test)
  $old=$cell.Value2
  $delta=switch($test){BaseDSO{10} BaseFX{0.1} BaseVolume{0.05} default{1000000}}
  $cell.Value2=[double]($old+$delta)
  Recalc
  $z=$base.Range('A1:F70').Value2
  switch($test){
   BaseDSO {AssertNear ($z[22,2]-$v[22,2]) ($v[8,2]*10/365) AR;AssertNear ($v[30,2]-$z[30,2]) ($v[8,2]*10/365) CFO}
   BaseFX {AssertNear ($z[7,2]-$v[7,2]) (0.1*0.25*0.98) FX 1e-10}
   BaseVolume {AssertNear ($z[8,2]-$v[8,2]) (110917757.01*1.10*0.05) Sales}
   SharedMaintenance {AssertNear ($v[39,2]-$z[39,2]) 1000000 CFI;AssertNear ($z[14,3]-$v[14,3]) 200000 Dep}
   SharedDraw {AssertNear $z[16,2] $v[16,2] Interest;AssertNear ($z[39,2]-$v[39,2]) 1000000 Funding;AssertNear ($z[16,3]-$v[16,3]) 220000 NextInterest}
  }
  if($test -like 'Base*'){AssertNear ($book.Sheets.Item('Downside').Range('B39').Value2) $other Leakage}
  $cell.Value2=$old
  Recalc
  AssertNear ($base.Range('B39').Value2) $v[39,2] Restore
  "PASS $test"
 }
 $results|Export-Csv .\Excel_Reconciliation.csv -NoTypeInformation -Encoding UTF8
}finally{
 if($book){$book.Close($false)}
 $x.Quit()
}
