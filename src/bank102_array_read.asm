.bank 102
ar_var db 0
ar_sp db 0
ar_stack db 0,0,0,0,0,0,0,0
; Разобрать A(выражение) и прочитать элемент (для выражения).
parse_array_read:
  ld a, key_char
  st a, ar_var
  ld a, ar_sp
  ldi b, 8
  cmp a, b
  jc ar_push_ok
  jmp ar_error
ar_push_ok:
  ld a, ar_var
  ld b, ar_sp
  ldi c, ar_stack
  add b, c
  st a, b
  ld a, ar_sp
  inc a
  st a, ar_sp
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 28
  ldi b, parse_expr
  ldi c, ar_after_expr
  jmp do_call
ar_after_expr:
  ld a, error
  test a
  jnz ar_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ar_have
  jmp ar_error
ar_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz ar_ok
  jmp ar_error
ar_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, ar_sp
  dec a
  st a, ar_sp
  ld b, ar_sp
  ldi c, ar_stack
  add b, c
  ld a, b
  st a, key_char
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 92
  ldi b, array_get
  ldi c, ar_done
  jmp do_call
ar_error:
  ldi a, 1
  st a, error
ar_done:
  jmp do_return
