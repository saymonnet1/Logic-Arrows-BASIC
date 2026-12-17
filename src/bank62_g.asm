.bank 62
; Команды на G: GOTO и GOSUB.
dispatch_g:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc g_have_2
  jmp g_error
g_have_2:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "O"
  cmp a, b
  jz g_check_3
  jmp g_error
g_check_3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc g_have_3
  jmp g_error
g_have_3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "T"
  cmp a, b
  jz g_goto
  ldi b, "S"
  cmp a, b
  jz g_gosub
  jmp g_error
g_goto:
  ld a, running
  test a
  jz g_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 59
  ldi b, resolve_line_target
  ldi c, g_after_target
  jmp do_call
g_after_target:
  ld a, error
  test a
  jnz g_done
  ld a, line_no
  ldi b, 1
  sub a, b
  st a, line_no
  ld a, line_no+1
  ldi b, 0
  sbb a, b
  st a, line_no+1
  jmp g_done
g_gosub:
  ldi a, 65
  ldi b, gosub_command
  ldi c, g_done
  jmp do_call
g_error:
  ldi a, 1
  st a, error
g_done:
  jmp do_return
