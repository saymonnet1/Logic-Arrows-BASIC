.bank 108
rt_var db 0
; READ <переменная> или READ <элемент массива>.
read_statement:
  ldi a, 11
  ldi b, stack_reset
  ldi c, rt_after_reset
  jmp do_call
rt_after_reset:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rt_after_skip1
  jmp do_call
rt_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rt_have_var
  jmp rt_error
rt_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc rt_var_ok
  jmp rt_error
rt_var_ok:
  st a, rt_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rt_after_skip2
  jmp do_call
rt_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc rt_scalar
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz rt_array
  jmp rt_error
rt_scalar:
  ld a, rt_var
  st a, key_char
  clr a
  st a, view_start
  st a, cursor_pos
  st a, bank_val
  ldi a, 109
  ldi b, read_value_assign
  ldi c, rt_done
  jmp do_call
rt_array:
  ld a, rt_var
  st a, key_char
  ldi a, 105
  ldi b, parse_read_array
  ldi c, rt_done
  jmp do_call
rt_error:
  ldi a, 1
  st a, error
rt_done:
  jmp do_return
