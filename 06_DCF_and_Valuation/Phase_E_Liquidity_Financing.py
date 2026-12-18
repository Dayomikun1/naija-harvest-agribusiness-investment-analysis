from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import CASES, D, MODEL, FORECAST, DCF, PROFILE, STRUCTURES, check, close, read, save, scenario


def main():
    data = read(MODEL / FORECAST, 15)
    annual, summary = [], []
    for case in CASES:
        rows = scenario(data, case)
        peak = peak_year = worst = 0
        previous = D(5000000)
        first = "None"
        for r in rows:
            year = int(r["Year"])
            end, floor = D(r["ClosingCash_NGN"]), D(r["MinimumCashFloor_NGN"])
            gap = max(0, floor - end)
            close(gap, r["LiquidityShortfall_NGN"], "gap")
            close(previous, r["OpeningCash_NGN"], "opening")
            previous = end
            worst = min(worst, end)
            if gap and first == "None":
                first = year
            tranche = max(0, gap - peak)
            if tranche:
                peak, peak_year = gap, year
            check(end + peak >= floor - D(".01"), "staged funding")
            annual.append([case, year, r["Revenue_NGN"], r["NetIncome_NGN"], r["CFO_NGN"],
                           r["Capex_NGN"], end, floor, gap, tranche, peak, end+peak,
                           "Assumed exactly by year-end; intra-year cash unmet",
                           "Hypothetical modelling, no capital committed"])
        for r in rows:
            check(D(r["ClosingCash_NGN"]) + peak >= D(r["MinimumCashFloor_NGN"]) - D(".01"), "upfront")
        summary.append([case, first, peak_year, peak, peak, annual[-5][9], worst, previous, "No",
                        "No intra-year testing, funding costs, covenants, taxes on financing, or investor returns"])
    save(DCF / PROFILE, annual)
    save(DCF / STRUCTURES, summary)


if __name__ == "__main__":
    main()
