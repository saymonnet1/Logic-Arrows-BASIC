.bank 74
in_tmp db 0
; Разобрать одну переменную списка INPUT и записать её индекс в банк 73.
input_next_target:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc int_have
  jmp int_error
int_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc int_var_ok
  jmp int_error
int_var_ok:
  st a, in_tmp
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc int_check_dollar
  jmp int_numeric
int_check_dollar:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz int_string
int_numeric:
  clr a
  st a, view_start
  ld a, key_char
  ldi b, 8
  cmp a, b
  jc int_room
  jmp int_error
int_string:
  ldi a, 1
  st a, view_start
  ld a, in_tmp
  st a, op_char
  ld a, key_char
  inc a
  st a, key_char
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  jmp do_return
int_room:
  ld a, key_char
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, in_tmp
  st a, bank_val
  ldi a, 73
  ldi b, bank_write_stub
  ldi c, int_after_write
  jmp do_call
int_after_write:
  ld a, key_char
  inc a
  st a, key_char
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
int_error:
  ldi a, 1
  st a, error
  jmp do_return
