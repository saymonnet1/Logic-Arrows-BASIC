.bank 76
f2_var db 0
; Разобрать TO и выражение конца FOR, затем передать в банк 80.
for_parse_end:
  ld a, key_char
  st a, f2_var
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, f2_after_reset
  jmp do_call
f2_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f2_after_end
  jmp do_call
f2_after_end:
  ld a, error
  test a
  jnz f2_done
  ld a, expr_acc
  st a, view_start
  ld a, expr_acc+1
  st a, bank_val
  ld a, f2_var
  st a, key_char
  ldi a, 80
  ldi b, for_parse_step
  ldi c, f2_done
  jmp do_call
f2_done:
  jmp do_return
