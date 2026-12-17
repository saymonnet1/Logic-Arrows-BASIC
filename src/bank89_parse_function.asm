.bank 89
pfn_id db 0
; Разобрать имя функции и открывающую скобку.
parse_function:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  cmp a, b
  jz pfn_name_abs
  ldi b, "I"
  cmp a, b
  jz pfn_name_int
  ldi b, "S"
  cmp a, b
  jz pfn_name_s
  jmp pfn_error
pfn_name_abs:
  clr a
  st a, pfn_id
  jmp pfn_matched
pfn_name_int:
  ldi a, 1
  st a, pfn_id
  jmp pfn_matched
pfn_name_s:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "G"
  cmp a, b
  jz pfn_name_sgn
  ldi b, "Q"
  cmp a, b
  jz pfn_name_sqr
  jmp pfn_error
pfn_name_sgn:
  ldi a, 2
  st a, pfn_id
  jmp pfn_matched
pfn_name_sqr:
  ldi a, 3
  st a, pfn_id
pfn_matched:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pfn_after_skip
  jmp do_call
pfn_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pfn_have_paren
  jmp pfn_error
pfn_have_paren:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz pfn_paren_ok
  jmp pfn_error
pfn_paren_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, pfn_id
  st a, op_char
  ldi a, 100
  ldi b, func_exec
  ldi c, pfn_done
  jmp do_call
pfn_error:
  ldi a, 1
  st a, error
pfn_done:
  jmp do_return
