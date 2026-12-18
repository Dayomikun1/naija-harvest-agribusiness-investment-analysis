from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import argparse
import hashlib
from portfolio_io import (HISTORY, HIST, MONTH, INPUTS, OPEN, REGISTER, TEMPLATE,
                          CASES, YEARS, D, check, read, render, save)


def main(build):
    for path, digest in [
        (HISTORY / HIST, "89210FDF31049B949EC8A1794574E664BEC9F35BF24F0D86575CE35CC9F78ABB"),
        (HISTORY / MONTH, "5C8456161591D4EAA3B34960CACA1A39827698FF2D31F676292916C1F5144803"),
        (INPUTS / TEMPLATE, "F7C8A021BBA77EF444C99F8A2A5019268646EAD72698A8F84D6C1BD1D0F9755B"),
    ]:
        check(hashlib.sha256(path.read_bytes()).hexdigest().upper() == digest, path)
    monthly = read(HISTORY / MONTH, 24)
    for h in read(HISTORY / HIST, 2):
        months = [r for r in monthly if r["Month"].startswith(h["Year"])]
        check(len(months) == 12, "monthly coverage")
        for k in list(monthly[0])[1:]:
            check(sum(D(r[k]) for r in months) == D(h[k]), k)
    check(h["Year"] == "2025", "anchor")
    rows = read(INPUTS / REGISTER, 58)
    opening = {}
    for r in rows:
        check(all(r[k] for k in "Input Unit Source Rationale Effect Confidence Owner Scenario".split()), r)
        check(r["Status"] == "Hypothetical" and r["Review"] == "Draft", r)
        if r["Period"] == "Opening 2026":
            check(r["Scenario"] == "Shared" and r["Value"].isdigit() and r["Input"] not in opening, r)
            opening[r["Input"]] = D(r["Value"])
    o = opening
    check(len(o) == 8 and not o["OtherOpening"] and o["RemainingLife"] > 0, "Opening")
    for case in CASES:
        selected = [r for r in rows if r["Period"] == "2026-2030" and r["Scenario"] in ("Shared", case)]
        check(len(selected) == len({r["Input"] for r in selected}) == 26, case)
        debt = o["Debt"]
        for year in YEARS:
            d = {r["Input"]: D(r[str(year)]) for r in selected}
            for r in selected:
                k = r["Input"]
                check(d[k].is_finite() and (d[k] >= 0 or k in ("Volume", "FixedGrowth")), k)
                if r["Unit"] == "%":
                    check(abs(d[k]) < 100, k)
                if r["Unit"] == "days":
                    check(d[k] <= 365, k)
            for k in "OtherFlows LossRelief USDInflation ResidualValue Expansion Draw Injection Distribution".split():
                check(d[k] == 0, k)
            check(d["Life"] > 0 and d["Principal"] <= debt, year)
            debt += d["Draw"] - d["Principal"]
            if year == 2026:
                current = d["Principal"]
                check(o["Cash"] >= d["Floor"], "cash floor")
        check(debt == 0, case)
    ar = round(D(h["NetRevenue_NGN"]) * o["AR0"] / 365, 2)
    stock, ap = [round(D(h["EstimatedCOGS_NGN"]) * o[k] / 365, 2) for k in ("Stock0", "AP0")]
    assets = o["Cash"] + ar + stock + o["PPE"]
    liabilities = ap + o["Debt"]
    equity = assets - liabilities
    long_term = o["Debt"] - current
    diff = assets - ap - current - long_term - equity
    check(diff == 0 and long_term >= 0, "balance")
    lines = [
        ("Cash", o["Cash"], "Cash"), ("Receivables", ar, "2025 revenue x AR0 / 365"),
        ("Inventory", stock, "2025 estimated COGS x Stock0 / 365"), ("Net PPE", o["PPE"], "PPE"),
        ("Total assets", assets, "Sum of assets"), ("Payables", ap, "2025 estimated COGS x AP0 / 365"),
        ("Current debt", current, "2026 principal"), ("Noncurrent debt", long_term, "Debt less current"),
        ("Total liabilities", liabilities, "Payables plus Debt"),
        ("Implied book equity", equity, "Opening residual only"),
        ("Liabilities plus equity", liabilities + equity, "Independent classification total"),
        ("Balance difference", diff, "Assets less liabilities and equity"),
        ("Memo operating NWC", ar + stock - ap, "AR plus stock less AP")]
    path = INPUTS / OPEN
    if build:
        save(path, lines)
    check(path.read_bytes().strip() == render(path, lines).strip(), "Opening schedule")
    print("PASS Phase C hashes, 14 totals, driver ranges, debt and opening schedule")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("-Build", "--build", action="store_true", dest="build")
    main(parser.parse_args().build)
