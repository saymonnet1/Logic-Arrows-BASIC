.bank 97
idv_var db 0
; Разобрать скалярную переменную или начало элемента массива.
parse_scalar_or_array:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc idv_var_ok
  jmp idv_error
idv_var_ok:
  st a, idv_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, idv_after_skip
  jmp do_call
idv_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc idv_maybe_index
  jmp idv_scalar
idv_maybe_index:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz idv_array
  jmp idv_scalar
idv_array:
  ld a, idv_var
  st a, key_char
  ldi a, 102
  ldi b, parse_array_read
  ldi c, idv_done
  jmp do_call
idv_scalar:
  ld a, idv_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, idv_done
  jmp do_call
idv_error:
  ldi a, 1
  st a, error
idv_done:
  jmp do_return
