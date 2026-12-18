"""Shared desktop Excel automation. Requires pywin32, Excel and Node.js."""
import argparse
import json
import subprocess
from contextlib import contextmanager
from win32com.client import DispatchEx
from portfolio_io import CASES, check


def load_layout(script, payload=None):
    cmd = ["node", str(script)]
    if payload is None:
        cmd.append("--excel")
    raw = subprocess.check_output(cmd, cwd=script.parent,
                                  input=json.dumps(payload).encode() if payload else None)
    return json.loads(raw)


def verify_only():
    parser = argparse.ArgumentParser()
    parser.add_argument("-VerifyOnly", "--verify-only", dest="verify", action="store_true")
    return parser.parse_args().verify


def recalc(app):
    app.CalculateFullRebuild()
    check(app.CalculationState == 0 and not app.Iteration, "Excel calculation did not finish")


def highlight(sheet, address, operator, value):
    rule = sheet.Range(address).FormatConditions.Add(1, operator, value)
    rule.Font.Bold = True
    rule.Font.Color = 1572992
    rule.Interior.Color = 14277887


def editable(sheet, address):
    cells = sheet.Range(address)
    cells.Font.Color = 11819538
    cells.Interior.Color = 16773865


def rectangle(sheet, start, end, columns):
    prefix, last = divmod(columns - 1, 26)
    letter = (chr(64 + prefix) if prefix else "") + chr(65 + last)
    return sheet.Range(f"A{start}:{letter}{end}")


def populate(app, sheet, rows, width, header):
    sheet.Activate()
    win = app.ActiveWindow
    win.DisplayGridlines = False
    win.Zoom = 80 if header == 3 else 85
    win.SplitRow = header
    win.SplitColumn = 2 if header == 3 else 1
    win.FreezePanes = True
    sheet.Tab.Color = 7830784
    cells = rectangle(sheet, 1, len(rows), width)
    cells.Font.Name = "Calibri"
    cells.Font.Size = 10
    cells.Font.Color = 4731921
    cells.ColumnWidth = 17 if header == 3 else 19
    cells.RowHeight = 19
    cells.NumberFormat = '#,##0.00;[Red](#,##0.00);"-"'
    if header == 3:
        sheet.Range("A:B").ColumnWidth = 19
    else:
        sheet.Range("A:A").ColumnWidth = 33
    if width == 39:
        sheet.Range(f"B4:B{len(rows)}").NumberFormat = "@"
    cells.Formula = tuple(tuple((row or []) + [None]*(width-len(row or []))) for row in rows)
    for i in (1, 2, header):
        bar = cells.Rows(i)
        bar.Font.Color = 16777215
        bar.Font.Bold = True
        bar.NumberFormat = "General"
        bar.Interior.Color = 7830784 if i == header else 4731921
        bar.RowHeight = 25
        if i <= 2:
            rectangle(sheet, i, i, min(8, width)).Merge()
    cells.Rows(1).Font.Size = 16
    cells.Rows(1).RowHeight = 34
    return cells


def add_chart(sheet, address, title, categories, sources):
    anchor = sheet.Range(address)
    chart = sheet.ChartObjects().Add(anchor.Left, anchor.Top, anchor.Width, anchor.Height).Chart
    chart.ChartType = 51
    chart.HasTitle = True
    chart.ChartTitle.Text = title
    for case, source, color in zip(CASES, sources, (4672963, 7556377, 7830784)):
        series = chart.SeriesCollection().NewSeries()
        series.Name = case
        series.XValues = sheet.Range(categories)
        series.Values = sheet.Range(source)
        series.Format.Fill.ForeColor.RGB = color
    chart.HasLegend = True
    chart.Legend.Position = -4107


@contextmanager
def workbook(path, names, build, verify):
    app = DispatchEx("Excel.Application")
    try:
        app.Visible = False
        app.DisplayAlerts = False
        app.EnableEvents = False
        app.ScreenUpdating = False
        if not verify:
            book = app.Workbooks.Add(-4167)
            app.Calculation = -4135
            book.Sheets(1).Name = names[-1]
            for name in reversed(names[:-1]):
                book.Worksheets.Add().Name = name
            build(app, book)
            app.Iteration = False
            app.Calculation = -4105
            recalc(app)
            book.Sheets(1).Activate()
            book.SaveAs(str(path), 51)
            book.Close(False)
        book = app.Workbooks.Open(str(path), 0, True)
        app.Iteration = False
        recalc(app)
        check(not book.LinkSources(1), "External workbook link")
        for name in names:
            sheet = book.Sheets(name)
            sheet.Activate()
            check(not sheet.CircularReference, f"Circular reference: {name}")
            for row in sheet.UsedRange.Value2:
                for value in row:
                    check(not (type(value) is int and value < -2000000000),
                          f"Spreadsheet error: {name} {value}")
        yield app, book
    finally:
        try:
            while app.Workbooks.Count:
                app.Workbooks(1).Close(False)
        finally:
            app.Quit()
