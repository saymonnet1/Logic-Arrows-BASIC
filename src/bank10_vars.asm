.bank 10
; 26 переменных A..Z, каждая по два байта (младший, старший).
vars db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; Получить значение переменной: index в common bank_addr -> expr_acc.
get_var:
  ld a, bank_addr
  shl a
  ldi b, vars
  add b, a
  ld a, b
  st a, expr_acc
  inc b
  ld a, b
  st a, expr_acc+1
  jmp do_return

; Записать expr_acc в переменную с индексом bank_addr.
set_var:
  ld a, bank_addr
  shl a
  ldi b, vars
  add b, a
  ld a, expr_acc
  st a, b
  inc b
  ld a, expr_acc+1
  st a, b
  jmp do_return

; Очистить все переменные.
clear_vars:
  ldi b, vars
  ldi c, 52
  clr a
cv_loop:
  st a, b
  inc b
  dec c
  jnz cv_loop
  jmp do_return
