.bank 98
al_var db 0
; Разобрать A(i)= после уже прочитанной буквы и '('.
parse_array_lvalue:
  ld a, key_char
  st a, al_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, al_after_reset
  jmp do_call
al_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, al_after_index
  jmp do_call
al_after_index:
  ld a, error
  test a
  jnz al_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc al_index_have
  jmp al_error
al_index_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz al_index_ok
  jmp al_error
al_index_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, al_after_index_skip2
  jmp do_call
al_after_index_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc al_eq_have
  jmp al_error
al_eq_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz al_eq_ok
  jmp al_error
al_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, al_var
  st a, key_char
  ldi a, 1
  st a, view_start
  ld a, expr_acc
  st a, cursor_pos
  ld a, expr_acc+1
  st a, bank_val
  ldi a, 88
  ldi b, eval_assignment_value
  ldi c, al_done
  jmp do_call
al_error:
  ldi a, 1
  st a, error
al_done:
  jmp do_return
