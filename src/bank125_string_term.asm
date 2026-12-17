.bank 125
; Разобрать один строковый терм в буфер TERM.
parse_str_term:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, st_after_skip
  jmp do_call
st_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc st_have
  jmp st_error
st_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz st_literal
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc st_letter
  jmp st_error
st_literal:
  ldi a, 126
  ldi b, parse_str_literal_term
  ldi c, st_done
  jmp do_call
st_letter:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc st_have_next
  jmp st_error
st_have_next:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz st_var
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc st_function
  jmp st_error
st_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  st a, key_char
  ldi a, 86
  ldi b, str_var_to_term
  ldi c, st_after_var
  jmp do_call
st_after_var:
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  jmp st_done
st_function:
  ldi a, 91
  ldi b, parse_string_function
  ldi c, st_done
  jmp do_call
st_error:
  ldi a, 1
  st a, error
st_done:
  jmp do_return
