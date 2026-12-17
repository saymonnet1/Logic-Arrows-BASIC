.bank 51
; Команды на L: LET или LIST.
dispatch_l:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc dcl_have
  jmp dcl_error
dcl_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "E"
  cmp a, b
  jz dcl_let
  ldi b, "I"
  cmp a, b
  jz dcl_list
  jmp dcl_error
dcl_let:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 53
  ldi b, let_statement
  ldi c, dcl_done
  jmp do_call
dcl_list:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dcl_error
  ldi a, 44
  ldi b, list_program
  ldi c, dcl_done
  jmp do_call
dcl_error:
  ldi a, 1
  st a, error
dcl_done:
  jmp do_return
