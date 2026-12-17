.bank 50
ea_var db 0

; Вычислить правую часть (parse_pos после '='), записать в переменную key_char.
eval_assignment:
  ld a, key_char
  st a, ea_var
  ldi a, 11
  ldi b, stack_reset
  ldi c, ea_after_reset
  jmp do_call
ea_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, ea_after_expr
  jmp do_call
ea_after_expr:
  ld a, error
  test a
  jnz ea_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ea_after_skip
  jmp do_call
ea_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ea_error
  ld a, ea_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, ea_done
  jmp do_call
ea_error:
  ldi a, 1
  st a, error
ea_done:
  jmp do_return
