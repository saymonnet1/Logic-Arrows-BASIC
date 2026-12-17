.bank 82
f4_var db 0
; Разобрать начальное выражение FOR и присвоить его переменной.
for_parse_start:
  ld a, key_char
  st a, f4_var
  ldi a, 11
  ldi b, stack_reset
  ldi c, f4_after_reset
  jmp do_call
f4_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f4_after_start
  jmp do_call
f4_after_start:
  ld a, error
  test a
  jnz f4_done
  ld a, f4_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, f4_after_set
  jmp do_call
f4_after_set:
  ld a, f4_var
  st a, key_char
  ldi a, 76
  ldi b, for_parse_end
  ldi c, f4_done
  jmp do_call
f4_done:
  jmp do_return
