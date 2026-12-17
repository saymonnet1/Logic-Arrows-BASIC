.bank 104
; Разобрать аргумент функции и закрывающую скобку.
func_argument:
  ldi a, 28
  ldi b, parse_expr
  ldi c, fa_after_expr
  jmp do_call
fa_after_expr:
  ld a, error
  test a
  jnz fa_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc fa_have
  jmp fa_error
fa_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jnz fa_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
fa_error:
  ldi a, 1
  st a, error
fa_done:
  jmp do_return

; Встроенные функции: ABS, INT, SGN.
fn_abs:
  ld a, expr_acc+1
  test a
  jns fn_abs_done
  ldi a, 20
  ldi b, math_neg
  ldi c, fn_abs_done
  jmp do_call
fn_abs_done:
  jmp do_return
fn_int:
  jmp do_return
fn_sgn:
  ld a, expr_acc+1
  test a
  jns fn_sgn_nonneg
  ldi a, 0xFF
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return
fn_sgn_nonneg:
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jz fn_sgn_zero
  ldi a, 1
  st a, expr_acc
  clr a
  st a, expr_acc+1
  jmp do_return
fn_sgn_zero:
  clr a
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return
