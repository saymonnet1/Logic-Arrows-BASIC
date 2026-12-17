.bank 87
la_var db 0
la_require db 0
; Проверить/разобрать левую часть присваивания. op_char=1, если это было присваивание.
try_assignment:
  clr a
  st a, la_require
  jmp la_common
; Разобрать lvalue после LET (присваивание обязательно).
let_assignment:
  ldi a, 1
  st a, la_require
la_common:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc la_bad
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc la_var_ok
  jmp la_bad
la_var_ok:
  st a, la_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, la_after_skip
  jmp do_call
la_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc la_bad
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz la_scalar
  ldi b, "("
  cmp a, b
  jz la_array
  jmp la_bad
la_scalar:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, la_var
  st a, key_char
  ldi a, 103
  ldi b, assign_scalar
  ldi c, la_after_eval
  jmp do_call
la_array:
  ld a, la_var
  st a, key_char
  ldi a, 98
  ldi b, parse_array_lvalue
  ldi c, la_after_array
  jmp do_call
la_after_eval:
la_after_array:
  ldi a, 1
  st a, op_char
  jmp do_return
la_bad:
  ld a, la_require
  test a
  jnz la_error
  clr a
  st a, op_char
  jmp do_return
la_error:
  ldi a, 1
  st a, error
  st a, op_char
  jmp do_return
