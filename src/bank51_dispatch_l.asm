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
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dcl_let_skip
  jmp do_call
dcl_let_skip:
  ldi a, 50
  ldi b, let_assignment_all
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

; Разобрать числовой аргумент строковой функции.
sf_num_arg:
  ldi a, 11
  ldi b, stack_reset
  ldi c, sna_after_reset
  jmp do_call
sna_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, sna_done
  jmp do_call
sna_done:
  jmp do_return
