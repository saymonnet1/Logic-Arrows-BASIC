#!/usr/bin/env python3
"""Проверка этапа 0: экран 12×4, строка ввода, прокрутка и курсор."""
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

    def until_idle(self, limit=200000):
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


def send(emu, keys):
    for key in keys:
        emu.key_queue.append(key)
        emu.until_idle()


def main():
    emu = make_emu()
    assert rows(emu) == [
        "OK F=16256  ",
        "HELLO       ",
        "            ",
        "            ",
    ], rows(emu)
    assert emu.console_index == 0

    send(emu, b"ABC")
    assert rows(emu)[3] == "ABC         "
    assert emu.console_index == 3

    send(emu, [0x11, 0x08, ord("X")])
    assert rows(emu)[3] == "AXC         "
    assert emu.console_index == 2

    send(emu, [0x0A])
    assert rows(emu)[3] == "            "
    assert emu.console_index == 0

    send(emu, [ord("A") + i for i in range(15)])
    assert rows(emu)[3] == "EFGHIJKLMNO "
    assert emu.console_index == 11

    print("этап 0: OK")


if __name__ == "__main__":
    main()
