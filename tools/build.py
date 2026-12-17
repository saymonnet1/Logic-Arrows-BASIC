#!/usr/bin/env python3
"""Собрать basic.asm из модулей в src/."""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
MODULES = [
    "common.asm",
    "main.asm",
    "screen.asm",
    "handle_key.asm",
    "strings.asm",
    "insert.asm",
    "delete.asm",
    "view.asm",
    "input.asm",
]

def main():
    parts = [
        "; Интерпретатор BASIC для Chubrik v2 (32 КБ), терминал 12×4\n",
        ".set_terminal_w 12\n",
        ".set_terminal_h 4\n",
    ]
    for name in MODULES:
        with open(os.path.join(SRC, name), "r", encoding="utf-8") as f:
            parts.append(f.read())
    text = "\n".join(parts)
    out = os.path.join(ROOT, "basic.asm")
    with open(out, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"записано {out} ({len(text)} байт)")

if __name__ == "__main__":
    main()
