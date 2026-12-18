# Phase E — Financing feasibility and liquidity gate

**Date:** 17 December 2026
**Case:** Naija Harvest Foods, fictional Nigerian food manufacturer
**Status:** Illustrative year-end funding analysis; not an investment offer, capital request, audited financial projection or valuation.

## Executive conclusion

The existing turnaround projection is not fundable from its assumed internal cash resources in any of the three scenarios. Every case first breaches the **hypothetical ₦4 million minimum year-end cash** in 2026. The model needs external capital or a materially different operating and creditor restructuring plan even before evaluating expansion.

| Scenario | 2026 gap to cash floor | Peak year-end gap through 2030 | When peak occurs |
|---|---:|---:|---|
| Downside | ₦79.67m | ₦573.15m | 2030 |
| Base | ₦46.50m | ₦176.61m | 2030 |
| Upside | ₦30.84m | ₦37.86m | 2027 |

These are results from an assumed, five-year, nominal-NGN financial model, not an actual company's demonstrated cash requirement. Funding beyond the first year reflects continuing deficits in the unchanged operating plan. The very large downside buffer is a **risk signal** suggesting an unviable scenario rather than a recommended capital raise.

## Funding alternatives compared

### A. No new funding — fail

The validated forecast assumes zero new debt and equity draws. All three scenarios have negative closing cash for 2026. Negative cash is an **unfunded model deficit**; it cannot be interpreted as a real-world overdraft or feasible business continuation.

### B. One-time equity injection before operations — hypothetical

A single upfront injection equal to the **peak year-end gap** keeps the model's **annual closing cash** above the floor, if the operating projections are unchanged. This requires ₦573.15m in the downside, ₦176.61m in the base, or ₦37.86m in the upside. It creates a cash cushion but no new profit, does not include issuance costs or shareholder dilution, and does not validate demand, monthly runway or investor returns. Annual surplus capital is assumed held as cash without interest.

### C. Staged equity injections — hypothetical

Inject just enough equity by each forecast year-end to meet the floor. The **total** injected by 2030 equals the running maximum annual gap (same amounts as upfront), but funding is phased rather than committed at inception. This requires irrevocable access to each future tranche and sufficiently early payment to cover intra-year troughs. The model does not prove such commitments exist. Milestone-gated disbursements risk nonperformance during cash crises.

### D. Additional debt — not demonstrated viable

New borrowing increases cash on drawdown but brings interest, repayment, security, covenants and refinancing risk. Operating cash flow is generally poor, and the case already assumes ₦10m opening debt with ₦2m annual principal repayments. **Do not substitute debt for equity without a lender terms schedule, debt service coverage, refinance plan and monthly liquidity model.** A debt-only solution is not verified.

### E. Non-financing operational measures — necessary before expansion

Cost restructuring, repeat-order recovery, supplier/customer terms, staged capex and cash conservation should be tested alongside funding. Their effects must flow through the financial model once only. A reduction in the financial need is not proof that a real saving or order commitment exists.

## Investment decision framework

**Current provisional decision: defer unconditional expansion investment.** Consider any hypothetical stabilisation capital only after the following gates:

1. Historical receivable/payable balances, bank accounts, debt, assets, taxes and expense classification are backed by evidence or transparently replaced by defensible illustrative assumptions.
2. A 13-week cash flow forecast and monthly rolling liquidity schedule demonstrate operating feasibility, including seasonal shortfalls, working capital and payroll.
3. A credible cost restructuring and customer recovery programme supports expected margins, volumes, capacity and cash collections.
4. A financing term sheet (equity or debt) identifies amount, timing, risk-bearing, investor rights, rates, fees, security and repayment/dilution implications.
5. A clean, funding-feasible base/downside business plan demonstrates plausible debt service and adequate cash buffers.
6. Only then calculate enterprise and equity valuation with explicit WACC, reinvestment, terminal assumptions, comparables and sensitivity.

The **upside 2030 positive net income or cash** does not repair 2026 and 2027 cash shortages in the unfunded model. Any valuation that discounts future cash flows without resolving early funding needs is incomplete.

## Calculation and reproducibility

Inputs:
- `../05_Three_Statement_Model/Integrated_Projection_2026_2030_All_Scenarios.csv`
- `../04_Assumptions/Phase_C_Register.csv`
- `../04_Assumptions/Opening_2026_Hypothetical.csv`

Script: `Phase_E_Liquidity_Financing.ps1`. Outputs:
- `Phase_E_Annual_Funding_Profile.csv`
- `Phase_E_Equity_Structures_Comparison.csv`

The script checks original source row counts and beginning/ending cash rollforward, reconciles unfinanced gap as max(0, minimum cash - unfunded closing cash), calculates staged new equity only when the cumulative amount is insufficient, and asserts all 15 pro forma year-end closings remain at/above the floor after injections. It separately verifies an upfront amount equal to the peak gap covers the annual closings.

Run from any PowerShell directory:
```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\06_DCF_and_Valuation\Phase_E_Liquidity_Financing.ps1"
```
The command above assumes Project 2 is the current working directory.

## Critical limitations

- Assumed cash floor ₦4m and assumed opening cash ₦5m are not observed facts.
- Annual end-year testing can miss worse weekly/monthly liquidity troughs. Staged finance cannot realistically be transferred *after* operations run out of money.
- No tax shield, financing fees, coupon, debt covenant, dilution, cost of equity, committed future capital or real lender/investor response is modelled.
- Equity funding changes cash and equity, not operating performance; it is not investment value creation.
- Source company and data are fictional/synthetic. No actual investment should be based on this exercise.
- **No DCF has been completed in this phase**; negative balances and insolvency-like outcomes demand caution before any terminal value assumption.

## Next task for Codex / Phase F

Create a **driver-linked monthly liquidity assessment and practical funding schedule** using separate assumptions for receipt/payment timing. Include minimum cash checks, funding dates, a debt-service diagnostic, and an explicit viable-versus-unfunded decision gate. Provide sensitivity to receivable days, gross margin, fixed costs and funding delay. Review independent source data and assumption provenance before DCF. Preserve original workbooks and exports; no push/publication without instruction.
