.bank 66
; Обработать второй символ операторов <, >, <=, >=, <>.
if_tail_operator:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ito_have
  jmp ito_finish
ito_have:
  ld a, view_start
  ldi b, 3
  cmp a, b
  jz ito_lt
  ; >
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jnz ito_finish
  ldi a, 6
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ito_finish
ito_lt:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz ito_le
  ldi b, ">"
  cmp a, b
  jz ito_ne
  jmp ito_finish
ito_le:
  ldi a, 5
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ito_finish
ito_ne:
  ldi a, 2
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
ito_finish:
  ldi a, 57
  ldi b, if_finish_operator
  ldi c, ito_done
  jmp do_call
ito_done:
  jmp do_return
