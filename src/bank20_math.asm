.bank 20
; 16-битные целые: expr_acc = expr_tmp + expr_acc.
math_add:
  ld a, expr_tmp
  ld b, expr_acc
  add a, b
  st a, expr_acc
  ld a, expr_tmp+1
  ld b, expr_acc+1
  adc a, b
  st a, expr_acc+1
  jmp do_return

; expr_acc = expr_tmp - expr_acc.
math_sub:
  ld a, expr_tmp
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  ld a, expr_tmp+1
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
  jmp do_return

; expr_acc = -expr_acc.
math_neg:
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
  jmp do_return
