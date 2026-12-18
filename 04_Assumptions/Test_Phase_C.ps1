param([switch]$Build)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$paths='../03_Historical_Financials/Historical_Operating_Statement_2024_2025.csv','../03_Historical_Financials/Monthly_Operating_Reconstruction_2024_2025.csv','Assumption_Register_Template.csv'
$hashes='89210FDF31049B949EC8A1794574E664BEC9F35BF24F0D86575CE35CC9F78ABB','5C8456161591D4EAA3B34960CACA1A39827698FF2D31F676292916C1F5144803','F7C8A021BBA77EF444C99F8A2A5019268646EAD72698A8F84D6C1BD1D0F9755B'
foreach($i in 0..2){if((Get-FileHash $paths[$i]).Hash -ne $hashes[$i]){throw $paths[$i]}}
$annual=Import-Csv $paths[0]
$m=Import-Csv $paths[1]
foreach($h in $annual){
 $months=@($m|Where-Object Month -like "$($h.Year)-*")
 if($months.Count -ne 12){throw 'coverage'}
 foreach($k in $m[0].PSObject.Properties.Name | Select-Object -Skip 1){
  $sum=0D
  foreach($t in $months){$sum+=[decimal]$t.$k}
  if($sum -ne [decimal]$h.$k){throw $k}
 }
}
'PASS 3 hashes and 14 annual totals'
$r=Import-Csv Phase_C_Register.csv
$o=@{}
if($r.Count -ne 58){throw 'register size'}
foreach($t in $r){
 foreach($k in 'Input','Unit','Source','Rationale','Effect','Confidence','Owner','Review','Scenario'){if(!$t.$k){throw $k}}
 if($t.Status -ne 'Hypothetical' -or $t.Review -ne 'Draft'){throw 'status'}
 if($t.Period -eq 'Opening 2026'){
  if($t.Value -notmatch '^\d+$' -or $t.Scenario -ne 'Shared'){throw 'opening'}
  $o.Add($t.Input,[decimal]$t.Value)
 }
}
if($o.Count -ne 8){throw 'opening count'}
if($o.OtherOpening -ne 0 -or $o.RemainingLife -le 0){throw 'review opening scope'}
foreach($case in 'Downside','Base','Upside'){
 $d=@{}
 foreach($t in $r){
  if($t.Scenario -in 'Shared',$case -and $t.Period -eq '2026-2030'){$d.Add($t.Input,$t)}
 }
 if($d.Count -ne 26){throw 'coverage'}
 $debt=$o.Debt
 foreach($y in 2026..2030){
  foreach($t in $d.Values){
   $v=$t."$y"
   if($v -notmatch '^-?\d+(\.\d+)?$' -or ([decimal]$v -lt 0 -and $t.Input -notin 'Volume','FixedGrowth')){throw $t.Input}
   if(($t.Unit -eq '%' -and [math]::Abs([decimal]$v) -ge 100) -or ($t.Unit -eq 'days' -and [decimal]$v -gt 365)){throw 'range'}
  }
  foreach($key in 'OtherFlows','LossRelief','USDInflation','ResidualValue','Expansion','Draw','Injection','Distribution'){
   if($d[$key]."$y" -ne '0'){throw "Review excluded item $key"}
  }
  if([decimal]$d.Life."$y" -le 0){throw 'asset life'}
  if([decimal]$d.Principal."$y" -gt $debt){throw 'overpayment'}
  $debt+=[decimal]$d.Draw."$y" - [decimal]$d.Principal."$y"
 }
 if($debt -ne 0){throw 'maturity'}
 "PASS $case 26 drivers x 5 years and debt retirement"
}
$h=$annual[1]
$ar=[math]::Round([decimal]$h.NetRevenue_NGN*$o.AR0/365,2)
$stock=[math]::Round([decimal]$h.EstimatedCOGS_NGN*$o.Stock0/365,2)
$ap=[math]::Round([decimal]$h.EstimatedCOGS_NGN*$o.AP0/365,2)
$assets=$o.Cash+$ar+$stock+$o.PPE
$liab=$ap+$o.Debt
$eq=$assets-$liab
$current=[decimal]$d.Principal.'2026'
$long=$o.Debt-$current
$diff=$assets-($ap+$current+$long+$eq)
if($diff -ne 0 -or $long -lt 0 -or $o.Cash -lt [decimal]$d.Floor.'2026'){throw 'opening'}
function New-Line($label,$amount,$basis){
 [pscustomobject]@{Opening_2026_Hypothetical=$label;NGN=$amount;Basis=$basis}
}
$rows=@(
 New-Line Cash $o.Cash Cash
 New-Line Receivables $ar '2025 revenue x AR0 / 365'
 New-Line Inventory $stock '2025 estimated COGS x Stock0 / 365'
 New-Line 'Net PPE' $o.PPE PPE
 New-Line 'Total assets' $assets 'Sum of assets'
 New-Line Payables $ap '2025 estimated COGS x AP0 / 365'
 New-Line 'Current debt' $current '2026 principal'
 New-Line 'Noncurrent debt' $long 'Debt less current'
 New-Line 'Total liabilities' $liab 'Payables plus Debt'
 New-Line 'Implied book equity' $eq 'Opening residual only'
 New-Line 'Liabilities plus equity' ($liab+$eq) 'Independent classification total'
 New-Line 'Balance difference' $diff 'Assets less liabilities and equity'
 New-Line 'Memo operating NWC' ($ar+$stock-$ap) 'AR plus stock less AP'
)
$file='Opening_2026_Hypothetical.csv'
if($Build){$rows|Export-Csv $file -NoTypeInformation -Encoding UTF8}
if((Get-Content $file -Raw).Trim() -ne (($rows|ConvertTo-Csv -NoTypeInformation) -join [Environment]::NewLine)){throw 'opening output mismatch'}
"PASS opening assets $assets liabilities $liab implied equity $eq difference $diff"
