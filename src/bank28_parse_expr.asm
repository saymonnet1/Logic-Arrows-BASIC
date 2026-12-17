.bank 28
; Разобрать выражение: термы, сложение и вычитание.
parse_expr:
  ldi a, 26
  ldi b, parse_term
  ldi c, px_loop
  jmp do_call
px_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, px_after_skip
  jmp do_call
px_after_skip:
  ld a, error
  test a
  jnz px_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc px_have
  jmp px_done
px_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "+"
  cmp a, b
  jz px_plus
  ldi b, "-"
  cmp a, b
  jz px_minus
  jmp px_done
px_plus:
  ldi a, "+"
  st a, op_char
  jmp px_op_common
px_minus:
  ldi a, "-"
  st a, op_char
px_op_common:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, push_expr
  ldi c, px_after_push
  jmp do_call
px_after_push:
  ldi a, 26
  ldi b, parse_term
  ldi c, px_after_rhs
  jmp do_call
px_after_rhs:
  ldi a, 11
  ldi b, pop_expr
  ldi c, px_after_pop
  jmp do_call
px_after_pop:
  ld a, op_char
  ldi b, "+"
  cmp a, b
  jz px_do_add
  ldi a, 20
  ldi b, math_sub
  ldi c, px_loop
  jmp do_call
px_do_add:
  ldi a, 20
  ldi b, math_add
  ldi c, px_loop
  jmp do_call
px_done:
  jmp do_return
