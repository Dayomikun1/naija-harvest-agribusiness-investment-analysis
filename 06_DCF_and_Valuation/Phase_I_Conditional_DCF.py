from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import (CASES, D, MODEL, FORECAST, SCREEN, PATHS, DCF, BRIDGE,
                          GRID, check, read, save, scenario)


def main():
    annual = read(MODEL / FORECAST, 15)
    paths = read(SCREEN / PATHS, 48)
    flows, grid = [], []
    rate = D(".25")
    for case in CASES:
        rows = scenario(annual, case)
        cashflows = []
        for r in rows:
            year = int(r["Year"])
            ebit, dep, capex, delta = [D(r[k + "_NGN"]) for k in
                                       ("IllustrativeEBIT", "Depreciation", "Capex", "ChangeNWC")]
            tax = max(0, ebit) * rate
            nopat = ebit - tax
            fcff = nopat + dep - capex - delta
            cashflows.append(fcff)
            flows.append([case, year, year-2025, ebit, tax, nopat, dep, capex, delta, fcff,
                          fcff > 0, "Phase D synthetic hypothetical annual projections"])
        nwc = D(rows[-1]["OperatingNWC_NGN"])
        passes = [sum(p["Case"] == case and p[k] == "PASS" for p in paths)
                  for k in ("CashFloorGate", "CoverageGate")]
        for w in map(D, (".25", ".30", ".35")):
            pv = sum(cf / (1+w)**t for t, cf in enumerate(cashflows, 1))
            for g in map(D, (".02", ".04", ".06")):
                check(w > g, "WACC must exceed growth")
                reinvest = max(dep, capex) * (1+g)
                increment = max(0, nwc*g)
                terminal_ebit = ebit * (1+g)
                terminal = terminal_ebit - max(0, terminal_ebit)*rate + dep*(1+g) - reinvest - increment
                eligible = min(ebit, fcff, terminal) > 0
                tv = discounted = ev = None
                status = "No terminal value: loss-making/nonpositive FCFF economics"
                if eligible:
                    tv = terminal / (w-g)
                    discounted = tv / (1+w)**5
                    ev = pv + discounted
                    status = "Illustrative going-concern DCF only; funding and debt-service gates unresolved"
                check(eligible == (case == "Upside"), "terminal eligibility")
                grid.append([case, w, g, pv, ebit, fcff, reinvest, increment, terminal, eligible,
                             tv, discounted, ev, *passes, False, status,
                             "Nominal NGN; synthetic, discount rates not market-calibrated"])
    check(len(flows) == 15 and len(grid) == 27 and not any(r[15] for r in grid), "DCF gates")
    save(DCF / BRIDGE, flows)
    save(DCF / GRID, grid)
    print(f"Illustrative upside EV at 30% / 4%: NGN {grid[22][12]:,.2f}")


if __name__ == "__main__":
    main()
