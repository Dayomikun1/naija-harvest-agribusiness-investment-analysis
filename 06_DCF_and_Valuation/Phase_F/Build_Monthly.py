from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from portfolio_io import MONTHLY, FUNDING, SERVICE, LEDGER, check, close, read
from portfolio_excel import add_chart, editable, highlight, load_layout, populate, rectangle, verify_only, workbook


def build(app, book, sheets):
    for name, rows in sheets.items():
        sheet = book.Sheets(name)
        height, width = len(rows), len(rows[2])
        cells = populate(app, sheet, rows, width, 3)
        if name != "Timing":
            rectangle(sheet, 3, height, width).AutoFilter()
        if name == "Decision":
            sheet.Range("C:N").ColumnWidth = 13
            sheet.Range("I4:J51").NumberFormat = '0.00"x";[Red](0.00"x");"-"'
            highlight(sheet, "K4:L51", 3, '="FAIL"')
            highlight(sheet, "E4:E51", 5, "0.000000005")
            for i in (4, 20, 36):
                cells.Rows(i).Font.Bold = True
                cells.Rows(i).Interior.Color = 15659229
        elif name == "Terms":
            editable(sheet, "B8:G19,H15:L16,H19:L19")
            sheet.Range("F4:I19").NumberFormat = "0.00%"
            sheet.Range("B4:B19,E4:E19,J4:K19").NumberFormat = "0"
        elif name == "Annual":
            sheet.Range("B4:B18").NumberFormat = "0"
            sheet.Range("P4:P18").NumberFormat = "0%"
        elif name == "Timing":
            editable(sheet, "E9:E13")
            sheet.Range("D:D").ColumnWidth = 23
            sheet.Range("C4:C15").NumberFormat = "0.00%"
            sheet.Range("A4:A15,E9:E13").NumberFormat = "0"
        elif name == "Service":
            sheet.Range("C4:C243").NumberFormat = "0"
            highlight(sheet, "J4:J243", 3, '="FAIL"')
        else:
            highlight(sheet, f"AJ4:AJ{height}", 3, '="FAIL"')
            for column in ("AG", "AE"):
                highlight(sheet, f"{column}4:{column}{height}", 5, "0.005")
            sheet.Range(f"AD4:AD{height}").Interior.Color = 15659229
            sheet.Range(f"O4:O{height}").Font.Bold = True
    dash = book.Sheets("Decision")
    dash.Activate()
    add_chart(dash, "A54:J70", "Peak remaining gap by funding plan   /   NGN millions",
              "B4:B19", ["E4:E19", "E20:E35", "E36:E51"])


def compare(book, name, source, expected):
    count = 0
    last = None
    for record in read(MONTHLY / source, expected):
        tab = record["Case"] if name == "Monthly" else name
        if tab != last:
            values = book.Sheets(tab).UsedRange.Value2
            last = tab
            index = 3
        row = values[index]
        index += 1
        fields = list(record)
        if name == "Monthly":
            fields = fields[1:]
        if name == "Decision":
            fields = fields[:14]
        for j, field in enumerate(fields):
            actual, ref = row[j], record[field]
            label = f"{tab} row {index} {field}"
            try:
                float(ref)
            except ValueError:
                check(actual == ref, f"{label}: {actual} vs {ref}")
            else:
                if name == "Decision" and j in (4, 6, 7, 12, 13):
                    actual *= 1e6
                close(actual, ref, label)
            count += 1
        if name == "Service" and record["Test"] == "Unfunded":
            for diff in row[11:14]:
                close(diff, 0, "Annual bridge")
    print(f"PASS {name}: {count} cells")


def main():
    verify = verify_only()
    sheets = load_layout(MONTHLY / "Monthly.js")
    with workbook(MONTHLY / "Phase_F_Monthly.xlsx", list(sheets),
                  lambda app, book: build(app, book, sheets), verify) as (_, book):
        compare(book, "Decision", FUNDING, 48)
        compare(book, "Service", SERVICE, 240)
        compare(book, "Monthly", LEDGER, 2880)


if __name__ == "__main__":
    main()
