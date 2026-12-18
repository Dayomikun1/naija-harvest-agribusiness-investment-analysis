param([switch]$VerifyOnly)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$spec=(node .\Monthly.js --excel)|ConvertFrom-Json
if($LASTEXITCODE -ne 0 -or !$spec.Decision){throw 'Calculation failed'}
$names='Decision','Terms','Annual','Timing','Service','Downside','Base','Upside'
$file=Join-Path $PSScriptRoot 'Phase_F_Monthly.xlsx'
function Highlight($address,$op,$criterion){
 $cf=$sheet.Range($address).FormatConditions.Add(1,$op,$criterion)
 $cf.Font.Color=1572992
 $cf.Interior.Color=14277887
 $cf.Font.Bold=$true
}
function InputCells($addr){
 $zone=$sheet.Range($addr)
 $zone.Interior.Color=16773865
 $zone.Font.Color=11819538
}
function Check($a,$b,$key){
 if($null -eq $a -or $a -is [int] -and $a -lt -2000000000){throw "Bad Excel value $key"}
 $num=0.0
 if([double]::TryParse([string]$b,[ref]$num)){
  if([math]::Abs([double]$a-$num) -gt 0.01){throw "$key got $a expected $b"}
 }elseif([string]$a -ne [string]$b){throw "$key got $a expected $b"}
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
 $book.Sheets.Item(1).Name='Decision'
 foreach($n in $names[1..7]){$book.Worksheets.Add([Type]::Missing,$book.Sheets.Item($book.Sheets.Count)).Name=$n}
 foreach($n in $names){
  $sheet=$book.Sheets.Item($n)
  $rows=$spec.$n
  $h=$rows.Count
  $w=$rows[2].Count
  $data=New-Object 'object[,]' $h,$w
  for($i=0;$i -lt $h;$i++){
   $line=$rows[$i]
   for($j=0;$j -lt $line.Count;$j++){
    $v=$line[$j]
    if($v -is [int] -or $v -is [long]){$v=[double]$v}
    $data[$i,$j]=$v
   }
  }
  $sheet.Activate()
  $win=$x.ActiveWindow
  $win.DisplayGridlines=$false
  $win.Zoom=80
  $win.SplitRow=3
  $win.SplitColumn=2
  $win.FreezePanes=$true
  $range=$sheet.Range('A1').Resize($h,$w)
  $range.Font.Name='Calibri'
  $range.Font.Size=10
  $range.Font.Color=4731921
  $range.ColumnWidth=17
  $range.RowHeight=19
  $range.NumberFormat='#,##0.00;[Red](#,##0.00);"-"'
  $sheet.Range('A:B').ColumnWidth=19
  if($w -eq 39){$sheet.Range("B4:B$h").NumberFormat='@'}
  $range.Formula=$data
  $sheet.Tab.Color=7830784
  foreach($r in 1..3){
   $bar=$range.Rows.Item($r)
   $bar.Interior.Color=if($r -eq 3){7830784}else{4731921}
   $bar.Font.Color=16777215
   $bar.Font.Bold=$true
   $bar.RowHeight=25
   if($r -le 2){$sheet.Range("A$r"+":H$r").Merge()}
  }
  $range.Rows.Item(1).Font.Size=16
  $range.Rows.Item(1).RowHeight=32
  if($n -ne 'Timing'){$null=$sheet.Range('A3').Resize(($h-2),$w).AutoFilter()}
  switch($n){
   Decision {
    $sheet.Range('C:N').ColumnWidth=13
    $sheet.Range('I4:J51').NumberFormat='0.00"x";[Red](0.00"x");"-"'
    Highlight 'K4:L51' 3 '="FAIL"'
    Highlight 'E4:E51' 5 '0.000000005'
    foreach($r in 4,20,36){$range.Rows.Item($r).Font.Bold=$true;$range.Rows.Item($r).Interior.Color=15659229}
   }
   Terms {
    InputCells 'B8:G19,H15:L16,H19:L19'
    $sheet.Range('F4:I19').NumberFormat='0.00%'
    $sheet.Range('B4:B19,E4:E19,J4:K19').NumberFormat='0'
   }
   Annual {
    $sheet.Range('B4:B18').NumberFormat='0'
    $sheet.Range('P4:P18').NumberFormat='0%'
   }
   Timing {
    InputCells 'E9:E13'
    $sheet.Range('D:D').ColumnWidth=23
    $sheet.Range('C4:C15').NumberFormat='0.00%'
    $sheet.Range('A4:A15,E9:E13').NumberFormat='0'
   }
   Service {
    $sheet.Range('C4:C243').NumberFormat='0'
    Highlight 'J4:J243' 3 '="FAIL"'
   }
   default {
    Highlight "AJ4:AJ$h" 3 '="FAIL"'
    Highlight "AG4:AG$h" 5 '0.005'
    Highlight "AE4:AE$h" 5 '0.005'
    $sheet.Range("AD4:AD$h").Interior.Color=15659229
    $sheet.Range("O4:O$h").Font.Bold=$true
   }
  }
  "Built $n"
 }
 $x.Iteration=$false
 $x.Calculation=-4105
 $x.CalculateFullRebuild()
 $sheet=$book.Sheets.Item('Decision')
 $sheet.Activate()
 $anchor=$sheet.Range('A54:J70')
 $chart=$sheet.ChartObjects().Add($anchor.Left,$anchor.Top,$anchor.Width,$anchor.Height).Chart
 $chart.ChartType=51
 $chart.HasTitle=$true
 $chart.ChartTitle.Text='Peak remaining gap by funding plan   /   NGN millions'
 foreach($i in 0..2){
  $series=$chart.SeriesCollection().NewSeries()
  $series.Name=$names[$i+5]
  $series.XValues=$sheet.Range('B4:B19')
  $start=4+$i*16
  $series.Values=$sheet.Range("E$start").Resize(16,1)
  $series.Format.Fill.ForeColor.RGB=@(4672963,7556377,7830784)[$i]
 }
 $chart.HasLegend=$true
 $book.SaveAs($file,51)
 $book.Close($false)
 }
 $book=$x.Workbooks.Open($file,0,$true)
 $x.Iteration=$false
 $x.CalculateFullRebuild()
 if($x.CalculationState -ne 0 -or $book.LinkSources(1)){throw 'Calculation or links'}
 foreach($n in $names){
  $sheet=$book.Sheets.Item($n)
  $sheet.Activate()
  if($sheet.CircularReference){throw "Circular $n"}
  $u=$sheet.UsedRange.Value2
  foreach($v in $u){if($v -is [int] -and $v -lt -2000000000){throw "Excel error $n $v"}}
 }
 foreach($pair in 'Decision,Funding','Service,Debt_Service','Monthly,Monthly'){
  $n,$src=$pair.Split(',')
  $lines=Import-Csv "$src.csv"
  $fields=$lines[0].PSObject.Properties.Name
  $last=''
  $count=0
  foreach($line in $lines){
   $tab=if($n -eq 'Monthly'){$line.Case}else{$n}
   if($tab -ne $last){$u=$book.Sheets.Item($tab).UsedRange.Value2;$last=$tab;$r=3}
   $r++
   $skip=if($n -eq 'Monthly'){1}else{0}
   $width=if($n -eq 'Decision'){14}else{$fields.Count-$skip}
   for($j=1;$j -le $width;$j++){
    $k=$fields[$j-1+$skip]
    $a=$u[$r,$j]
    if($n -eq 'Decision' -and $j -in 5,7,8,13,14){$a=[double]$a*1e6}
    Check $a $line.$k "$tab $r $k"
    $count++
   }
   if($n -eq 'Service' -and $line.Test -eq 'Unfunded'){foreach($z in 12..14){Check $u[$r,$z] 0 "Bridge $r $z"}}
  }
  "PASS $n $count cells"
 }
}finally{
 if($book){$book.Close($false)}
 $x.Quit()
}
