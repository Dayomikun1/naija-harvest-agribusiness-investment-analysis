$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$root=Split-Path -Parent $PSScriptRoot
$phaseF=Join-Path $root '06_DCF_and_Valuation\Phase_F'
$funding=@(Import-Csv (Join-Path $phaseF 'Funding.csv'))
$service=@(Import-Csv (Join-Path $phaseF 'Debt_Service.csv'))
$annual=@(Import-Csv (Join-Path $root '05_Three_Statement_Model\Integrated_Projection_2026_2030_All_Scenarios.csv'))
if($funding.Count -ne 48 -or $service.Count -ne 240 -or $annual.Count -ne 15){throw "Unexpected input counts $($funding.Count),$($service.Count),$($annual.Count)"}
$cases=@('Downside','Base','Upside')
$tests=@('Unfunded','E upfront','E staged Jan','E staged Dec','Equity 40','Half equity','Late equity','Slow receipts','Fixed relief','Margin lift','Combined','Debt 40','Debt delayed','Improved only','Equity 50','Debt 50')
$summary=@();$deltas=@();$gates=@()
foreach($case in $cases){
 $c=@($funding|Where-Object Case -eq $case)
 $s=@($service|Where-Object Case -eq $case)
 if($c.Count -ne 16 -or $s.Count -ne 80){throw "Missing $case coverage"}
 foreach($test in $tests) {
   $r=@($c|Where-Object Test -eq $test)
   $sr=@($s|Where-Object Test -eq $test)
   if($r.Count -ne 1 -or $sr.Count -ne 5){throw "Missing/duplicate $case $test"}
   $r=$r[0]
   $peak=[decimal]$r.PeakGap
   $equity=[decimal]$r.Equity
   $draw=[decimal]$r.Draw
   $newInterest=[decimal]$r.NewInterest
   $fee=[decimal]$r.Fee
   $minDSCR=[decimal]$r.MinDSCR
   $worstDSCR=($sr|Measure-Object -Property DSCR -Minimum).Minimum
   if([math]::Abs([double]($minDSCR-[decimal]$worstDSCR)) -gt 0.0001){throw "DSCR mismatch $case $test"}
   if($r.CashGate -notin @('PASS','FAIL') -or $r.CreditGate -notin @('PASS','FAIL')){throw "Invalid gate"}
   if($peak -gt 0.01 -and $r.CashGate -eq 'PASS'){throw "Invalid cash PASS $case $test"}
   if($minDSCR -lt 1.25 -and $r.CreditGate -eq 'PASS'){throw "Invalid credit PASS $case $test"}
   $summary += [pscustomobject][ordered]@{
     Case=$case;Test=$test;FirstCashFloorBreach=$r.FirstGap;FirstUnpaid=$r.FirstUnpaid
     PeakResidualGap_NGN=$peak;NewEquity_NGN=$equity;NewBorrowing_NGN=$draw
     NewInterest_NGN=$newInterest;FinancingFee_NGN=$fee
     MinimumAnnualDSCR=$minDSCR;CashFloorGate=$r.CashGate;CoverageGate=$r.CreditGate
     ScreenResult=$(if($r.CashGate -eq 'PASS' -and $r.CreditGate -eq 'PASS'){'Pass both gates'}elseif($r.CashGate -eq 'PASS'){'Cash only - credit fails'}else{'Funding or timing infeasible'})
     Assumptions='Synthetic; financing availability unverified; monthly resolution only'
   }
 }
 $byName=@{};foreach($r in $c){$byName[$r.Test]=$r}
 $baseline=[decimal]$byName['Equity 40'].PeakGap
 foreach($test in @('Slow receipts','Fixed relief','Margin lift','Combined','Equity 50','Half equity','Late equity','Debt 40','Debt delayed','Debt 50')){
  $comparison=[decimal]$byName[$test].PeakGap
  $deltas += [pscustomobject][ordered]@{
    Case=$case;Reference='Equity 40';Alternative=$test
    ReferencePeakGap_NGN=$baseline;AlternativePeakGap_NGN=$comparison
    GapChange_NGN=($comparison-$baseline)
    ReferenceFirstBreach=$byName['Equity 40'].FirstGap
    AlternativeFirstBreach=$byName[$test].FirstGap
    AlternativeCashGate=$byName[$test].CashGate
    AlternativeCreditGate=$byName[$test].CreditGate
   }
 }
 $cashPass=@($c|Where-Object CashGate -eq 'PASS').Count
 $creditPass=@($c|Where-Object CreditGate -eq 'PASS').Count
 $gates += [pscustomobject][ordered]@{Case=$case;Paths=16;CashPass=$cashPass;CashFail=16-$cashPass;CreditPass=$creditPass;CreditFail=16-$creditPass;Decision='No unconditional expansion; require evidence and investable plan'}
}
if(@($summary|Where-Object CashFloorGate -eq 'PASS').Count -ne 11){throw 'Unexpected cash-pass count'}
if(@($summary|Where-Object CoverageGate -eq 'PASS').Count -ne 0){throw 'Unexpected credit pass'}
if(@($summary|Where-Object ScreenResult -eq 'Pass both gates').Count -ne 0){throw 'Unexpected investable'}
$out=Join-Path $PSScriptRoot 'Phase_G_Screening_48_Paths.csv'
$shock=Join-Path $PSScriptRoot 'Phase_G_Sensitivity_vs_40m_Equity.csv'
$gate=Join-Path $PSScriptRoot 'Phase_G_Gates_By_Scenario.csv'
$summary|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8
$deltas|Export-Csv -LiteralPath $shock -NoTypeInformation -Encoding UTF8
$gates|Export-Csv -LiteralPath $gate -NoTypeInformation -Encoding UTF8
$gates | Format-Table -AutoSize | Out-String -Width 220 | Write-Output
Write-Output "PASS 48 scenarios, 240 debt-service observations, 30 sensitivities; 11 cash passes; zero credit passes"
Write-Output "SAVED $out"
Write-Output "SAVED $shock"
Write-Output "SAVED $gate"
