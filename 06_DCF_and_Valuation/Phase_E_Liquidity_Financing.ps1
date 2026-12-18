$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$project = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $project '05_Three_Statement_Model\Integrated_Projection_2026_2030_All_Scenarios.csv'
$data = @(Import-Csv -LiteralPath $sourcePath)
if ($data.Count -ne 15) { throw "Expected 15 scenario-years, found $($data.Count)" }
$culture=[Globalization.CultureInfo]::InvariantCulture
function N($v) { return [decimal]::Parse([string]$v,$culture) }
function Check($label,[decimal]$delta){ if([math]::Abs([double]$delta) -gt 0.01){throw "$label difference $delta"} }
$annual=@()
$summary=@()
foreach($case in @('Downside','Base','Upside')){
 $rows=@($data | Where-Object {$_.Scenario -eq $case} | Sort-Object { [int]$_.Year })
 if($rows.Count -ne 5){throw "Missing years: $case"}
 $peakGap=0D;$peakYear=0;$stagedCumulative=0D;$prevClosingNoFinance=0D
 $firstBreach='None';$lastGap=0D;$mostNegative=0D
 foreach($r in $rows){
   $yr=[int]$r.Year
   $closing=N $r.ClosingCash_NGN
   $floor=N $r.MinimumCashFloor_NGN
   $reported=N $r.LiquidityShortfall_NGN
   $gap=[math]::Max(0D,$floor-$closing)
   Check "$case $yr existing liquidity" ($gap-$reported)
   Check "$case $yr opening cash" ((N $r.OpeningCash_NGN)-$(if($yr -eq 2026){5000000D}else{$prevClosingNoFinance}))
   $prevClosingNoFinance=$closing
   if($gap -gt 0 -and $firstBreach -eq 'None'){$firstBreach="$yr"}
   if($gap -gt $peakGap){$peakGap=$gap;$peakYear=$yr}
   if($closing -lt $mostNegative){$mostNegative=$closing}
   $stagedNew=[math]::Max(0D,$gap-$stagedCumulative)
   $stagedCumulative+=$stagedNew
   $stagedClosing=$closing+$stagedCumulative
   if($stagedClosing -lt ($floor-0.01)){throw "Staged funding insufficient: $case $yr"}
   $lastGap=$gap
   $annual += [pscustomobject][ordered]@{
     Scenario=$case;Year=$yr;Revenue_NGN=N $r.Revenue_NGN;NetIncome_NGN=N $r.NetIncome_NGN
     CFO_NGN=N $r.CFO_NGN;Capex_NGN=N $r.Capex_NGN
     UnfundedClosingCash_NGN=$closing;MinimumCashFloor_NGN=$floor
     UnfundedGap_NGN=$gap
     HypotheticalNewEquityAtYearEnd_NGN=$stagedNew
     HypotheticalCumulativeEquity_NGN=$stagedCumulative
     ProFormaClosingCashAfterEquity_NGN=$stagedClosing
     FundingTiming='Assumed exactly by year-end; intra-year cash unmet'
     EvidenceStatus='Hypothetical modelling, no capital committed'
   }
 }
 # upfront equity amount sufficient for every modeled year-end, without financing cost
 $upfront=$peakGap
 $upfrontRows=@($annual | Where-Object {$_.Scenario -eq $case})
 foreach($r in $upfrontRows){
   $noFinance=@($rows|Where-Object {$_.Year -eq "$($r.Year)"})[0]
   $post=(N $noFinance.ClosingCash_NGN)+$upfront
   if($post -lt ((N $noFinance.MinimumCashFloor_NGN)-0.01)){throw "Upfront funding insufficient: $case $($r.Year)"}
 }
 $summary += [pscustomobject][ordered]@{
   Scenario=$case;FirstYearEndBreach=$firstBreach;PeakYearEndGapYear=$peakYear
   UpfrontEquityToMeetAllYearEnds_NGN=$upfront
   TotalStagedEquityBy2030_NGN=$stagedCumulative
   AdditionalEquityNeededIn2026_NGN=(@($annual|Where-Object {$_.Scenario -eq $case -and $_.Year -eq 2026})[0]).HypotheticalNewEquityAtYearEnd_NGN
   MostNegativeUnfundedCash_NGN=$mostNegative
   UnfundedClosingCash2030_NGN=(N $rows[4].ClosingCash_NGN)
   ViableWithoutFinancing='No'
   MajorCaveat='No intra-year testing, funding costs, covenants, taxes on financing, or investor returns'
 }
}
$out=Join-Path $PSScriptRoot 'Phase_E_Annual_Funding_Profile.csv'
$sum=Join-Path $PSScriptRoot 'Phase_E_Equity_Structures_Comparison.csv'
$annual|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8
$summary|Export-Csv -LiteralPath $sum -NoTypeInformation -Encoding UTF8
foreach($s in $summary){$m=[math]::Round([double]($s.UpfrontEquityToMeetAllYearEnds_NGN/1000000),2);$n=[math]::Round([double]($s.AdditionalEquityNeededIn2026_NGN/1000000),2);Write-Output "PASS $($s.Scenario): first year-end gap $($s.FirstYearEndBreach), 2026 incremental $n million NGN, maximum year-end equity buffer $m million NGN"}
Write-Output 'PASS source rows, annual identities, 15 funded year-end floor checks, 15 upfront year-end floor checks'
Write-Output "SAVED $out"
Write-Output "SAVED $sum"
