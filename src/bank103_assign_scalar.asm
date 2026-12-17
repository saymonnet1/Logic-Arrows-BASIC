.bank 103
; Присвоить RHS скалярной переменной (key_char — буква).
assign_scalar:
  clr a
  st a, view_start
  st a, cursor_pos
  st a, bank_val
  ldi a, 88
  ldi b, eval_assignment_value
  ldi c, asc_done
  jmp do_call
asc_done:
  jmp do_return
