#!/usr/bin/env python3
"""Проверка этапа 5: строковые переменные, функции и INPUT."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
from test_stage1 import make_emu, rows, send_line, send_key, indicator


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


def test_string_variables():
    emu = run_program(["10 A$=\"HELLO\"", "20 PRINT A$"])
    assert rows(emu)[1].rstrip() == "HELLO", rows(emu)

    emu = run_program(["10 LET B$=\"WORLD\"", "20 PRINT B$"])
    assert rows(emu)[1].rstrip() == "WORLD", rows(emu)

    emu = run_program(["10 PRINT \"A\"+\"B\""])
    assert rows(emu)[1].rstrip() == "AB", rows(emu)

    emu = run_program(["10 A$=\"Hi\"", "20 PRINT A$"])
    assert rows(emu)[1].rstrip() == "Hi", rows(emu)

    emu = run_program(["10 PRINT CHR$(65)+\"B\""])
    assert rows(emu)[1].rstrip() == "AB", rows(emu)

    emu = run_program(["10 A$=LEFT$(\"WORLD\",3)", "20 PRINT A$"])
    assert rows(emu)[1].rstrip() == "WOR", rows(emu)

    emu = run_program(["10 A$=\"1234567890123456\""])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program(["10 PRINT \"12345678901\""])
    assert rows(emu)[1].rstrip() == "12345678901", rows(emu)


def test_string_functions():
    emu = run_program(["10 PRINT CHR$(65)"])
    assert rows(emu)[1].rstrip() == "A", rows(emu)

    emu = run_program(["10 PRINT LEFT$(\"HELLO\",3)"])
    assert rows(emu)[1].rstrip() == "HEL", rows(emu)

    emu = run_program(["10 PRINT LEFT$(\"HELLO\",10)"])
    assert rows(emu)[1].rstrip() == "HELLO", rows(emu)

    emu = run_program(["10 PRINT LEFT$(\"HELLO\",-1)"])
    assert rows(emu)[1].rstrip() == "", rows(emu)

    emu = run_program(["10 PRINT LEFT$(CHR$(65),1)"])
    assert rows(emu)[1].rstrip() == "A", rows(emu)

    emu = run_program(["10 PRINT CHR$(300)"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)


def test_string_input():
    emu = run_program_with_input(
        ["10 INPUT A$", "20 PRINT A$"],
        "Hello\n",
    )
    assert rows(emu)[1].rstrip() == "Hello", rows(emu)

    emu = run_program_with_input(
        ["10 INPUT A$", "20 PRINT A$"],
        "hello world\n",
    )
    assert rows(emu)[1].rstrip() == "hello world", rows(emu)

    emu = run_program_with_input(
        ["10 INPUT A$", "20 PRINT A$"],
        "Hello,World\n",
    )
    assert rows(emu)[1].rstrip() == "Hello,World", rows(emu)

    emu = run_program_with_input(
        ["10 INPUT A$", "20 PRINT A$"],
        "\n",
    )
    assert rows(emu)[1].rstrip() == "", rows(emu)

    emu = make_emu()
    send_text(emu, "INPUT A$\nWorld\nPRINT A$\n")
    assert rows(emu)[1].rstrip() == "World", rows(emu)

    emu = run_program(["10 INPUT A,B$"])
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)

    emu = run_program_with_input(
        ["10 INPUT A$", "20 PRINT A$"],
        "1234567890123456\n",
    )
    assert rows(emu)[1].rstrip() == "?SYNTAX", rows(emu)


def test_new_clears_strings():
    emu = make_emu()
    send_line(emu, "A$=\"X\"")
    send_line(emu, "PRINT A$")
    assert rows(emu)[1].rstrip() == "X", rows(emu)
    send_line(emu, "NEW")
    send_line(emu, "PRINT A$")
    assert rows(emu)[1].rstrip() == "", rows(emu)


def main():
    test_string_variables()
    test_string_functions()
    test_string_input()
    test_new_clears_strings()
    print("этап 5: OK")


if __name__ == "__main__":
    main()
