#!/usr/bin/env python3
"""Проверка этапа 2: IF/THEN, сравнения, GOTO, GOSUB/RETURN, STOP."""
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


def test_direct_if():
    emu = make_emu()
    send_line(emu, "IF 1=1 THEN PRINT 42")
    assert rows(emu)[1] == "42          ", rows(emu)

    emu = make_emu()
    send_line(emu, "IF 1=2 THEN PRINT 42")
    assert rows(emu)[1] == "            ", rows(emu)

    emu = make_emu()
    send_line(emu, "IF 1 THEN PRINT 7")
    assert rows(emu)[1] == "7           ", rows(emu)


def test_comparisons():
    emu = run_program([
        "10 LET A=0",
        "20 IF -5 < 0 THEN LET A=A+1",
        "30 IF 5 > 2 THEN LET A=A+2",
        "40 IF 3 <= 3 THEN LET A=A+4",
        "50 IF 4 >= 5 THEN LET A=A+8",
        "60 IF 7 <> 7 THEN LET A=A+16",
        "70 IF 7 = 7 THEN LET A=A+32",
        "80 PRINT A",
    ])
    assert rows(emu)[1] == "39          ", rows(emu)


def test_if_targets():
    emu = run_program([
        "10 LET A=0",
        "20 IF A=0 THEN 40",
        "30 LET A=1",
        "40 PRINT A",
    ])
    assert rows(emu)[1] == "0           ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 IF A=1 THEN 50",
        "30 LET A=2",
        "40 PRINT A",
        "50 END",
    ])
    assert rows(emu)[1] == "2           ", rows(emu)


def test_goto_loop():
    emu = run_program([
        "10 LET A=3",
        "20 PRINT A",
        "30 LET A=A-1",
        "40 IF A>0 THEN GOTO 20",
        "50 END",
    ])
    assert rows(emu)[1] == "1           ", rows(emu)


def test_gosub_return():
    emu = run_program([
        "10 LET A=0",
        "20 LET B=0",
        "30 GOSUB 100",
        "40 PRINT A,B",
        "50 END",
        "100 LET A=1",
        "110 GOSUB 200",
        "120 RETURN",
        "200 LET B=2",
        "210 RETURN",
    ])
    assert rows(emu)[1] == "1 2         ", rows(emu)

    emu = run_program([
        "10 LET A=1",
        "20 LET B=0",
        "30 IF A=1 THEN GOSUB 100",
        "40 PRINT B",
        "50 END",
        "100 LET B=7",
        "110 RETURN",
    ])
    assert rows(emu)[1] == "7           ", rows(emu)


def test_stop_and_errors():
    emu = run_program([
        "10 PRINT \"A\"",
        "20 STOP",
        "30 PRINT \"B\"",
    ])
    assert rows(emu)[1] == "A           ", rows(emu)

    emu = run_program(["10 RETURN"])
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)

    emu = run_program(["10 GOTO 99"])
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)

    emu = make_emu()
    send_line(emu, "GOTO 10")
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)


def main():
    test_direct_if()
    test_comparisons()
    test_if_targets()
    test_goto_loop()
    test_gosub_return()
    test_stop_and_errors()
    print("этап 2: OK")


if __name__ == "__main__":
    main()
