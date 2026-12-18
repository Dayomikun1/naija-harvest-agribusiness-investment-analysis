from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import ROOT, HISTORY, HIST, MONTH, D, check, close, read, save


def main():
    sql = ROOT.parent / "01_SME_Business_Performance" / "06_SQL_Queries"
    sales = read(sql / "01_Data_Import/Sales.csv", 2500)
    expenses = read(sql / "01_Data_Import/Expenses.csv", 240)
    controls = read(sql / "Query_Results/11_Financial_Analysis_1.csv", 2)
    for rows, field in [(sales, "SalesLineID"), (expenses, "ExpenseID")]:
        check(len({r[field] for r in rows}) == len(rows), f"Duplicate {field}")
    monthly, annual = [], []
    for year in (2024, 2025):
        for month in range(1, 13):
            prefix = f"{year}-{month:02}"
            revenue = cost = D(0)
            op = {"Fixed": D(0), "Variable": D(0)}
            for r in sales:
                if r["InvoiceDate"].startswith(prefix):
                    q = D(r["QuantitySold"])
                    revenue += q * D(r["UnitSellingPrice_NGN"]) - D(r["DiscountAmount_NGN"])
                    cost += q * D(r["UnitCostAtSale_NGN"])
            for r in expenses:
                if r["Month"].startswith(prefix):
                    op[r["CostType"]] += D(r["Amount_NGN"])
            gp, total = revenue - cost, sum(op.values())
            monthly.append([prefix + "-01", revenue, cost, gp, *op.values(), total, gp - total])
        rev, cost, gp, fixed, variable, total, profit = [
            sum(col) for col in list(zip(*monthly[-12:]))[1:]
        ]
        control, = [r for r in controls if int(r["Yr"]) == year]
        for field, value in zip(("Revenue", "GP", "Expenses", "EstimatedOperatingProfit"),
                                (rev, gp, total, profit)):
            close(value, control[field], f"{year} {field}")
        close(rev - cost - fixed - variable, profit, "monthly totals")
        annual.append([year, rev, cost, gp, round(100*gp/rev, 4), fixed, variable,
                       total, profit, round(100*profit/rev, 4), *(["Unknown"] * 6)])
    save(HISTORY / HIST, annual)
    save(HISTORY / MONTH, monthly)


if __name__ == "__main__":
    main()
