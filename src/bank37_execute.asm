.bank 37
ex_start db 0
; Выполнить оператор: сначала попытка присваивания, затем команда.
execute_statement:
  ld a, parse_pos
  st a, ex_start
  ldi a, 87
  ldi b, try_assignment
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
  ldi c, ex_done
  jmp do_call
ex_cls:
  ldi a, 72
  ldi b, cls_command
  ldi c, ex_done
  jmp do_call
ex_d:
  ldi a, 91
  ldi b, dispatch_d
  ldi c, ex_done
  jmp do_call
ex_done:
  jmp do_return
