.bank 61
cmd_print:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  clr a
  st a, view_start
  ldi a, 49
  ldi b, print_loop
  ldi c, cmd_done
  jmp do_call

cmd_end:
cmd_stop:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  clr a
  st a, running
  jmp do_return

cmd_new:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc cmd_new_have3
  jmp cmd_new_do
cmd_new_have3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "X"
  cmp a, b
  jz cmd_next
cmd_new_do:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz cmd_error
  ldi a, 45
  ldi b, new_program
  ldi c, cmd_done
  jmp do_call
cmd_next:
  ldi a, 77
  ldi b, next_statement
  ldi c, cmd_done
  jmp do_call
cmd_error:
  ldi a, 1
  st a, error
cmd_done:
  jmp do_return
