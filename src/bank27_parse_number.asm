.bank 27
pn_value db 0

parse_number:
  clr a
  st a, expr_acc
  st a, expr_acc+1
pn_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pn_have
  jmp do_return
pn_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  st a, pn_value
  ldi b, 10
  cmp a, b
  jc pn_digit
  jmp do_return
pn_digit:
  ldi a, 10
  st a, expr_tmp
  clr a
  st a, expr_tmp+1
  ldi a, 21
  ldi b, math_mul
  ldi c, pn_after_mul
  jmp do_call
pn_after_mul:
  ld a, expr_acc
  ld b, pn_value
  add a, b
  st a, expr_acc
  ld a, expr_acc+1
  ldi b, 0
  adc a, b
  st a, expr_acc+1
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pn_loop
