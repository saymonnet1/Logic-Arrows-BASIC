.bank 37
ex_start db 0
; Выполнить оператор: сначала попытка присваивания, затем команда.
execute_statement:
  ld a, parse_pos
  st a, ex_start
  ldi a, 50
  ldi b, try_assignment_all
  ldi c, ex_after_try
  jmp do_call
ex_after_try:
  ld a, op_char
  test a
  jnz ex_done
  ld a, ex_start
  st a, parse_pos
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "C"
  cmp a, b
  jz ex_cls
  ldi b, "D"
  cmp a, b
  jz ex_d
  ldi a, 60
  ldi b, dispatch_command
  ldi c, ex_command_done
  jmp do_call
ex_cls:
  ldi a, 72
  ldi b, cls_command
  ldi c, ex_command_done
  jmp do_call
ex_d:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc exd_have
  jmp exd_error
exd_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "I"
  cmp a, b
  jz exd_dim
  ldi b, "A"
  cmp a, b
  jz exd_data
  jmp exd_error
exd_dim:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 90
  ldi b, dim_command
  ldi c, ex_command_done
  jmp do_call
exd_data:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  jmp ex_command_done
exd_error:
  ldi a, 1
  st a, error
ex_command_done:
  clr a
  st a, op_char
ex_done:
  jmp do_return
