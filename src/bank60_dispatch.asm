.bank 60
; Диспетчер команд по первой букве (после нормализации).
dispatch_command:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "P"
  cmp a, b
  jz dc_p
  ldi b, "L"
  cmp a, b
  jz dc_l
  ldi b, "R"
  cmp a, b
  jz dc_r
  ldi b, "E"
  cmp a, b
  jz dc_endstop
  ldi b, "N"
  cmp a, b
  jz dc_n
  ldi b, "G"
  cmp a, b
  jz dc_g
  ldi b, "I"
  cmp a, b
  jz dc_i
  ldi b, "S"
  cmp a, b
  jz dc_endstop
  ldi b, "F"
  cmp a, b
  jz dc_f
  jmp dc_error
dc_p:
  ldi a, 61
  ldi b, cmd_print
  ldi c, dc_done
  jmp do_call
dc_l:
  ldi a, 51
  ldi b, dispatch_l
  ldi c, dc_done
  jmp do_call
dc_r:
  ldi a, 111
  ldi b, dispatch_r2
  ldi c, dc_done
  jmp do_call
dc_n:
  ldi a, 61
  ldi b, cmd_new
  ldi c, dc_done
  jmp do_call
dc_g:
  ldi a, 62
  ldi b, dispatch_g
  ldi c, dc_done
  jmp do_call
dc_i:
  ldi a, 63
  ldi b, if_statement
  ldi c, dc_done
  jmp do_call
dc_f:
  ldi a, 71
  ldi b, for_statement
  ldi c, dc_done
  jmp do_call
dc_endstop:
  ldi a, 61
  ldi b, cmd_end
  ldi c, dc_done
  jmp do_call
dc_error:
  ldi a, 1
  st a, error
dc_done:
  jmp do_return
