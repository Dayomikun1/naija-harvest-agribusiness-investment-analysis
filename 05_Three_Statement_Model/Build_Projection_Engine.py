from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import (CASES, YEARS, D, HISTORY, HIST, INPUTS, OPEN, REGISTER,
                          MODEL, FORECAST, check, close, read, save)


def main():
    anchor, = [r for r in read(HISTORY / HIST) if r["Year"] == "2025"]
    register = read(INPUTS / REGISTER)
    o = {r["Opening_2026_Hypothetical"]: D(r["NGN"]) for r in read(INPUTS / OPEN)}
    results = []
    for case in CASES:
        cash, ar, stock, ap, plant, equity = [
            o[key] for key in ("Cash", "Receivables", "Inventory", "Payables", "Net PPE", "Implied book equity")
        ]
        debt = o["Current debt"] + o["Noncurrent debt"]
        close(cash + ar + stock + plant, ap + debt + equity, "opening")
        volume = price = cost = D(1)
        fixed = D(anchor["FixedOperatingExpenses_NGN"])
        vintages = []
        for year in YEARS:
            def driver(name):
                matches = [r for r in register if r["Input"] == name]
                row, = ([r for r in matches if r["Scenario"] == case] or
                        [r for r in matches if r["Scenario"] == "Shared"])
                value = D(row[str(year)])
                check(value.is_finite(), name)
                return value / 100 if row["Unit"] == "%" else value

            volume *= 1 + driver("Volume")
            price *= 1 + driver("Price")
            share = driver("ImportShare")
            local = (1 - share) * driver("Inflation")
            imported = share * ((1 + driver("FX")) * (1 + driver("USDInflation")) - 1)
            cost *= (1 + local + imported) * (1 - driver("Efficiency"))
            sales = D(anchor["NetRevenue_NGN"]) * volume * price
            cogs = D(anchor["EstimatedCOGS_NGN"]) * volume * cost
            gross = sales - cogs
            fixed *= 1 + driver("FixedGrowth")
            variable = sales * driver("VariableRatio")
            launch = driver("Implementation")
            dep = o["Net PPE"] / 5 + sum(amount/life for start, amount, life in vintages
                                          if start < year <= start + life)
            ebit = gross - fixed - variable - launch - dep
            interest = debt * driver("Rate")
            pretax = ebit - interest
            tax = max(0, pretax) * driver("Tax")
            net = pretax - tax
            receivable = sales * driver("DSO") / 365
            inventory = cogs * driver("DIO") / 365
            payable = cogs * driver("DPO") / 365
            nwc = receivable + inventory - payable
            change = nwc - (ar + stock - ap)
            cfo = net + dep - change
            capex = driver("Maintenance") + driver("Expansion")
            vintages.append((year, capex, driver("Life")))
            draw, principal, issue, dividend, floor = map(
                driver, ("Draw", "Principal", "Injection", "Distribution", "Floor"))
            cff = draw - principal + issue - dividend
            before = cash + cfo - capex - principal - dividend
            end = cash + cfo - capex + cff
            ppe = plant + capex - dep
            loan = debt + draw - principal
            book = equity + net + issue - dividend
            assets = end + receivable + inventory + ppe
            claims = payable + loan + book
            direct = (sales - (receivable-ar) - cogs - (inventory-stock) + (payable-ap)
                      - fixed - variable - launch - interest - tax)
            checks = [assets-claims, end-cash-cfo+capex-cff, ppe-plant-capex+dep,
                      loan-debt-draw+principal, book-equity-net-issue+dividend, cfo-direct]
            for diff in checks:
                close(diff, 0, f"{case} {year}")
            results.append([case, year, volume, price, cost, sales, cogs, gross, fixed, variable,
                            launch, dep, ebit, interest, pretax, tax, net, receivable, inventory,
                            payable, nwc, change, cfo, capex, -capex, draw, principal, issue,
                            dividend, cff, cash, end, ppe, loan, book, assets, claims, floor,
                            before, max(0, floor-end), *checks])
            cash, ar, stock, ap, plant, debt, equity = end, receivable, inventory, payable, ppe, loan, book
    save(MODEL / FORECAST, results)
    print("PASS 90 accounting checks")


if __name__ == "__main__":
    main()
