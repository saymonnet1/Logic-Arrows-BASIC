.bank 91
; Команды на D: DIM и DATA.
dispatch_d:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc dd_have
  jmp dd_error
dd_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "I"
  cmp a, b
  jz dd_dim
  ldi b, "A"
  cmp a, b
  jz dd_data
  jmp dd_error
dd_dim:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 90
  ldi b, dim_command
  ldi c, dd_done
  jmp do_call
dd_data:
  ; DATA при обычном выполнении ничего не делает.
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  jmp dd_done
dd_error:
  ldi a, 1
  st a, error
dd_done:
  jmp do_return
