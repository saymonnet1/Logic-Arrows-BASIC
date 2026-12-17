.bank 110
; Команды R E: REM, RETURN, READ, RESTORE.
dispatch_re:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc dre_have
  jmp dre_error
dre_have:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "M"
  cmp a, b
  jz dre_rem
  ldi b, "T"
  cmp a, b
  jz dre_return
  ldi b, "A"
  cmp a, b
  jz dre_read
  ldi b, "S"
  cmp a, b
  jz dre_restore
  jmp dre_error
dre_rem:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  jmp dre_done
dre_return:
  ld a, parse_pos
  ldi b, 6
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz dre_error
  ldi a, 54
  ldi b, gosub_pop
  ldi c, dre_done
  jmp do_call
dre_read:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 108
  ldi b, read_statement
  ldi c, dre_done
  jmp do_call
dre_restore:
  ld a, parse_pos
  ldi b, 7
  add a, b
  st a, parse_pos
  ldi a, 106
  ldi b, read_reset
  ldi c, dre_done
  jmp do_call
dre_error:
  ldi a, 1
  st a, error
dre_done:
  jmp do_return
