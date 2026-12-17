.bank 105
rta_var db 0
; Разобрать READ A(i) и передать цель в банк 109.
parse_read_array:
  ld a, key_char
  st a, rta_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, rta_after_reset
  jmp do_call
rta_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, rta_after_index
  jmp do_call
rta_after_index:
  ld a, error
  test a
  jnz rta_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rta_index_have
  jmp rta_error
rta_index_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz rta_index_ok
  jmp rta_error
rta_index_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rta_after_target
  jmp do_call
rta_after_target:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rta_error
  ld a, rta_var
  st a, key_char
  ldi a, 1
  st a, view_start
  ld a, expr_acc
  st a, cursor_pos
  ld a, expr_acc+1
  st a, bank_val
  ldi a, 109
  ldi b, read_value_assign
  ldi c, rta_done
  jmp do_call
rta_error:
  ldi a, 1
  st a, error
rta_done:
  jmp do_return
