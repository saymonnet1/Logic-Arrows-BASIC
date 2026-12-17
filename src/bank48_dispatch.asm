.bank 48
; Диспетчер команд по первой букве (после нормализации).
dispatch_command:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "P"
  cmp a, b
  jz dc_print
  ldi b, "L"
  cmp a, b
  jz dc_l
  ldi b, "R"
  cmp a, b
  jz dc_r
  ldi b, "E"
  cmp a, b
  jz dc_end
  ldi b, "N"
  cmp a, b
  jz dc_new
  jmp dc_error
dc_print:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  ldi a, 40
  ldi b, do_print
  ldi c, dc_done
  jmp do_call
dc_l:
  ldi a, 51
  ldi b, dispatch_l
  ldi c, dc_done
  jmp do_call
dc_r:
  ldi a, 52
  ldi b, dispatch_r
  ldi c, dc_done
  jmp do_call
dc_end:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  clr a
  st a, running
  jmp dc_done
dc_new:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dc_error
  ldi a, 45
  ldi b, new_program
  ldi c, dc_done
  jmp do_call
dc_error:
  ldi a, 1
  st a, error
dc_done:
  jmp do_return
