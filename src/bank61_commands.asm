.bank 61
cmd_print:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  ldi a, 40
  ldi b, do_print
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
cmd_error:
  ldi a, 1
  st a, error
cmd_done:
  jmp do_return
