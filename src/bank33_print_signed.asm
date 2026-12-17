.bank 33
; Знаковое число expr_acc -> буфер вывода.
print_int_out:
  ld a, expr_acc+1
  test a
  jns pi_pos
  ldi a, "-"
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pi_after_minus
  jmp do_call
pi_after_minus:
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
pi_pos:
  ldi a, 32
  ldi b, print_uint_out
  ldi c, pi_done
  jmp do_call
pi_done:
  jmp do_return
