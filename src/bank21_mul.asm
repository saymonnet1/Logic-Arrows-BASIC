.bank 21
mm_sign db 0

; expr_acc = expr_tmp * expr_acc (знаковая 16-битная, младшие 16 бит).
math_mul:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  st a, mm_sign
  ; |expr_tmp|
  ld a, expr_tmp+1
  test a
  jns mm_tmp_pos
  clr a
  ld b, expr_tmp
  sub a, b
  st a, expr_tmp
  clr a
  ld b, expr_tmp+1
  sbb a, b
  st a, expr_tmp+1
mm_tmp_pos:
  ; |expr_acc|
  ld a, expr_acc+1
  test a
  jns mm_acc_pos
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
mm_acc_pos:
  ldi a, 22
  ldi b, mul_u16
  ldi c, mm_after
  jmp do_call
mm_after:
  ld a, mm_sign
  test a
  jz mm_done
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
mm_done:
  jmp do_return
