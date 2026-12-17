.bank 24
dq_quot db 0,0

; Беззнаковое деление expr_tmp / expr_acc (делитель не равен нулю).
div_u16:
  clr a
  st a, dq_quot
  st a, dq_quot+1
dq_loop:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  cmp a, b
  jc dq_done
  jnz dq_sub
  ld a, expr_tmp
  ld b, expr_acc
  cmp a, b
  jc dq_done
dq_sub:
  ld a, expr_tmp
  ld b, expr_acc
  sub a, b
  st a, expr_tmp
  ld a, expr_tmp+1
  ld b, expr_acc+1
  sbb a, b
  st a, expr_tmp+1
  ld a, dq_quot
  ldi b, 1
  add a, b
  st a, dq_quot
  ld a, dq_quot+1
  ldi b, 0
  adc a, b
  st a, dq_quot+1
  jmp dq_loop
dq_done:
  ld a, dq_quot
  st a, expr_acc
  ld a, dq_quot+1
  st a, expr_acc+1
  jmp do_return
