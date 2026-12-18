# Phase F | Can funding bridge the turnaround?

**Defer expansion.** No funding is verified. Even the hypothetical upside misses the January 2026 cash floor without immediate capital. Equity could bridge that case if the operating plan holds. A conventional amortising loan at the tested terms cannot. This is a synthetic 60-month liquidity test, not a financing request or investment valuation.

## Before new money

All figures in nominal NGN millions. A floor breach measures the gap to 4m after clearing all amounts due. A missed payment means resources cannot cover the bills themselves.

| Case | January 2026 floor gap | First unpaid | Peak gap | Peak month | Gap after 40m equity | Gap after 40m debt |
|---|---:|---|---:|---|---:|---:|
| Downside | 8.14 | Jan 2026 | 573.15 | Dec 2030 | 533.15 | 592.25 |
| Base | 3.60 | Feb 2026 | 176.61 | Dec 2030 | 136.61 | 195.71 |
| Upside | 2.20 | Feb 2026 | 37.86 | Dec 2027 | 0.00 | 29.81 |

Columns after funding show maximum **remaining** gaps on each separate path. The original peaks coincide with Phase E annual maxima under these timings. The new finding is how early obligations fall due. Pre-funding each year's Phase E tranche in January passes all monthly floors. Waiting until December fails all three cases in January 2026 and leaves peak gaps of 140.37m, 41.08m and 26.54m respectively. An upfront amount equal to the Phase E peak passes arithmetically with no cushion at the trough. The downside and base still consume capital through 2030.

## Financing choices

| Test | Outcome |
|---|---|
| January 2026 equity of 40m | Downside breaches in June and base in November 2026. Upside passes with minimum cash of 6.14m in December 2027. Equity covers early debt service while operations recover. |
| Half available | Upside breaches in August 2026 and peaks 17.86m short. No case passes. |
| Equity delayed to April 2026 | All breach in January. Upside misses payments in February and needs an 8.72m bridge at March end even though injection later clears arrears. |
| January 2026 equity of 50m | Only upside passes. The extra 10m delays the base breach to January 2027. |
| January 2026 debt of 40m | Fails in May 2026, September 2026 and January 2027 respectively. Draw fee 0.80m and total interest 18.30m add 19.10m beyond principal. Upside peaks 29.81m short in December 2028. |
| Delayed debt or larger loan | April draw leaves all January breaches unresolved. Increasing January debt to 50m pushes the upside breach to April 2027 but raises its peak gap to 30.93m. Both fail coverage. |

The 40m January loan requires 0.60m interest per month during 2026, then about 1.111m monthly principal plus declining interest through December 2029. Upside coverage includes legacy obligations.

| Year | Cash available for debt service | Combined service | Coverage |
|---|---:|---:|---:|
| 2026 | −28.24 | 10.80 | −2.62× |
| 2027 | −3.74 | 22.71 | −0.16× |
| 2028 | 15.48 | 19.99 | 0.77× |
| 2029 | 28.33 | 17.27 | 1.64× |
| 2030 | 37.91 | 2.32 | 16.34× |

Only 2029 and 2030 clear 1.25×. The final year benefits from retirement of the new loan. No tested structure covers all scheduled debt service from operations at 1.25× every year. The credit test is diagnostic for equity cases.

## What must change

1. **Secure cash before the first outflows.** Verify bank balances, the availability date and conditions for each tranche. Build a 13-week receipts and payment calendar before reliance. Monthly netting assumes receipts can cover bills within the same month.
2. **Prove the upside operating path.** It assumes 10% then 12% volume growth, 12% then 11% net price growth, fixed cost reductions of 15% then 8%, and collection periods of 28 then 25 days in 2026–27. Validate order retention, price acceptance, plant capacity, staffing costs and supplier agreements together.
3. **Monitor collections weekly.** With 40m upfront, upside has only 2.14m spare at the trough. Four additional days throughout leave 4.28m minimum cash. Five reduce it to 3.81m. Fifteen days cause a June 2027 breach and a 4.84m peak gap. This threshold depends on the assumed AR transition.
4. **Verify savings separately.** With 40m equity the base peak gap falls from 136.61m to 111.35m with a 10% fixed cut or 111.00m with a three-point gross margin lift. Both improvements plus 15 slower days leave 94.54m uncovered in base but preserve upside liquidity. Both improvements alone without funding still leave 22.06m uncovered even in upside.
5. **Keep expansion and valuation deferred.** Seek evidence of operating cash recovery and credible terms for legacy service. Any revised grace, fees, repayment or equity conditions require a fresh run. A cash pass does not address dilution, returns or default remedies.

## Workbook and reproduction

[Open the Excel model](Phase_F_Monthly.xlsx). Decision compares paths, Terms holds the offer inputs, Timing controls calendar assumptions, Annual holds the original anchors and Service shows annual coverage. Filter a scenario tab by Test, retaining row order. Columns AD–AH show cash, unpaid, floor, gap and signed position. AI is a zero check. AM independently rolls net flows. The chart below Decision compares residual gaps.

Edit a copy. Use whole month indices from 1 to 60, calendar months from 1 to 12, nonnegative offers, grace shorter than the term and maturity inside the horizon. Scenario names describe original inputs. Use the Terms amounts after edits. Do not sort linked schedules. The baseline CSV files do not refresh from Excel edits.

From the project root, run the following commands separately. Node rebuilds the three CSVs. Excel verification also regenerates those CSVs, opens the saved workbook read-only and checks the original design. Omit -VerifyOnly to replace the workbook from source.

```powershell
node .\06_DCF_and_Valuation\Phase_F\Monthly.js
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\06_DCF_and_Valuation\Phase_F\Build_Monthly.ps1 -VerifyOnly
```

See [timing and terms](Assumptions.md), [funding comparison](Funding.csv), [monthly cash ledger](Monthly.csv) and [debt service](Debt_Service.csv). CSV amounts are NGN, ratios are multiples and dates use year-month.
