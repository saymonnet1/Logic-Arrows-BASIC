.bank 23
md_sign db 0

; expr_acc = expr_tmp / expr_acc (знаковое целое, усечение к нулю).
math_div:
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jnz md_nonzero
  ldi a, 2
  st a, error
  clr a
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return
md_nonzero:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  st a, md_sign
  ; |expr_tmp|
  ld a, expr_tmp+1
  test a
  jns md_tmp_pos
  clr a
  ld b, expr_tmp
  sub a, b
  st a, expr_tmp
  clr a
  ld b, expr_tmp+1
  sbb a, b
  st a, expr_tmp+1
md_tmp_pos:
  ; |expr_acc|
  ld a, expr_acc+1
  test a
  jns md_acc_pos
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
md_acc_pos:
  ldi a, 24
  ldi b, div_u16
  ldi c, md_after
  jmp do_call
md_after:
  ld a, md_sign
  test a
  jz md_done
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
md_done:
  jmp do_return
