#!/usr/bin/env python3
"""Собрать basic_online.asm для онлайн-компилятора Chubrik."""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "basic.asm")
OUT = os.path.join(ROOT, "basic_online.asm")
BANK_RE = re.compile(r"^\s*\.bank\s+(\d+)\b")
UNSUPPORTED_RE = re.compile(r"^\s*\.(set_terminal_w|set_terminal_h|set_speed)\b")

def main():
    with open(SRC, "r", encoding="utf-8") as f:
        source = f.read()
    out_lines = [
        "; Интерпретатор BASIC для Chubrik v2: вариант для онлайн-компилятора",
        "; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB",
    ]
    prev_bank = 0
    for line in source.splitlines():
        match = BANK_RE.match(line)
        if match:
            bank = int(match.group(1))
            if bank < prev_bank:
                raise ValueError(f"banks are not in ascending order: {prev_bank} -> {bank}")
            for gap in range(prev_bank + 1, bank):
                out_lines.append(f".bank BASIC_BANK_{gap}")
                out_lines.append("BASIC_DUMMY_" + str(gap) + " db " + ",".join(["0"] * 128))
            out_lines.append(f".bank BASIC_BANK_{bank}")
            prev_bank = bank
            continue
        if UNSUPPORTED_RE.match(line):
            continue
        out_lines.append(line)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(out_lines) + "\n")
    print(f"записано {OUT} ({len(out_lines)} строк, последний банк {prev_bank})")

if __name__ == "__main__":
    main()
