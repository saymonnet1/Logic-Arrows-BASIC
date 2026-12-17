.bank 22
mu_res db 0,0
mu_count db 0

; Беззнаковое умножение expr_tmp * expr_acc, младшие 16 бит в expr_acc.
mul_u16:
  clr a
  st a, mu_res
  st a, mu_res+1
  ldi a, 16
  st a, mu_count
mu_loop:
  ld a, expr_acc
  ldi b, 1
  and a, b
  test a
  jz mu_no_add
  ld a, mu_res
  ld b, expr_tmp
  add a, b
  st a, mu_res
  ld a, mu_res+1
  ld b, expr_tmp+1
  adc a, b
  st a, mu_res+1
mu_no_add:
  ld a, expr_tmp
  shl a
  st a, expr_tmp
  ld a, expr_tmp+1
  rcl a
  st a, expr_tmp+1
  ld a, expr_acc+1
  shr a
  st a, expr_acc+1
  ld a, expr_acc
  rcr a
  st a, expr_acc
  ld a, mu_count
  dec a
  st a, mu_count
  jnz mu_loop
  ld a, mu_res
  st a, expr_acc
  ld a, mu_res+1
  st a, expr_acc+1
  jmp do_return
