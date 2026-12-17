#!/usr/bin/env python3
"""Проверка этапа 3: INPUT, FOR/NEXT, CLS."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
from test_stage1 import make_emu, rows, send_line, indicator


def send_text(emu, text):
    for key in text.encode("ascii"):
        emu.key_queue.append(key)
    emu.until_idle()


def run_program(lines):
    emu = make_emu()
    for line in lines:
        send_line(emu, line)
    send_line(emu, "RUN")
    assert indicator(emu) == 0
    return emu


def run_program_with_input(lines, input_text):
    emu = make_emu()
    for line in lines:
        send_line(emu, line)
    send_text(emu, "RUN\n" + input_text)
    assert indicator(emu) == 0
    return emu


def test_input():
    emu = make_emu()
    send_text(emu, "INPUT A\n7\nPRINT A\n")
    assert rows(emu)[1] == "7           ", rows(emu)

    emu = run_program_with_input([
        "10 INPUT A,B",
        "20 PRINT A,B",
    ], "3,4\n")
    assert rows(emu)[1] == "3 4         ", rows(emu)

    emu = run_program_with_input([
        "10 LET A=0",
        "20 FOR I=1 TO 2",
        "30 INPUT B",
        "40 LET A=A+B",
        "50 NEXT I",
        "60 PRINT A",
    ], "3\n4\n")
    assert rows(emu)[1] == "7           ", rows(emu)


def test_cls():
    emu = run_program([
        '10 PRINT "AAA"',
        "20 CLS",
        '30 PRINT "BBB"',
    ])
    assert rows(emu)[1] == "BBB         ", rows(emu)

    emu = make_emu()
    send_line(emu, "PRINT 1")
    send_line(emu, "CLS")
    assert rows(emu)[1] == "            ", rows(emu)


def test_for():
    emu = run_program([
        "10 LET A=0",
        "20 FOR I=1 TO 3",
        "30 LET A=A+I",
        "40 NEXT I",
        "50 PRINT A",
    ])
    assert rows(emu)[1] == "6           ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 FOR I=5 TO 1",
        "30 LET A=1",
        "40 NEXT I",
        "50 PRINT A",
    ])
    assert rows(emu)[1] == "0           ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 FOR I=5 TO 1 STEP -1",
        "30 LET A=A+I",
        "40 NEXT I",
        "50 PRINT A",
    ])
    assert rows(emu)[1] == "15          ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 FOR I=1 TO 2",
        "30 FOR J=1 TO 3",
        "40 LET A=A+1",
        "50 NEXT J",
        "60 NEXT I",
        "70 PRINT A",
    ])
    assert rows(emu)[1] == "6           ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 FOR I=1 TO 2",
        "30 FOR J=5 TO 1",
        "40 LET A=A+1",
        "50 NEXT J",
        "60 NEXT I",
        "70 PRINT A",
    ])
    assert rows(emu)[1] == "0           ", rows(emu)

    emu = run_program([
        "10 LET A=0",
        "20 FOR I=1 TO 2",
        "30 FOR J=1 TO 2",
        "40 FOR K=1 TO 2",
        "50 FOR L=1 TO 2",
        "60 LET A=A+1",
        "70 NEXT L",
        "80 NEXT K",
        "90 NEXT J",
        "100 NEXT I",
        "110 PRINT A",
    ])
    assert rows(emu)[1] == "16          ", rows(emu)


def test_errors():
    emu = run_program(["10 FOR I=1 TO 3 STEP 0", "20 NEXT I"])
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)

    emu = run_program(["10 NEXT I"])
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)

    emu = make_emu()
    send_line(emu, "FOR I=1 TO 2")
    assert rows(emu)[1] == "?SYNTAX     ", rows(emu)


def main():
    test_input()
    test_cls()
    test_for()
    test_errors()
    print("этап 3: OK")


if __name__ == "__main__":
    main()
