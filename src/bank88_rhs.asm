.bank 88
eav_type db 0
eav_var db 0
eav_sub db 0,0
; Вычислить правую часть и записать в скаляр или элемент массива.
eval_assignment_value:
  ld a, view_start
  st a, eav_type
  ld a, key_char
  st a, eav_var
  ld a, cursor_pos
  st a, eav_sub
  ld a, bank_val
  st a, eav_sub+1
  ldi a, 11
  ldi b, stack_reset
  ldi c, eav_after_reset
  jmp do_call
eav_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, eav_after_expr
  jmp do_call
eav_after_expr:
  ld a, error
  test a
  jnz eav_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, eav_after_skip
  jmp do_call
eav_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc eav_error
  ld a, eav_type
  test a
  jnz eav_array
  ld a, eav_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, eav_done
  jmp do_call
eav_array:
  ld a, eav_var
  st a, key_char
  ld a, eav_sub
  st a, expr_tmp
  ld a, eav_sub+1
  st a, expr_tmp+1
  ldi a, 93
  ldi b, array_set
  ldi c, eav_done
  jmp do_call
eav_error:
  ldi a, 1
  st a, error
eav_done:
  jmp do_return

; Присвоить RHS скалярной переменной (key_char — буква).
assign_scalar:
  clr a
  st a, view_start
  st a, cursor_pos
  st a, bank_val
  ldi a, 88
  ldi b, eval_assignment_value
  ldi c, asc88_done
  jmp do_call
asc88_done:
  jmp do_return
