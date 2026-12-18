from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import DCF, BRIDGE, GRID, check, close, read
from portfolio_excel import workbook


def main():
    bridge = read(DCF / BRIDGE, 15)
    grid = read(DCF / GRID, 27)
    path = DCF / "Naija_Harvest_Phase_I_Conditional_DCF_Verified.xlsx"
    with workbook(path, ["FCFF Bridge", "DCF Sensitivity"], None, True) as (_, book):
        flows = book.Sheets("FCFF Bridge").Range("A4:J18").Value2
        sensitivity = book.Sheets("DCF Sensitivity").Range("A4:L30").Value2
        errors = []
        eligible = 0
        for i, (actual, expected) in enumerate(zip(flows, bridge), 4):
            try:
                check(actual[0] == expected["Scenario"] and actual[1] == int(expected["Year"]),
                      f"FCFF key row {i}")
                close(actual[8], expected["UnleveredFCFF_NGN"], f"FCFF row {i}")
            except ValueError as err:
                errors.append(str(err))
        for i, (actual, expected) in enumerate(zip(sensitivity, grid), 4):
            try:
                check(actual[0] == expected["Scenario"], f"Scenario row {i}")
                close(actual[1], expected["WACC"], f"WACC row {i}", "1e-10")
                close(actual[2], expected["TerminalGrowth"], f"Growth row {i}", "1e-10")
                close(actual[8], expected["TerminalYearFCFF_NGN"], f"Terminal FCFF row {i}")
                if expected["TerminalEconomicsPass"] == "True":
                    eligible += 1
                    close(actual[11], expected["ConditionalEnterpriseValue_NGN"], f"EV row {i}")
                else:
                    check(actual[11] in (None, ""), f"Excluded EV not blank at row {i}")
            except ValueError as err:
                errors.append(str(err))
        check(not errors, "\n".join(errors))
        check(eligible == 9, "Expected nine eligible cases")
        print(f"PASS 15 FCFF and 27 sensitivity rows, 9 EVs and 18 blanks. Upside NGN {sensitivity[22][11]:,.2f}")


if __name__ == "__main__":
    main()
