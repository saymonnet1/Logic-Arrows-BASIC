.bank 42
; Вычислить и напечатать выражение в PRINT.
print_expr_item:
  ldi a, 11
  ldi b, stack_reset
  ldi c, pei_reset
  jmp do_call
pei_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, pei_after
  jmp do_call
pei_after:
  ld a, error
  test a
  jnz pei_done
  ldi a, 33
  ldi b, print_int_out
  ldi c, pei_done
  jmp do_call
pei_done:
  jmp do_return
