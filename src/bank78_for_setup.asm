.bank 78
gsu_var db 0
gsu_limit db 0,0
gsu_step db 0,0
; Проверить начальное условие FOR и либо завести цикл, либо перейти к NEXT.
for_setup:
  ld a, key_char
  st a, gsu_var
  ld a, expr_tmp
  st a, gsu_limit
  ld a, expr_tmp+1
  st a, gsu_limit+1
  ld a, expr_acc
  st a, gsu_step
  ld a, expr_acc+1
  st a, gsu_step+1
  ld a, gsu_step
  ld b, gsu_step+1
  or a, b
  test a
  jz gsu_error
  ld a, gsu_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, gsu_after_get
  jmp do_call
gsu_after_get:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ld a, gsu_limit
  st a, expr_acc
  ld a, gsu_limit+1
  st a, expr_acc+1
  ldi a, 58
  ldi b, cmp_signed
  ldi c, gsu_after_cmp
  jmp do_call
gsu_after_cmp:
  ld a, gsu_var
  st a, key_char
  ld a, gsu_limit
  st a, expr_tmp
  ld a, gsu_limit+1
  st a, expr_tmp+1
  ld a, gsu_step
  st a, expr_acc
  ld a, gsu_step+1
  st a, expr_acc+1
  ldi a, 83
  ldi b, for_decide
  ldi c, gsu_done
  jmp do_call
gsu_error:
  ldi a, 1
  st a, error
gsu_done:
  jmp do_return
