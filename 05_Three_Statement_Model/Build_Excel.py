from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from portfolio_io import (MODEL, INPUTS, REGISTER, HISTORY, HIST, FORECAST, RECON,
                          CASES, YEARS, HEADERS, check, close, read, save)
from portfolio_excel import (add_chart, editable, highlight, load_layout, populate,
                             recalc, verify_only, workbook)


def build(app, book, sheets):
    for name, layout in sheets.items():
        sheet = book.Sheets(name)
        cells = populate(app, sheet, layout["rows"], 9 if name == "Drivers" else 6, 4)
        for i in layout["bands"]:
            band = cells.Rows(i)
            band.Font.Color = 16777215
            band.Interior.Color = 7830784
            band.Font.Bold = True
            band.NumberFormat = "General"
            band.RowHeight = 23
        for i in layout["bold"]:
            cells.Rows(i).Interior.Color = 15659229
            cells.Rows(i).Font.Bold = True
        for i in layout["pct"]:
            sheet.Range(f"B{i}:F{i}").NumberFormat = "0.00%;[Red](0.00%);0.00%"
        for addr in layout["inputs"]:
            editable(sheet, addr)
        for key, op in [("red", 6), ("gap", 5)]:
            for addr in layout[key]:
                highlight(sheet, addr, op, "0")
        if name == "Historical":
            sheet.Range("B5:C6,B8:C9").Font.Color = 157048
            sheet.Range("B12:C17").Interior.Color = 15659229
        elif name == "Drivers":
            sheet.Range("G:G").ColumnWidth = 10
            sheet.Range("H:I").ColumnWidth = 48
            sheet.Range("H5:I54").WrapText = True
            sheet.Range("A5:I54").RowHeight = 44
        elif name == "Opening":
            for i in range(5, 13):
                sheet.Range(f"D{i}:F{i}").Merge()
                sheet.Range(f"D{i}").WrapText = True
                cells.Rows(i).RowHeight = 33
        elif name == "Dashboard":
            sheet.Range("B5:B7").NumberFormat = "0"
            highlight(sheet, "F5:F7", 3, '="FAIL"')
            for i in range(52, 58):
                cells.Rows(i).Merge()
                cells.Rows(i).WrapText = True
                cells.Rows(i).RowHeight = 29
        else:
            sheet.Range("B5:F7").NumberFormat = "0.0000"
            highlight(sheet, "B65:F67", 3, '="FAIL"')
            highlight(sheet, "B66:F66", 3, '="AT RISK"')
            highlight(sheet, "B68:F68", 4, '="OK"')
    dash = book.Sheets("Dashboard")
    dash.Activate()
    add_chart(dash, "A34:F49", "Unfunded gap to minimum cash  |  NGN millions",
              "B14:F14", ["B15:F15", "B16:F16", "B17:F17"])


def stress(app, book, keys):
    base = book.Sheets("Base")
    drivers = book.Sheets("Drivers")
    baseline = base.Range("A1:F70").Value2
    other = book.Sheets("Downside").Range("B39").Value2
    tests = {
        "BaseDSO": (10, [(22, 2, baseline[7][1]*10/365), (30, 2, -baseline[7][1]*10/365)]),
        "BaseFX": (.1, [(7, 2, .1*.25*.98)]),
        "BaseVolume": (.05, [(8, 2, 110917757.01*1.10*.05)]),
        "SharedMaintenance": (1000000, [(39, 2, -1000000), (14, 3, 200000)]),
        "SharedDraw": (1000000, [(16, 2, 0), (39, 2, 1000000), (16, 3, 220000)]),
    }
    for key, (delta, effects) in tests.items():
        cell = drivers.Range(f"B{keys[key]}")
        old = cell.Value2
        cell.Value2 = old + delta
        recalc(app)
        changed = base.Range("A1:F70").Value2
        for r, c, expected in effects:
            close(changed[r-1][c-1]-baseline[r-1][c-1], expected, key,
                  "1e-10" if key == "BaseFX" else ".01")
        if key.startswith("Base"):
            close(book.Sheets("Downside").Range("B39").Value2, other, "scenario isolation")
        cell.Value2 = old
        recalc(app)
        close(base.Range("B39").Value2, baseline[38][1], "restore")
        print("PASS", key)


def main():
    verify = verify_only()
    spec = load_layout(MODEL / "Model_Layout.js",
                       {"reg": read(INPUTS / REGISTER), "hist": read(HISTORY / HIST)})
    ref = {(r["Scenario"], int(r["Year"])): r for r in read(MODEL / FORECAST, 15)}
    results = []
    sheets = spec["sheets"]
    with workbook(MODEL / "Naija_Harvest_Phase_D.xlsx", list(sheets),
                  lambda app, book: build(app, book, sheets), verify) as (app, book):
        for name in CASES:
            values = book.Sheets(name).Range("A1:F70").Value2
            for col, year in enumerate(YEARS, 1):
                check(values[3][col] == year, "year")
                for i, field in enumerate(HEADERS[FORECAST][2:]):
                    actual = values[spec["map"][i]-1][col]
                    expected = float(ref[name, year][field])
                    tolerance = 1e-10 if i < 3 else .01
                    close(actual, expected, f"{name} {year} {field}", tolerance)
                    if i >= 38:
                        close(actual, 0, field)
                    results.append([name, year, field, actual, expected, abs(actual-expected), tolerance])
                check(values[64][col] == "PASS" and values[66][col] == "OK", "controls")
        stress(app, book, spec["keys"])
    save(MODEL / RECON, results)


if __name__ == "__main__":
    main()
