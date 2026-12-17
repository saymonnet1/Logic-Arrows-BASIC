.bank 56
; Разобрать первый символ оператора сравнения после левого выражения IF.
if_operator:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc io_have
  jmp io_noop
io_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz io_eq
  ldi b, "<"
  cmp a, b
  jz io_lt
  ldi b, ">"
  cmp a, b
  jz io_gt
  jmp io_noop
io_eq:
  ldi a, 1
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_finish
io_lt:
  ldi a, 3
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_tail
io_gt:
  ldi a, 4
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_tail
io_noop:
  clr a
  st a, view_start
  jmp io_finish
io_tail:
  ldi a, 66
  ldi b, if_tail_operator
  ldi c, io_done
  jmp do_call
io_finish:
  ldi a, 57
  ldi b, if_finish_operator
  ldi c, io_done
  jmp do_call
io_done:
  jmp do_return
