.bank 91
; Выбор строковой функции по первой букве имени.
parse_string_function:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "L"
  cmp a, b
  jz sf_left
  ldi b, "R"
  cmp a, b
  jz sf_right
  ldi b, "M"
  cmp a, b
  jz sf_mid
  ldi b, "C"
  cmp a, b
  jz sf_chr
  ldi a, 1
  st a, error
  jmp do_return
sf_left:
  ldi a, 127
  ldi b, parse_left
  ldi c, sf_done
  jmp do_call
sf_right:
  ldi a, 91
  ldi b, parse_right
  ldi c, sf_done
  jmp do_call
sf_mid:
  ldi a, 91
  ldi b, parse_mid
  ldi c, sf_done
  jmp do_call
sf_chr:
  ldi a, 31
  ldi b, parse_chr
  ldi c, sf_done
  jmp do_call
sf_done:
  jmp do_return

; Временные заглушки оставшихся строковых функций.
parse_right:
parse_mid:
  ldi a, 1
  st a, error
  jmp do_return
