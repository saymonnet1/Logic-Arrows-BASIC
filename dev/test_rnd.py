#!/usr/bin/env python3
"""Проверка RND: диапазон, изменение, отсутствие аргументов."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
from test_stage1 import make_emu, rows, send_line


def rnd_value(emu):
    value = int(rows(emu)[1].strip())
    assert 1 <= value <= 32762, value
    return value


def test_rnd_print_and_variation():
    emu = make_emu()
    values = []
    for _ in range(20):
        send_line(emu, "PRINT RND")
        values.append(rnd_value(emu))
    assert len(set(values)) > 1, values


def test_rnd_assignment_and_expression():
    emu = make_emu()
    send_line(emu, "A=RND")
    send_line(emu, "PRINT A")
    rnd_value(emu)

    emu = make_emu()
    send_line(emu, "PRINT RND+1")
    value = int(rows(emu)[1].strip())
    assert 2 <= value <= 32763, value


def test_rnd_no_arguments():
    emu = make_emu()
    send_line(emu, "A=RND(1)")
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)


def test_rnd_does_not_break_r_variable():
    emu = make_emu()
    send_line(emu, "R=5")
    send_line(emu, "PRINT R")
    assert rows(emu)[1].rstrip() == "5", rows(emu)


def test_rnd_in_loop():
    emu = make_emu()
    for line in [
        "10 A=0",
        "20 FOR I=1 TO 20",
        "30 A=RND",
        "40 NEXT I",
        "50 PRINT A",
    ]:
        send_line(emu, line)
    send_line(emu, "RUN")
    rnd_value(emu)


def main():
    test_rnd_print_and_variation()
    test_rnd_assignment_and_expression()
    test_rnd_no_arguments()
    test_rnd_does_not_break_r_variable()
    test_rnd_in_loop()
    print("RND: OK")


if __name__ == "__main__":
    main()
