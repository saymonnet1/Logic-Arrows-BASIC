.bank 25
; Разобрать множитель: число, переменную, (выражение), унарный + или -.
parse_factor:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pf_after_skip
  jmp do_call
pf_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pf_have
  jmp pf_error
pf_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz pf_paren
  ldi b, "+"
  cmp a, b
  jz pf_plus
  ldi b, "-"
  cmp a, b
  jz pf_minus
  ; цифра?
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc pf_number
  ; переменная (или ошибка)
  jmp pf_variable
pf_paren:
  ldi a, 30
  ldi b, parse_paren
  ldi c, pf_done
  jmp do_call
pf_plus:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 25
  ldi b, parse_factor
  ldi c, pf_done
  jmp do_call
pf_minus:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 25
  ldi b, parse_factor
  ldi c, pf_minus_after
  jmp do_call
pf_minus_after:
  ldi a, 20
  ldi b, math_neg
  ldi c, pf_done
  jmp do_call
pf_variable:
  ldi a, 31
  ldi b, parse_variable
  ldi c, pf_done
  jmp do_call
pf_number:
  ldi a, 27
  ldi b, parse_number
  ldi c, pf_done
  jmp do_call
pf_error:
  ldi a, 1
  st a, error
  jmp do_return
pf_done:
  jmp do_return
