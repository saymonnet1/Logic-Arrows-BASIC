.bank 24
dq_rem db 0,0
dq_quot db 0,0
dq_count db 0

; Беззнаковое деление expr_tmp / expr_acc (делитель не равен нулю).
; Восстановительное двоичное деление: (степень:остаток) = (остаток:делимое)
; сдвигается как 32-битное значение, 16 шагов.
div_u16:
  ld a, expr_tmp
  st a, dq_quot
  ld a, expr_tmp+1
  st a, dq_quot+1
  clr a
  st a, dq_rem
  st a, dq_rem+1
  ldi a, 16
  st a, dq_count
dq_loop:
  ; (dq_rem:dq_quot) <<= 1
  ld a, dq_quot
  shl a
  st a, dq_quot
  ld a, dq_quot+1
  rcl a
  st a, dq_quot+1
  ld a, dq_rem
  rcl a
  st a, dq_rem
  ld a, dq_rem+1
  rcl a
  st a, dq_rem+1
  ; if rem >= divisor: rem -= divisor; quotient |= 1
  ld a, dq_rem+1
  ld b, expr_acc+1
  cmp a, b
  jc dq_next
  jnz dq_sub
  ld a, dq_rem
  ld b, expr_acc
  cmp a, b
  jc dq_next
dq_sub:
  ld a, dq_rem
  ld b, expr_acc
  sub a, b
  st a, dq_rem
  ld a, dq_rem+1
  ld b, expr_acc+1
  sbb a, b
  st a, dq_rem+1
  ld a, dq_quot
  ldi b, 1
  or a, b
  st a, dq_quot
dq_next:
  ld a, dq_count
  dec a
  st a, dq_count
  jnz dq_loop
  ld a, dq_quot
  st a, expr_acc
  ld a, dq_quot+1
  st a, expr_acc+1
  ; Остаток остаётся в expr_tmp: им пользуется печать чисел.
  ld a, dq_rem
  st a, expr_tmp
  ld a, dq_rem+1
  st a, expr_tmp+1
  jmp do_return
