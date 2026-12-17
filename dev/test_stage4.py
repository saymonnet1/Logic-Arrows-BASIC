#!/usr/bin/env python3
"""Проверка этапа 4: массивы, встроенные функции, DATA/READ."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
from test_stage1 import make_emu, rows, send_line, indicator


def run_program(lines):
    emu = make_emu()
    for line in lines:
        send_line(emu, line)
    send_line(emu, "RUN")
    assert indicator(emu) == 0
    return emu


def test_arrays():
    emu = run_program([
        "10 DIM A(3)",
        "20 LET A(0)=5",
        "30 A(1)=A(0)+2",
        "40 PRINT A(1)",
    ])
    assert rows(emu)[1].rstrip() == "7", rows(emu)

    emu = run_program([
        "10 DIM A(30)",
        "20 A(30)=7",
        "30 PRINT A(30)",
    ])
    assert rows(emu)[1].rstrip() == "7", rows(emu)

    emu = run_program(["10 DIM A(2)", "20 A(3)=1"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 DIM A(31)"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 A(1)=5"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = make_emu()
    send_line(emu, "DIM A(2)")
    send_line(emu, "A(1)=5")
    send_line(emu, "NEW")
    send_line(emu, "PRINT A(1)")
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)


def test_functions():
    emu = run_program(["10 PRINT ABS(-5)+INT(7)+SGN(-3)"])
    assert rows(emu)[1].rstrip() == "11", rows(emu)

    emu = run_program(["10 PRINT SQR(9)+SQR(10)+SQR(0)"])
    assert rows(emu)[1].rstrip() == "6", rows(emu)

    emu = run_program(["10 PRINT SQR(-1)"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)


def test_data_read():
    emu = run_program([
        "10 DATA 1,2,3",
        "20 READ A",
        "30 READ B",
        "40 PRINT A+B",
    ])
    assert rows(emu)[1].rstrip() == "3", rows(emu)

    emu = run_program([
        "10 DATA 10",
        "20 DATA 20,30",
        "30 READ A",
        "40 READ B",
        "50 READ C",
        "60 PRINT A+B+C",
    ])
    assert rows(emu)[1].rstrip() == "60", rows(emu)

    emu = run_program([
        "10 DATA 2*3+1,5",
        "20 READ A",
        "30 READ B",
        "40 PRINT A+B",
    ])
    assert rows(emu)[1].rstrip() == "12", rows(emu)

    emu = run_program([
        "10 DIM A(2)",
        "20 DATA 7",
        "30 READ A(ABS(-1))",
        "40 PRINT A(1)",
    ])
    assert rows(emu)[1].rstrip() == "7", rows(emu)

    emu = run_program([
        "10 DATA 1,2",
        "20 READ A",
        "30 READ B",
        "40 RESTORE",
        "50 READ C",
        "60 PRINT B+C",
    ])
    assert rows(emu)[1].rstrip() == "3", rows(emu)

    emu = run_program([
        "10 DATA 1,2,3",
        "20 LET A=0",
        "30 FOR I=1 TO 3",
        "40 READ B",
        "50 LET A=A+B",
        "60 NEXT I",
        "70 PRINT A",
    ])
    assert rows(emu)[1].rstrip() == "6", rows(emu)

    emu = run_program(["10 READ A"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 DATA 1", "20 READ A", "30 READ B"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 READ A(1)"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 DATA 1,2", "20 READ A,B"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = make_emu()
    send_line(emu, "10 DATA 1")
    send_line(emu, "READ A")
    send_line(emu, "PRINT A")
    assert rows(emu)[1].rstrip() == "1", rows(emu)

    emu = make_emu()
    send_line(emu, "10 DATA 1,2")
    send_line(emu, "20 READ A")
    send_line(emu, "30 PRINT A")
    send_line(emu, "RUN")
    send_line(emu, "RUN")
    assert rows(emu)[1].rstrip() == "1", rows(emu)


def main():
    test_arrays()
    test_functions()
    test_data_read()
    print("этап 4: OK")


if __name__ == "__main__":
    main()
