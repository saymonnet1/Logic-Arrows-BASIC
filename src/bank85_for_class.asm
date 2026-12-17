.bank 85
; Определить, начинается ли строка с FOR (1) или NEXT (2).
classify_for_next:
  clr a
  st a, op_char
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc clf_have
  jmp do_return
clf_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "F"
  cmp a, b
  jz clf_for
  ldi b, "N"
  cmp a, b
  jz clf_next
  jmp do_return
clf_for:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc clf_for_have2
  jmp do_return
clf_for_have2:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "O"
  cmp a, b
  jnz do_return
  ldi a, 1
  st a, op_char
  jmp do_return
clf_next:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc clf_next_have3
  jmp do_return
clf_next_have3:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "E"
  cmp a, b
  jnz do_return
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "X"
  cmp a, b
  jnz do_return
  ldi a, 2
  st a, op_char
  jmp do_return
