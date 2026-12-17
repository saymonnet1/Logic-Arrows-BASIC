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
    "bank9_output.asm",
    "bank10_vars.asm",
    "bank11_stack.asm",
    "bank12_screen.asm",
    "bank13_program.asm",
    "bank14_helpers.asm",
    "bank15_program_search.asm",
    "bank16_program_clear.asm",
    "bank17_program_load.asm",
    "bank18_program_store.asm",
    "bank19_program_delete.asm",
    "bank20_math.asm",
    "bank21_mul.asm",
    "bank22_mul_core.asm",
    "bank23_div.asm",
    "bank24_div_core.asm",
    "bank25_parse_factor.asm",
    "bank26_parse_term.asm",
    "bank27_parse_number.asm",
    "bank28_parse_expr.asm",
    "bank29_spaces.asm",
    "bank30_paren.asm",
    "bank31_parse_variable.asm",
    "bank32_print.asm",
    "bank33_print_signed.asm",
    "bank34_normalize.asm",
    "bank35_error.asm",
    "bank36_submit.asm",
    "bank37_execute.asm",
    "bank38_runner.asm",
    "bank39_program_line.asm",
    "bank40_print.asm",
    "bank41_print_string.asm",
    "bank42_print_expr.asm",
    "bank43_program_commit.asm",
    "bank44_list.asm",
    "bank45_new.asm",
    "bank46_prefix.asm",
    "bank47_run_one.asm",
    "bank48_for_stack.asm",
    "bank49_print_loop.asm",
    "bank50_assignment.asm",
    "bank51_dispatch_l.asm",
    "bank52_dispatch_r.asm",
    "bank53_let.asm",
    "bank54_gosub.asm",
    "bank55_if_compare.asm",
    "bank56_if_operator.asm",
    "bank57_if_finish.asm",
    "bank58_compare.asm",
    "bank59_target.asm",
    "bank60_dispatch.asm",
    "bank61_commands.asm",
    "bank62_g.asm",
    "bank63_if.asm",
    "bank64_if_then.asm",
    "bank65_gosub.asm",
    "bank66_if_tail.asm",
    "bank67_input.asm",
    "bank68_input_read.asm",
    "bank69_input_value.asm",
    "bank70_input_values.asm",
    "bank71_for.asm",
    "bank72_cls.asm",
    "bank73_input_data.asm",
    "bank74_input_target.asm",
    "bank75_input_value_loop.asm",
    "bank76_for_end.asm",
    "bank77_next.asm",
    "bank78_for_setup.asm",
    "bank79_find_next.asm",
    "bank80_for_step.asm",
    "bank81_next_step.asm",
    "bank82_for_start.asm",
    "bank83_for_decide.asm",
    "bank84_for_pop.asm",
    "bank85_for_class.asm",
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
