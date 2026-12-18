#!/usr/bin/env python3
"""Проверка этапа 1: выражения, переменные, PRINT, программа и индикатор."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
import headless_test


class IdleStop(Exception):
    pass


class IdleEmu(headless_test.HarnessEmulator):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.idle_pending = False

    def read(self, address):
        if self.idle_pending:
            raise IdleStop()
        if self.version == 1 and address == 0x3E and not self.key_queue:
            self.idle_pending = True
        return super().read(address)

    def until_idle(self, limit=2000):
        self.idle_pending = False
        for _ in range(limit):
            try:
                self.update([], 1)
            except IdleStop:
                return
        raise RuntimeError("интерпретатор не вернулся в ожидание клавиши")


def rows(emu):
    result = []
    for row in emu.console:
        text = ""
        for cell in row:
            index = headless_test.glyph_index(emu, cell)
            text += " " if index == 0 else (chr(index) if index is not None else "?")
        result.append(text)
    return result


def make_emu():
    emu = IdleEmu(version=1)
    emu.filename = os.path.join(ROOT, "basic.asm")
    emu.load()
    emu.pause = False
    emu.speed = 50000
    emu.until_idle()
    return emu


def send_key(emu, key):
    emu.key_queue.append(key)
    emu.until_idle()


def send_line(emu, text):
    for key in text.encode("ascii"):
        emu.key_queue.append(key)
    emu.key_queue.append(0x0A)
    emu.until_idle()


def indicator(emu):
    return emu.indicator_b1 + emu.indicator_b2 * 256


def test_boot_and_editor():
    emu = make_emu()
    assert rows(emu) == [
        "OK F=15744  ",
        "            ",
        "            ",
        "            ",
    ], rows(emu)
    assert indicator(emu) == 0
    assert emu.console_index == 0

    for key in b"ABC":
        send_key(emu, key)
    assert rows(emu)[3] == "ABC         "
    assert emu.console_index == 3

    for key in [0x11, 0x08, ord("X")]:
        send_key(emu, key)
    assert rows(emu)[3] == "AXC         "
    assert emu.console_index == 2
    assert indicator(emu) == 0


def test_case_auto_uppercase():
    emu = make_emu()
    for key in b"print 12":
        send_key(emu, key)
    assert rows(emu)[3].rstrip() == "PRINT 12", rows(emu)
    send_key(emu, 0x0A)
    assert rows(emu)[1].rstrip() == "12", rows(emu)

    emu = make_emu()
    for key in b'print "Hi"':
        send_key(emu, key)
    assert rows(emu)[3].rstrip() == 'PRINT "Hi"', rows(emu)
    send_key(emu, 0x0A)
    assert rows(emu)[1].rstrip() == "Hi", rows(emu)


def test_direct_commands():
    emu = make_emu()
    send_line(emu, "PRINT 2+2")
    assert rows(emu)[1] == "4           "

    send_line(emu, "LET A=5")
    assert rows(emu)[1] == "4           "
    send_line(emu, "PRINT A*3+1")
    assert rows(emu)[1] == "16          "

    send_line(emu, 'PRINT "Hi";"!"')
    assert rows(emu)[1] == "Hi!         "
    assert rows(emu)[3] == "            "


def test_program_and_list():
    emu = make_emu()
    send_line(emu, "10 LET A=1")
    assert rows(emu)[0] == "OK F=15616  "
    send_line(emu, "20 PRINT A")
    assert rows(emu)[0] == "OK F=15488  "

    send_line(emu, "RUN")
    assert rows(emu)[1] == "1           "
    assert indicator(emu) == 0

    send_line(emu, "LIST")
    assert rows(emu)[1] == "10 LET A=1  "
    assert rows(emu)[2] == "20 PRINT A  "

    send_line(emu, "10")
    assert rows(emu)[0] == "OK F=15616  "
    send_line(emu, "LIST")
    assert rows(emu)[1] == "20 PRINT A  "
    assert rows(emu)[2] == "            "

    send_line(emu, "NEW")
    assert rows(emu)[0] == "OK F=15744  "
    assert rows(emu)[1] == "            "
    send_line(emu, "PRINT A")
    assert rows(emu)[1] == "0           "


def test_errors():
    emu = make_emu()
    send_line(emu, "PRINT 1/0")
    assert rows(emu)[1] == "?DIV/0      "
    send_line(emu, "PRINT A+")
    assert rows(emu)[1] == "?SYNTAX     "
    assert indicator(emu) == 0



def test_form_feed_cursor():
    emu = make_emu()
    send_line(emu, 'PRINT "HELLO";')
    assert rows(emu)[0] == "OK F=15744  ", rows(emu)
    assert rows(emu)[1] == "HELLO       ", rows(emu)


def test_line_indicator():
    emu = headless_test.HarnessEmulator(version=1)
    emu.filename = os.path.join(ROOT, "basic.asm")
    emu.load()
    # Достаточно длинный цикл, чтобы индикатор успел показать номер строки.
    emu.key_text("10 A=0\n20 A=A+1\n30 IF A<300 THEN 20\n40 PRINT 2\nRUN\n")
    emu.pause = False
    emu.speed = 50000
    seen_line = False
    for _ in range(500):
        emu.update([], 1)
        if indicator(emu) != 0:
            seen_line = True
        if emu.waiting_for_key and not emu.key_queue:
            break
    assert seen_line, "индикатор не показал номер выполняемой строки"
    assert indicator(emu) == 0
    assert emu.waiting_for_key


def main():
    test_boot_and_editor()
    test_case_auto_uppercase()
    test_direct_commands()
    test_program_and_list()
    test_errors()
    test_form_feed_cursor()
    test_line_indicator()
    print("этап 1: OK")


if __name__ == "__main__":
    main()
