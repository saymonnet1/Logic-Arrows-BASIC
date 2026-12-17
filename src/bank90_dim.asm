.bank 90
dim_var db 0
; DIM A(n): размер задаётся десятичным числом.
dim_command:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dm_after_skip1
  jmp do_call
dm_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc dm_have_var
  jmp dm_error
dm_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc dm_var_ok
  jmp dm_error
dm_var_ok:
  st a, dim_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dm_after_skip2
  jmp do_call
dm_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc dm_have_paren
  jmp dm_error
dm_have_paren:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz dm_paren_ok
  jmp dm_error
dm_paren_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 27
  ldi b, parse_number
  ldi c, dm_after_num
  jmp do_call
dm_after_num:
  ld a, dim_var
  st a, key_char
  ldi a, 99
  ldi b, dim_finish
  ldi c, dm_done
  jmp do_call
dm_error:
  ldi a, 1
  st a, error
dm_done:
  jmp do_return
