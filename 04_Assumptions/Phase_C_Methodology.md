# Naija Harvest Foods | Phase C design • 17 December 2026

Synthetic training case • nominal NGN • draft v1 • no approved forecast

## Boundaries and governance

Use the Phase B annual CSV in 03_Historical_Financials as the read-only source. NetRevenue_NGN, EstimatedCOGS_NGN, FixedOperatingExpenses_NGN and VariableOperatingExpenses_NGN for 2025 anchor the forecast. Confidence is high in arithmetic only. Keep every Unknown including historical depreciation unchanged. Phase F provides examples of cost behaviour and turnaround levers only.

The register uses whole percentage points (10 means 10%), NGN amounts and annual calendar periods. Opening rows apply at 1 January 2026 only. Shared rows apply to every case. Select one case in full. All proposed values including zero exclusions are low-confidence synthetic choices. The base case is a test of stabilisation. Downside combines weaker repeat demand with cost and collection pressure. Upside requires repeat orders, pricing power and sustained savings. No probability weights. Scenario paths taper toward steadier operations. They are judgement ranges without market calibration.

### Review before integration

- [ ] Analyst checks unique keys, complete units and years, historical hashes and derived formulas. Preserve the original template and each reviewed version.
- [ ] Assigned role attaches dated evidence or records why a hypothetical sensitivity is useful. Challenge annual paths against budgets, contracts and capacity. Check price versus volume, inflation versus FX and savings versus implementation costs.
- [ ] Finance reconciles opening classifications, depreciation overlap, tax treatment, facility terms and payment timing. No automatic conversion of historical losses into tax assets.
- [ ] Independent reviewer records ID, old and new values, case, years, reason, source, reviewer, date and test outcome in a versioned change log. Move Draft to Reviewed then Approved for simulation or Rejected. Reopen changed rows and dependent calculations. Unresolved items stay visible.
- [ ] Model owner reruns controls across all cases before release. Approval for simulation conveys no factual assurance. No approvals recorded.

## Calculation contract

Use unrounded calculations except opening balances rounded individually to kobo. Use 365 days throughout to standardise ratios. Opening receivables use 2025 revenue. Inventory and payables use estimated 2025 COGS, a purchases proxy because purchases are unavailable. Multiply by respective days / 365. Opening book equity is the disclosed residual assets less liabilities, with no inferred historical ownership split. Carry this common opening into every case. No opening entry passes through 2026 cash flow.

Start volume and net price indices at 1 for 2025 to avoid inventing pack counts. Compound each by its own annual growth. Revenue = anchor revenue × both indices. Compound unit cost index by 1 + (1 − import share) × local inflation + import share × NGN depreciation, then multiply by (1 − efficiency). Positive depreciation means more NGN per USD. Hold USD prices flat as an isolated FX stress. No spot rate needed. COGS = anchor COGS × volume index × unit cost index. Derive gross margin as 1 − COGS / revenue. Price and fixed growth already include inflation.

Treat fixed and variable expenses as cash costs prospectively to isolate asset depreciation. Scale prior fixed expense by 1 + fixed growth. Variable cost = revenue × variable ratio. Expense implementation separately when paid. Deduct straight-line depreciation from operating surplus. Divide opening net PPE by remaining life and each new capex vintage by its life, starting the year after year-end commissioning. Cap at remaining carrying amount. Interest = opening debt × annual rate, paid in year. Principal and new funding move at year-end. Tax = positive pretax income × illustrative rate, paid immediately. No statutory inference.

Apply annual days to current revenue or COGS using opening conventions. Operating NWC = receivables + inventory − payables. This annual design misses seasonal troughs. Require monthly cash planning and capacity evidence before treating growth as feasible. Expansion remains off pending a separate incremental capacity, cost and demand case. Cost of equity, capital weights, WACC, terminal growth and reinvestment stay unassigned until valuation review.

## Required integration tests • specification only

Run each year in each case. Require absolute monetary differences ≤ NGN 0.01 with iteration disabled. Reject missing links, spreadsheet errors, circular paths and case leakage. Tie each opening to prior closing and 2026 to the common schedule.

1. Assets = cash + receivables + inventory + net PPE. Compare independently with payables + debt + equity. Equity rolls by net income + contributions − distributions. Never recompute equity as a residual after opening.
2. Net PPE closes at opening + capex − depreciation. Check vintage lives, nonnegative balances and no depreciation beyond cost. Reconcile NWC component movements independently.
3. CFO = net income + depreciation − change in operating NWC. Cross-check against revenue less increase in receivables, less COGS and inventory increase, plus payable increase, less cash expenses, interest and tax. CFI = negative capex. CFF = draws + contributions − principal − distributions. Check closing cash less opening cash equals CFO + CFI + CFF. Count interest once in CFO.
4. Debt closes at opening + draws − principal. Reject principal above opening debt, negative debt, unscheduled funding or maturity balances after 2030. Tie current debt to next scheduled principal capped by closing debt. Reconcile interest independently. Flag debt service above CFO plus cash interest where service is positive.
5. Show pre-funding cash = opening cash + CFO + CFI − principal − distributions. Compare both pre- and post-funding cash against minimum liquidity. Report first breach and magnitude separately. Negative cash is an unresolved deficit that blocks feasibility, never an implied overdraft. No cash, borrowing or equity plugs. A balanced model can still fail liquidity.
6. Stress tests should raise receivables and reduce CFO when collection days increase, increase unit costs when FX weakens at positive import share, and leave current interest unchanged when year-end draws change. Restore inputs after testing.
