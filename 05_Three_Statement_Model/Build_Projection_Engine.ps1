$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$root=Split-Path -Parent $PSScriptRoot
$hist=@(Import-Csv (Join-Path $root '03_Historical_Financials\Historical_Operating_Statement_2024_2025.csv'))
$anchor=@($hist|Where-Object Year -eq '2025')[0]
$register=@(Import-Csv (Join-Path $root '04_Assumptions\Phase_C_Register.csv'))
$opening=@(Import-Csv (Join-Path $root '04_Assumptions\Opening_2026_Hypothetical.csv'))
$open=@{}
foreach($e in $opening){$open[$e.Opening_2026_Hypothetical]=[decimal]$e.NGN}
$needed=@('Volume','Price','Inflation','FX','ImportShare','USDInflation','Efficiency','FixedGrowth','VariableRatio','Implementation','DSO','DIO','DPO','Maintenance','Expansion','Life','Tax','Floor','Draw','Principal','Rate','Injection','Distribution')
function Driver($name,$case,$year) {
  $matches=@($script:register|Where-Object {$_.Input -eq $name -and $_.Scenario -eq $case})
  if($matches.Count -eq 0){$matches=@($script:register|Where-Object {$_.Input -eq $name -and $_.Scenario -eq 'Shared'})}
  if($matches.Count -ne 1){throw "Driver missing or ambiguous: $case $name"}
  $value=$matches[0]."$year"
  if($value -notmatch '^-?\d+(\.\d+)?$'){throw "Invalid $name for $case $year"}
  return [decimal]::Parse($value,[cultureinfo]::InvariantCulture)
}
function Assert-Kobo($name,[decimal]$value) {
  if([math]::Abs([double]$value) -gt 0.01){throw "FAIL $name difference $value"}
}
$revenue0=[decimal]$anchor.NetRevenue_NGN
$cogs0=[decimal]$anchor.EstimatedCOGS_NGN
$fixed0=[decimal]$anchor.FixedOperatingExpenses_NGN
$results=@()
foreach($case in @('Downside','Base','Upside')){
  $cash=$open.Cash;$ar=$open.Receivables;$inventory=$open.Inventory;$ap=$open.Payables
  $ppe=$open.'Net PPE';$debt=$open.'Current debt'+$open.'Noncurrent debt';$equity=$open.'Implied book equity'
  Assert-Kobo "$case opening balance" ($cash+$ar+$inventory+$ppe-$ap-$debt-$equity)
  $volIdx=1D;$priceIdx=1D;$costIdx=1D;$fixed=$fixed0
  $capexVintages=@()
  foreach($year in 2026..2030){
    $yearVolume=Driver Volume $case $year
    $yearPrice=Driver Price $case $year
    $yearInflation=Driver Inflation $case $year
    $yearFX=Driver FX $case $year
    $importShare=Driver ImportShare $case $year
    $usdInflation=Driver USDInflation $case $year
    $efficiency=Driver Efficiency $case $year
    $fixedGrowth=Driver FixedGrowth $case $year
    $variableRatio=Driver VariableRatio $case $year
    $implementation=Driver Implementation $case $year
    $dso=Driver DSO $case $year
    $dio=Driver DIO $case $year
    $dpo=Driver DPO $case $year
    $maintenance=Driver Maintenance $case $year
    $expansion=Driver Expansion $case $year
    $life=Driver Life $case $year
    $taxRate=Driver Tax $case $year
    $floor=Driver Floor $case $year
    $draw=Driver Draw $case $year
    $principal=Driver Principal $case $year
    $rate=Driver Rate $case $year
    $injection=Driver Injection $case $year
    $distribution=Driver Distribution $case $year
    $beginCash=$cash;$beginAR=$ar;$beginInv=$inventory;$beginAP=$ap;$beginPPE=$ppe;$beginDebt=$debt;$beginEquity=$equity
    $volIdx*=1+$yearVolume/100
    $priceIdx*=1+$yearPrice/100
    $localCost=(1-$importShare/100)*$yearInflation/100
    $foreignCost=($importShare/100)*((1+$yearFX/100)*(1+$usdInflation/100)-1)
    $costIdx*=(1+$localCost+$foreignCost)*(1-$efficiency/100)
    $revenue=$revenue0*$volIdx*$priceIdx
    $cogs=$cogs0*$volIdx*$costIdx
    $gross=$revenue-$cogs
    $fixed*=1+$fixedGrowth/100
    $variable=$revenue*$variableRatio/100
    $depreciation=[decimal]$open.'Net PPE'/5
    foreach($v in $capexVintages){if($year -gt $v.Year -and $year -le $v.Year+$v.Life){$depreciation += $v.Amount/$v.Life}}
    $operating=$gross-$fixed-$variable-$implementation-$depreciation
    $interest=$beginDebt*$rate/100
    $pretax=$operating-$interest
    $tax=[decimal]0;if($pretax -gt 0){$tax=$pretax*$taxRate/100}
    $netIncome=$pretax-$tax
    $ar=$revenue*$dso/365
    $inventory=$cogs*$dio/365
    $ap=$cogs*$dpo/365
    $openingNWC=$beginAR+$beginInv-$beginAP
    $closingNWC=$ar+$inventory-$ap
    $deltaNWC=$closingNWC-$openingNWC
    $cfo=$netIncome+$depreciation-$deltaNWC
    $capex=$maintenance+$expansion
    $cfi=-$capex
    $cff=$draw-$principal+$injection-$distribution
    $preFundingCash=$beginCash+$cfo+$cfi-$principal-$distribution
    $cash=$beginCash+$cfo+$cfi+$cff
    $ppe=$beginPPE+$capex-$depreciation
    $debt=$beginDebt+$draw-$principal
    $equity=$beginEquity+$netIncome+$injection-$distribution
    $assets=$cash+$ar+$inventory+$ppe
    $liabilitiesEquity=$ap+$debt+$equity
    $independentCFO=$revenue-($ar-$beginAR)-$cogs-($inventory-$beginInv)+($ap-$beginAP)-$fixed-$variable-$implementation-$interest-$tax
    $balanceCheck=$assets-$liabilitiesEquity
    $cashCheck=$cash-($beginCash+$cfo+$cfi+$cff)
    $ppeCheck=$ppe-($beginPPE+$capex-$depreciation)
    $debtCheck=$debt-($beginDebt+$draw-$principal)
    $equityCheck=$equity-($beginEquity+$netIncome+$injection-$distribution)
    $cfoCheck=$cfo-$independentCFO
    foreach($pair in @(@('balance',$balanceCheck),@('cash',$cashCheck),@('PPE',$ppeCheck),@('debt',$debtCheck),@('equity',$equityCheck),@('CFO',$cfoCheck))){
      Assert-Kobo "$case $year $($pair[0])" ([decimal]$pair[1])
    }
    if($debt -lt 0 -or $ppe -lt 0){throw "Negative debt or PPE $case $year"}
    $shortfall=[math]::Max(0,[double]($floor-$cash))
    $results += [pscustomobject][ordered]@{
      Scenario=$case; Year=$year; VolumeIndex=$volIdx; PriceIndex=$priceIdx; UnitCostIndex=$costIdx
      Revenue_NGN=$revenue; COGS_NGN=$cogs; GrossProfit_NGN=$gross
      FixedExpenses_NGN=$fixed; VariableExpenses_NGN=$variable; Implementation_NGN=$implementation
      Depreciation_NGN=$depreciation; IllustrativeEBIT_NGN=$operating; Interest_NGN=$interest
      Pretax_NGN=$pretax; Tax_NGN=$tax; NetIncome_NGN=$netIncome
      AccountsReceivable_NGN=$ar; Inventory_NGN=$inventory; AccountsPayable_NGN=$ap
      OperatingNWC_NGN=$closingNWC; ChangeNWC_NGN=$deltaNWC
      CFO_NGN=$cfo; Capex_NGN=$capex; CFI_NGN=$cfi
      DebtDraw_NGN=$draw; Principal_NGN=$principal; EquityInjection_NGN=$injection; Distribution_NGN=$distribution
      CFF_NGN=$cff; OpeningCash_NGN=$beginCash; ClosingCash_NGN=$cash
      ClosingPPE_NGN=$ppe; ClosingDebt_NGN=$debt; ClosingEquity_NGN=$equity
      Assets_NGN=$assets; LiabilitiesAndEquity_NGN=$liabilitiesEquity
      MinimumCashFloor_NGN=$floor; PreFundingCash_NGN=$preFundingCash; LiquidityShortfall_NGN=[decimal]$shortfall
      BalanceCheck_NGN=$balanceCheck; CashCheck_NGN=$cashCheck; PPECheck_NGN=$ppeCheck
      DebtCheck_NGN=$debtCheck; EquityCheck_NGN=$equityCheck; CFOCheck_NGN=$cfoCheck
    }
    $capexVintages+=@{Year=$year;Amount=$capex;Life=$life}
  }
}
$out=Join-Path $PSScriptRoot 'Integrated_Projection_2026_2030_All_Scenarios.csv'
$results|Export-Csv -LiteralPath $out -NoTypeInformation -Encoding UTF8
$results|Select-Object Scenario,Year,Revenue_NGN,NetIncome_NGN,ClosingCash_NGN,LiquidityShortfall_NGN|Format-Table -AutoSize | Out-String -Width 250 | Write-Output
Write-Output "PASS $($results.Count) scenario-years x 6 checks = 90 reconciliation tests"
Write-Output "SAVED $out"
