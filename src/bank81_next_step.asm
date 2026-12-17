.bank 81
ns_var db 0
ns_limit db 0,0
ns_step db 0,0
; Увеличить переменную верхнего FOR на шаг и проверить условие.
next_step:
  ld a, key_char
  st a, ns_var
  ld a, expr_tmp
  st a, ns_limit
  ld a, expr_tmp+1
  st a, ns_limit+1
  ld a, expr_acc
  st a, ns_step
  ld a, expr_acc+1
  st a, ns_step+1
  ld a, ns_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, ns_after_get
  jmp do_call
ns_after_get:
  ld a, ns_step
  st a, expr_tmp
  ld a, ns_step+1
  st a, expr_tmp+1
  ldi a, 20
  ldi b, math_add
  ldi c, ns_after_add
  jmp do_call
ns_after_add:
  ld a, ns_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, ns_after_set
  jmp do_call
ns_after_set:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ld a, ns_limit
  st a, expr_acc
  ld a, ns_limit+1
  st a, expr_acc+1
  ldi a, 58
  ldi b, cmp_signed
  ldi c, ns_after_cmp
  jmp do_call
ns_after_cmp:
  ld a, ns_step+1
  test a
  jns ns_positive
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz ns_stop
  jmp ns_continue
ns_positive:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz ns_stop
ns_continue:
  ldi a, 1
  st a, op_char
  jmp do_return
ns_stop:
  clr a
  st a, op_char
  jmp do_return
