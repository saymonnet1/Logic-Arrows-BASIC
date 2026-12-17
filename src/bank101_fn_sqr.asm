.bank 101
sq_n db 0,0
sq_odd db 0,0
sq_res db 0
; Целая часть квадратного корня (для неотрицательных чисел).
fn_sqr:
  ld a, expr_acc+1
  test a
  jns sq_positive
  ldi a, 1
  st a, error
  jmp do_return
sq_positive:
  ld a, expr_acc
  st a, sq_n
  ld a, expr_acc+1
  st a, sq_n+1
  clr a
  st a, sq_res
  ldi a, 1
  st a, sq_odd
  clr a
  st a, sq_odd+1
sq_loop:
  ld a, sq_n+1
  ld b, sq_odd+1
  cmp a, b
  jc sq_done
  jnz sq_sub
  ld a, sq_n
  ld b, sq_odd
  cmp a, b
  jc sq_done
sq_sub:
  ld a, sq_n
  ld b, sq_odd
  sub a, b
  st a, sq_n
  ld a, sq_n+1
  ld b, sq_odd+1
  sbb a, b
  st a, sq_n+1
  ld a, sq_odd
  ldi b, 2
  add a, b
  st a, sq_odd
  ld a, sq_odd+1
  ldi b, 0
  adc a, b
  st a, sq_odd+1
  ld a, sq_res
  inc a
  st a, sq_res
  jmp sq_loop
sq_done:
  ld a, sq_res
  st a, expr_acc
  clr a
  st a, expr_acc+1
  jmp do_return
