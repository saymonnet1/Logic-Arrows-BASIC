.bank 86
; Определить: переменная/массив (банк 97) или функция (банк 89).
parse_ident:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc idf_first_ok
  jmp idf_error
idf_first_ok:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc idf_check_next
  jmp idf_variable
idf_check_next:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc idf_function
  jmp idf_variable
idf_function:
  ldi a, 89
  ldi b, parse_function
  ldi c, idf_done
  jmp do_call
idf_variable:
  ldi a, 97
  ldi b, parse_scalar_or_array
  ldi c, idf_done
  jmp do_call
idf_error:
  ldi a, 1
  st a, error
idf_done:
  jmp do_return
