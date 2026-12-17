.bank 107
; Найти следующую строку DATA (line_no уже задан как порог).
find_next_data_line:
fnd_loop:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, fnd_after_find
  jmp do_call
fnd_after_find:
  ld a, line_bank
  test a
  jz fnd_done
  ldi a, 17
  ldi b, program_load_line
  ldi c, fnd_after_load
  jmp do_call
fnd_after_load:
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, fnd_after_prefix
  jmp do_call
fnd_after_prefix:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc fnd_have
  jmp fnd_loop
fnd_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "D"
  cmp a, b
  jnz fnd_loop
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc fnd_check_a
  jmp fnd_loop
fnd_check_a:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  cmp a, b
  jnz fnd_loop
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
fnd_done:
  jmp do_return
