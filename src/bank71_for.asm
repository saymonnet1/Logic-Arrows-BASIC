.bank 71
f1_var db 0
; Заголовок FOR var = ...; разбор выражения начала — в банке 82.
for_statement:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz f1_error
  ldi a, 29
  ldi b, skip_spaces
  ldi c, f1_after_skip1
  jmp do_call
f1_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f1_have_var
  jmp f1_error
f1_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc f1_var_ok
  jmp f1_error
f1_var_ok:
  st a, f1_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, f1_after_skip2
  jmp do_call
f1_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f1_have_eq
  jmp f1_error
f1_have_eq:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz f1_eq_ok
  jmp f1_error
f1_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, f1_var
  st a, key_char
  ldi a, 82
  ldi b, for_parse_start
  ldi c, f1_done
  jmp do_call
f1_error:
  ldi a, 1
  st a, error
f1_done:
  jmp do_return
