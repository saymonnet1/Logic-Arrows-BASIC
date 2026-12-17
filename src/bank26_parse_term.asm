.bank 26
; Разобрать терм: множители, умножение и деление.
parse_term:
  ldi a, 25
  ldi b, parse_factor
  ldi c, pt_loop
  jmp do_call
pt_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pt_after_skip
  jmp do_call
pt_after_skip:
  ld a, error
  test a
  jnz pt_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pt_have
  jmp pt_done
pt_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "*"
  cmp a, b
  jz pt_mul
  ldi b, "/"
  cmp a, b
  jz pt_div
  jmp pt_done
pt_mul:
  ldi a, "*"
  st a, op_char
  jmp pt_op_common
pt_div:
  ldi a, "/"
  st a, op_char
pt_op_common:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, push_expr
  ldi c, pt_after_push
  jmp do_call
pt_after_push:
  ldi a, 25
  ldi b, parse_factor
  ldi c, pt_after_rhs
  jmp do_call
pt_after_rhs:
  ldi a, 11
  ldi b, pop_expr
  ldi c, pt_after_pop
  jmp do_call
pt_after_pop:
  ld a, op_char
  ldi b, "*"
  cmp a, b
  jz pt_do_mul
  ldi a, 23
  ldi b, math_div
  ldi c, pt_loop
  jmp do_call
pt_do_mul:
  ldi a, 21
  ldi b, math_mul
  ldi c, pt_loop
  jmp do_call
pt_done:
  jmp do_return
