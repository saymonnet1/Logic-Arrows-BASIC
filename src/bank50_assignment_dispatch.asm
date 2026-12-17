.bank 50
ta_mode db 0
; Выбрать строковое или числовое присваивание.
try_assignment_all:
  clr a
  st a, ta_mode
  jmp ta_common
let_assignment_all:
  ldi a, 1
  st a, ta_mode
ta_common:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc ta_not_string
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc ta_not_string
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jnz ta_not_string
  ldi a, 95
  ldi b, string_assignment
  ldi c, ta_done
  jmp do_call
ta_not_string:
  ld a, ta_mode
  test a
  jnz ta_let
  ldi a, 87
  ldi b, try_assignment
  ldi c, ta_done
  jmp do_call
ta_let:
  ldi a, 87
  ldi b, let_assignment
  ldi c, ta_done
  jmp do_call
ta_done:
  jmp do_return

; Ввод строки для INPUT A$: op_char = индекс переменной.
string_input:
  ldi a, 68
  ldi b, read_string_line
  ldi c, si_after_read
  jmp do_call
si_after_read:
  ld a, line_len
  ldi b, line_buf
  add b, a
  inc a
  st a, line_len
  ldi a, 34
  st a, b
  clr a
  st a, parse_pos
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, si_after_expr
  jmp do_call
si_after_expr:
  ldi a, 41
  ldi b, string_input_store
  ldi c, si_done
  jmp do_call
si_done:
  jmp do_return
