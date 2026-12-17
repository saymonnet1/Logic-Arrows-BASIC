.bank 29
; Пропустить пробелы в line_buf начиная с parse_pos.
skip_spaces:
ss_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ss_have
  jmp do_return
ss_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz ss_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ss_loop
ss_done:
  jmp do_return
