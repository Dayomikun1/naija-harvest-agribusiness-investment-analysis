$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$project2 = Split-Path -Parent $PSScriptRoot
$project1 = Join-Path (Split-Path -Parent $project2) '01_SME_Business_Performance'
$salesPath = Join-Path $project1 '06_SQL_Queries\01_Data_Import\Sales.csv'
$expensePath = Join-Path $project1 '06_SQL_Queries\01_Data_Import\Expenses.csv'
$sqlPath = Join-Path $project1 '06_SQL_Queries\Query_Results\11_Financial_Analysis_1.csv'
foreach ($p in @($salesPath, $expensePath, $sqlPath)) { if (-not (Test-Path -LiteralPath $p)) { throw "Source missing: $p" } }
$sales = @(Import-Csv -LiteralPath $salesPath)
$expenses = @(Import-Csv -LiteralPath $expensePath)
$sql = @(Import-Csv -LiteralPath $sqlPath)
if ($sales.Count -ne 2500) { throw "Sales count mismatch: $($sales.Count)" }
if ($expenses.Count -ne 240) { throw "Expenses count mismatch: $($expenses.Count)" }
if (@($sales.SalesLineID | Sort-Object -Unique).Count -ne $sales.Count) { throw 'Duplicate SalesLineID' }
if (@($expenses.ExpenseID | Sort-Object -Unique).Count -ne $expenses.Count) { throw 'Duplicate ExpenseID' }
$out = @()
$monthRows = @()
foreach ($yr in @(2024,2025)) {
  $revenue = [decimal]0; $cogs = [decimal]0; $fixed = [decimal]0; $variable = [decimal]0
  foreach ($s in $sales) {
    if (-not $s.InvoiceDate.StartsWith("$yr-")) { continue }
    $q=[decimal]::Parse($s.QuantitySold,[cultureinfo]::InvariantCulture)
    $price=[decimal]::Parse($s.UnitSellingPrice_NGN,[cultureinfo]::InvariantCulture)
    $discount=[decimal]::Parse($s.DiscountAmount_NGN,[cultureinfo]::InvariantCulture)
    $unitCost=[decimal]::Parse($s.UnitCostAtSale_NGN,[cultureinfo]::InvariantCulture)
    $revenue += $q*$price-$discount
    $cogs += $q*$unitCost
  }
  foreach ($e in $expenses) {
    if (-not $e.Month.StartsWith("$yr-")) { continue }
    $amount=[decimal]::Parse($e.Amount_NGN,[cultureinfo]::InvariantCulture)
    if ($e.CostType -eq 'Fixed') { $fixed += $amount }
    elseif ($e.CostType -eq 'Variable') { $variable += $amount }
    else {throw "Unknown CostType $($e.ExpenseID)"}
  }
  $gp=$revenue-$cogs; $opex=$fixed+$variable; $operating=$gp-$opex
  $control=@($sql | Where-Object { $_.Yr -eq "$yr" })
  if ($control.Count -ne 1) { throw "Missing SQL control for $yr" }
  foreach ($item in @(@('Revenue',$revenue),@('GP',$gp),@('Expenses',$opex),@('EstimatedOperatingProfit',$operating))) {
    $expected=[decimal]::Parse($control[0].($item[0]),[cultureinfo]::InvariantCulture)
    if ([math]::Abs([decimal]($expected - $item[1])) -gt [decimal]0.01) { throw "Control mismatch $yr $($item[0]): $expected vs $($item[1])" }
  }
  $out += [pscustomobject][ordered]@{
    Year=$yr; NetRevenue_NGN=$revenue; EstimatedCOGS_NGN=$cogs; EstimatedGrossProfit_NGN=$gp
    GrossMargin_Pct=[math]::Round((100*$gp/$revenue),4)
    FixedOperatingExpenses_NGN=$fixed; VariableOperatingExpenses_NGN=$variable
    TotalOperatingExpenses_NGN=$opex; EstimatedOperatingProfit_NGN=$operating
    OperatingMargin_Pct=[math]::Round((100*$operating/$revenue),4)
    OtherIncome_NGN='Unknown'; Depreciation_NGN='Unknown'; Interest_NGN='Unknown'
    IncomeTax_NGN='Unknown'; NetIncome_NGN='Unknown'; OperatingCashFlow_NGN='Unknown'
  }
  for ($m=1;$m -le 12;$m++) {
    $prefix = '{0}-{1:00}' -f $yr,$m
    $mr=[decimal]0;$mc=[decimal]0;$mf=[decimal]0;$mv=[decimal]0
    foreach ($s in $sales) {
      if (-not $s.InvoiceDate.StartsWith($prefix)) { continue }
      $q=[decimal]$s.QuantitySold
      $mr += $q*[decimal]$s.UnitSellingPrice_NGN-[decimal]$s.DiscountAmount_NGN
      $mc += $q*[decimal]$s.UnitCostAtSale_NGN
    }
    foreach ($e in $expenses) {
      if (-not $e.Month.StartsWith($prefix)) {continue}
      if ($e.CostType -eq 'Fixed') {$mf += [decimal]$e.Amount_NGN} else {$mv += [decimal]$e.Amount_NGN}
    }
    $monthRows += [pscustomobject][ordered]@{Month="$prefix-01";NetRevenue_NGN=$mr;EstimatedCOGS_NGN=$mc;EstimatedGrossProfit_NGN=($mr-$mc);FixedOperatingExpenses_NGN=$mf;VariableOperatingExpenses_NGN=$mv;TotalOperatingExpenses_NGN=($mf+$mv);EstimatedOperatingProfit_NGN=($mr-$mc-$mf-$mv)}
  }
}
foreach ($year in @(2024,2025)) {
  $rows=@($monthRows | Where-Object {$_.Month.StartsWith("$year-")})
  if ($rows.Count -ne 12) {throw "Expected 12 months in $year"}
  $annual=@($out | Where-Object Year -eq $year)[0]
  foreach ($field in @('NetRevenue_NGN','EstimatedCOGS_NGN','EstimatedGrossProfit_NGN','FixedOperatingExpenses_NGN','VariableOperatingExpenses_NGN','TotalOperatingExpenses_NGN','EstimatedOperatingProfit_NGN')) {
    $sum=[decimal]0;foreach($row in $rows){$sum += [decimal]$row.$field}
    if ($sum -ne [decimal]$annual.$field) {throw "Monthly reconciliation failed $year $field diff $($sum-[decimal]$annual.$field)"}
  }
}
$outPath=Join-Path $PSScriptRoot 'Historical_Operating_Statement_2024_2025.csv'
$monthlyPath=Join-Path $PSScriptRoot 'Monthly_Operating_Reconstruction_2024_2025.csv'
$out | Export-Csv -LiteralPath $outPath -NoTypeInformation -Encoding UTF8
$monthRows | Export-Csv -LiteralPath $monthlyPath -NoTypeInformation -Encoding UTF8
Write-Output 'PASS: 2500 unique sales records; 240 unique expense records'
Write-Output 'PASS: annual SQL controls; monthly totals; 24 monthly rows'
$out | Format-Table Year,NetRevenue_NGN,EstimatedCOGS_NGN,EstimatedGrossProfit_NGN,TotalOperatingExpenses_NGN,EstimatedOperatingProfit_NGN -AutoSize
Write-Output "Wrote $outPath"
Write-Output "Wrote $monthlyPath"
