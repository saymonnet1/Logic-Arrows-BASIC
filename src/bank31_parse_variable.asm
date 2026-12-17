.bank 31
; Разобрать переменную A..Z. parse_pos указывает на букву.
parse_variable:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "a"
  cmp a, b
  jc pv_upper
  ldi b, 0x20
  sub a, b
pv_upper:
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc pv_ok
  jmp pv_error
pv_ok:
  st a, bank_addr
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 10
  ldi b, get_var
  ldi c, pv_after
  jmp do_call
pv_after:
  jmp do_return
pv_error:
  ldi a, 1
  st a, error
  jmp do_return
