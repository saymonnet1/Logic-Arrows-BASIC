.bank 95
sasg_var db 0
; Присвоить строковое выражение переменной A$..Z$.
string_assignment:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  st a, sasg_var
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sasg_after_skip1
  jmp do_call
sasg_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sasg_have_eq
  jmp sasg_error
sasg_have_eq:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz sasg_eq_ok
  jmp sasg_error
sasg_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, sasg_after_expr
  jmp do_call
sasg_after_expr:
  ld a, error
  test a
  jnz sasg_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sasg_after_skip2
  jmp do_call
sasg_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sasg_error
  ld a, sasg_var
  st a, key_char
  ldi a, 86
  ldi b, str_acc_to_var
  ldi c, sasg_done
  jmp do_call
sasg_error:
  ldi a, 1
  st a, error
sasg_done:
  ldi a, 1
  st a, op_char
  jmp do_return
