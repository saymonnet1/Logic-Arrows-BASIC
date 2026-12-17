#!/usr/bin/env python3
"""Замер скорости интерпретатора по счётчику инструкций эмулятора."""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
BASE = os.environ.get("CHUBRIK_EMU_BASE") or os.path.dirname(ROOT)
sys.path.insert(0, BASE)
sys.path.insert(0, HERE)
from test_stage1 import IdleEmu, send_line


def load_emu(asm):
    emu = IdleEmu(version=1)
    emu.filename = asm
    emu.load()
    emu.pause = False
    emu.speed = 50000
    emu.until_idle()
    return emu


def run_program(asm, lines):
    emu = load_emu(asm)
    for line in lines:
        send_line(emu, line)
    before = emu.opers_count
    send_line(emu, "RUN")
    return emu.opers_count - before


def programs(n):
    return {
        "empty": [
            f"10 FOR I=1 TO {n}",
            "20 NEXT I",
            "30 END",
        ],
        "add": [
            "10 S=0",
            f"20 FOR I=1 TO {n}",
            "30 S=S+I",
            "40 NEXT I",
            "50 PRINT S",
            "60 END",
        ],
        "mul": [
            "10 S=1",
            f"20 FOR I=1 TO {n}",
            "30 S=S*3",
            "40 NEXT I",
            "50 PRINT S",
            "60 END",
        ],
        "div": [
            "10 A=30000",
            "20 B=7",
            "30 S=0",
            f"40 FOR I=1 TO {n}",
            "50 S=S+A/B",
            "60 NEXT I",
            "70 PRINT S",
            "80 END",
        ],
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("asm", nargs="?", default=os.path.join(ROOT, "basic.asm"))
    parser.add_argument("--n", type=int, default=10)
    args = parser.parse_args()
    if args.n < 2:
        raise SystemExit("--n должно быть не меньше 2")
    print(f"Файл: {args.asm}")
    print(f"{'программа':12s} {'n=1':>9s} {'n=' + str(args.n):>9s} {'на итерацию':>12s}")
    for name, lines in programs(args.n).items():
        t1 = run_program(args.asm, programs(1)[name])
        tn = run_program(args.asm, lines)
        slope = (tn - t1) / (args.n - 1)
        print(f"{name:12s} {t1:9d} {tn:9d} {slope:12.1f}")
    demo = [
        "10 S=0",
        "20 FOR I=1 TO 200",
        "30 S=S+I",
        "40 NEXT I",
        "50 PRINT S",
        "60 END",
    ]
    total = run_program(args.asm, demo)
    print(f"Демо: сумма 1..200, инструкций {total}")


if __name__ == "__main__":
    main()
