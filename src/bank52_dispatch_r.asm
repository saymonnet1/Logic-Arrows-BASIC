.bank 52
; Команды на R: REM или RUN.
dispatch_r:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc dcr_have
  jmp dcr_error
dcr_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "E"
  cmp a, b
  jz dcr_e
  ldi b, "U"
  cmp a, b
  jz dcr_run
  jmp dcr_error
dcr_e:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc dcr_e_have
  jmp dcr_error
dcr_e_have:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "M"
  cmp a, b
  jz dcr_rem
  ldi b, "T"
  cmp a, b
  jz dcr_return
  jmp dcr_error
dcr_rem:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  jmp dcr_done
dcr_return:
  ld a, parse_pos
  ldi b, 6
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz dcr_error
  ldi a, 54
  ldi b, gosub_pop
  ldi c, dcr_done
  jmp do_call
dcr_run:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dcr_error
  ldi a, 38
  ldi b, run_program
  ldi c, dcr_done
  jmp do_call
dcr_error:
  ldi a, 1
  st a, error
dcr_done:
  jmp do_return
