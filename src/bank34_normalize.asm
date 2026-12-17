.bank 34
nl_instr db 0

; Привести буквы вне строковых литералов к верхнему регистру.
; parse_pos используется как индекс и по завершении равен line_len.
normalize_line:
  clr a
  st a, nl_instr
  st a, parse_pos
nl_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc nl_have
  jmp do_return
nl_have:
  ld b, parse_pos
  ldi c, line_buf
  add b, c
  ld a, b
  ldi b, 34
  cmp a, b
  jz nl_toggle
  ld b, nl_instr
  test b
  jnz nl_next
  ldi b, "a"
  cmp a, b
  jc nl_next
  ldi b, 0x20
  sub a, b
  ld d, parse_pos
  ldi b, line_buf
  add b, d
  st a, b
  jmp nl_next
nl_toggle:
  ld a, nl_instr
  ldi b, 1
  xor a, b
  st a, nl_instr
nl_next:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp nl_loop
