from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import (CASES, D, MONTHLY, FUNDING, SERVICE, MODEL, FORECAST,
                          SCREEN, PATHS, SHOCKS, GATES, check, close, read, save)

TESTS = ["Unfunded", "E upfront", "E staged Jan", "E staged Dec", "Equity 40", "Half equity",
         "Late equity", "Slow receipts", "Fixed relief", "Margin lift", "Combined", "Debt 40",
         "Debt delayed", "Improved only", "Equity 50", "Debt 50"]


def main():
    funding = read(MONTHLY / FUNDING, 48)
    service = read(MONTHLY / SERVICE, 240)
    read(MODEL / FORECAST, 15)
    summary, deltas, gates = [], [], []
    for case in CASES:
        plans = {r["Test"]: r for r in funding if r["Case"] == case}
        check(set(plans) == set(TESTS), case)
        for test in TESTS:
            r = plans[test]
            ratios = [D(s["DSCR"]) for s in service if s["Case"] == case and s["Test"] == test]
            check(len(ratios) == 5, test)
            close(min(ratios), r["MinDSCR"], test, ".0001")
            cash, credit = r["CashGate"], r["CreditGate"]
            check({cash, credit} <= {"PASS", "FAIL"}, test)
            check(cash != "PASS" or D(r["PeakGap"]) <= D(".01"), "cash gate")
            check(credit != "PASS" or D(r["MinDSCR"]) >= D("1.25"), "credit gate")
            status = "Funding or timing infeasible"
            if cash == "PASS":
                status = "Pass both gates" if credit == "PASS" else "Cash only - credit fails"
            summary.append([case, test, r["FirstGap"], r["FirstUnpaid"], r["PeakGap"], r["Equity"],
                            r["Draw"], r["NewInterest"], r["Fee"], r["MinDSCR"], cash, credit, status,
                            "Synthetic; financing availability unverified; monthly resolution only"])
        base = plans["Equity 40"]
        for test in ("Slow receipts", "Fixed relief", "Margin lift", "Combined", "Equity 50",
                     "Half equity", "Late equity", "Debt 40", "Debt delayed", "Debt 50"):
            r = plans[test]
            change = D(r["PeakGap"]) - D(base["PeakGap"])
            deltas.append([case, "Equity 40", test, base["PeakGap"], r["PeakGap"], change,
                           base["FirstGap"], r["FirstGap"], r["CashGate"], r["CreditGate"]])
        cp, dp = [sum(r[k] == "PASS" for r in plans.values()) for k in ("CashGate", "CreditGate")]
        gates.append([case, 16, cp, 16-cp, dp, 16-dp,
                      "No unconditional expansion; require evidence and investable plan"])
    check(sum(g[2] for g in gates) == 11 and not any(g[4] for g in gates), "baseline gates")
    save(SCREEN / PATHS, summary)
    save(SCREEN / SHOCKS, deltas)
    save(SCREEN / GATES, gates)


if __name__ == "__main__":
    main()
