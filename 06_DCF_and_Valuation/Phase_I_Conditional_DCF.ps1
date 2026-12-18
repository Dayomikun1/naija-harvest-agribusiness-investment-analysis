$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$root=Split-Path -Parent $PSScriptRoot
$annual=@(Import-Csv (Join-Path $root '05_Three_Statement_Model\Integrated_Projection_2026_2030_All_Scenarios.csv'))
$screen=@(Import-Csv (Join-Path $root '07_Sensitivity_Analysis\Phase_G_Screening_48_Paths.csv'))
if($annual.Count -ne 15 -or $screen.Count -ne 48){throw 'Input size mismatch'}
function N($v){return [decimal]::Parse([string]$v,[Globalization.CultureInfo]::InvariantCulture)}
$taxRate=0.25D
$flows=@();$grid=@()
foreach($case in @('Downside','Base','Upside')){
 $rows=@($annual|Where-Object Scenario -eq $case|Sort-Object {[int]$_.Year})
 if($rows.Count -ne 5){throw "Missing forecast rows $case"}
 $pv=@{}
 foreach($w in @(0.25D,0.30D,0.35D)){$pv[[string]$w]=0D}
 foreach($r in $rows){
  $yr=[int]$r.Year;$period=$yr-2025
  $ebit=N $r.IllustrativeEBIT_NGN
  $dep=N $r.Depreciation_NGN
  $capex=N $r.Capex_NGN
  $delta=N $r.ChangeNWC_NGN
  $unleveredTax=if($ebit -gt 0){$ebit*$taxRate}else{0D}
  $nopat=$ebit-$unleveredTax
  $fcff=$nopat+$dep-$capex-$delta
  $flows += [pscustomobject][ordered]@{
   Scenario=$case;Year=$yr;Period=$period;EBIT_NGN=$ebit
   IllustrativeUnleveredTax_NGN=$unleveredTax;NOPAT_NGN=$nopat;Depreciation_NGN=$dep
   MaintenanceAndExpansionCapex_NGN=$capex;ChangeOperatingNWC_NGN=$delta
   UnleveredFCFF_NGN=$fcff;PositiveFCFF=($fcff -gt 0)
   Source='Phase D synthetic hypothetical annual projections'
  }
  foreach($w in @(0.25D,0.30D,0.35D)){$pv[[string]$w]+=$fcff/[decimal][math]::Pow(1+[double]$w,$period)}
 }
 $final=$rows[4];$last=@($flows|Where-Object {$_.Scenario -eq $case -and $_.Year -eq 2030})[0]
 $endEBIT=N $final.IllustrativeEBIT_NGN;$endFCFF=[decimal]$last.UnleveredFCFF_NGN
 $endDep=N $final.Depreciation_NGN;$endCapex=N $final.Capex_NGN;$endNWC=N $final.OperatingNWC_NGN
 $caseScreens=@($screen|Where-Object Case -eq $case)
 $cashPass=@($caseScreens|Where-Object CashFloorGate -eq 'PASS').Count
 $creditPass=@($caseScreens|Where-Object CoverageGate -eq 'PASS').Count
 foreach($w in @(0.25D,0.30D,0.35D)){
  foreach($g in @(0.02D,0.04D,0.06D)){
   if($w -le $g){throw 'Invalid WACC/g'}
   # Terminal-year normalization: capex at least depreciation, with incremental NWC for nominal growth.
   $normalizedCapex=[math]::Max([double]$endCapex,[double]$endDep)
   $terminalEBIT=$endEBIT*(1+$g)
   $terminalTax=if($terminalEBIT -gt 0){$terminalEBIT*$taxRate}else{0D}
   $terminalNOPAT=$terminalEBIT-$terminalTax
   $terminalDep=$endDep*(1+$g)
   $terminalReinvestment=[decimal]$normalizedCapex*(1+$g)
   $terminalNWC=[math]::Max(0D,$endNWC*$g)
   $terminalFCFF=$terminalNOPAT+$terminalDep-$terminalReinvestment-$terminalNWC
   $economicsEligible=($endEBIT -gt 0 -and $endFCFF -gt 0 -and $terminalFCFF -gt 0)
   # Do not grant terminal value to persistent losses or nonpositive cash flow.
   $terminalValue=if($economicsEligible){$terminalFCFF/($w-$g)}else{$null}
   $pvTerminal=if($economicsEligible){$terminalValue/[decimal][math]::Pow(1+[double]$w,5)}else{$null}
   $totalEV=if($economicsEligible){$pv[[string]$w]+$pvTerminal}else{$null}
   $grid += [pscustomobject][ordered]@{
    Scenario=$case;WACC=[double]$w;TerminalGrowth=[double]$g
    PVExplicitFiveYearFCFF_NGN=$pv[[string]$w]
    EBIT2030_NGN=$endEBIT;FCFF2030_NGN=$endFCFF
    TerminalYearNormalizedCapex_NGN=[decimal]$terminalReinvestment
    TerminalYearIncrementalNWC_NGN=[decimal]$terminalNWC
    TerminalYearFCFF_NGN=$terminalFCFF
    TerminalEconomicsPass=$economicsEligible
    IllustrativeTerminalValue2030_NGN=$terminalValue
    PVTerminal_NGN=$pvTerminal
    ConditionalEnterpriseValue_NGN=$totalEV
    CasesPassingMonthlyCashFloor=$cashPass
    CasesPassingAllYearsDebtService=$creditPass
    Investable=$false
    Status=$(if(!$economicsEligible){'No terminal value: loss-making/nonpositive FCFF economics'}else{'Illustrative going-concern DCF only; funding and debt-service gates unresolved'})
    Currency='Nominal NGN; synthetic, discount rates not market-calibrated'
   }
  }
 }
}
if($flows.Count -ne 15 -or $grid.Count -ne 27){throw 'Output size mismatch'}
$up=@($grid|Where-Object Scenario -eq 'Upside')
if(@($up|Where-Object TerminalEconomicsPass -eq $true).Count -ne 9){throw 'Upside terminal gate unexpectedly not passed'}
if(@($grid|Where-Object {($_.Scenario -ne 'Upside') -and $null -ne $_.ConditionalEnterpriseValue_NGN}).Count -ne 0){throw 'Terminal value erroneously granted'}
if(@($grid|Where-Object Investable -eq $true).Count -ne 0){throw 'Investability incorrectly granted'}
$fcffPath=Join-Path $PSScriptRoot 'Phase_I_FCFF_Bridge_2026_2030.csv'
$gridPath=Join-Path $PSScriptRoot 'Phase_I_Conditional_DCF_Grid.csv'
$flows|Export-Csv -LiteralPath $fcffPath -NoTypeInformation -Encoding UTF8
$grid|Export-Csv -LiteralPath $gridPath -NoTypeInformation -Encoding UTF8
$pick=@($grid|Where-Object {$_.Scenario -eq 'Upside' -and $_.WACC -eq 0.3 -and $_.TerminalGrowth -eq 0.04})[0]
Write-Output 'PASS 15 FCFF bridges; 27 valuation sensitivities; eligibility gates; no investable cases'
Write-Output "Upside illustrative 30% discount / 4% terminal: PV five years NGN $([math]::Round([double]$pick.PVExplicitFiveYearFCFF_NGN,2)); terminal-year FCFF NGN $([math]::Round([double]$pick.TerminalYearFCFF_NGN,2)); DCF enterprise value NGN $([math]::Round([double]$pick.ConditionalEnterpriseValue_NGN,2))"
Write-Output "SAVED $fcffPath"
Write-Output "SAVED $gridPath"
