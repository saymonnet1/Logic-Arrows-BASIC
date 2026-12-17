.bank 30
; Разобрать (выражение). parse_pos указывает на '('.
parse_paren:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 28
  ldi b, parse_expr
  ldi c, pp_after_expr
  jmp do_call
pp_after_expr:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pp_after_skip
  jmp do_call
pp_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pp_have
  jmp pp_error
pp_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jnz pp_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
pp_error:
  ldi a, 1
  st a, error
  jmp do_return
