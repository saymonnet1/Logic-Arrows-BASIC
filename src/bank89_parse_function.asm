.bank 89
; Разобрать имя числовой функции. RND — без аргументов, остальные — с (arg).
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
  ldi b, "R"
  cmp a, b
  jz pfn_name_rnd
  jmp pfn_error
pfn_name_abs:
  clr a
  st a, op_char
  jmp pfn_call_finish
pfn_name_int:
  ldi a, 1
  st a, op_char
  jmp pfn_call_finish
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
  st a, op_char
  jmp pfn_call_finish
pfn_name_sqr:
  ldi a, 3
  st a, op_char
pfn_call_finish:
  ldi a, 42
  ldi b, function_finish
  ldi c, pfn_done
  jmp do_call
pfn_name_rnd:
  ; RND — случайное число 1..32762, без аргументов.
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "N"
  cmp a, b
  jnz pfn_error
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "D"
  cmp a, b
  jnz pfn_error
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 72
  ldi b, rnd_next
  ldi c, pfn_done
  jmp do_call
pfn_error:
  ldi a, 1
  st a, error
pfn_done:
  jmp do_return
