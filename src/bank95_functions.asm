.bank 95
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
