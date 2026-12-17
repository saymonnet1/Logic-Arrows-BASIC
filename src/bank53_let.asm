.bank 53
; Разобрать LET переменная = ...; parse_pos после LET.
let_statement:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ls_after_skip1
  jmp do_call
ls_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ls_have
  jmp ls_error
ls_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc ls_var
  jmp ls_error
ls_var:
  st a, key_char
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ls_after_skip2
  jmp do_call
ls_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ls_eq_have
  jmp ls_error
ls_eq_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz ls_eq_ok
  jmp ls_error
ls_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 50
  ldi b, eval_assignment
  ldi c, ls_after_eval
  jmp do_call
ls_after_eval:
  jmp do_return
ls_error:
  ldi a, 1
  st a, error
  jmp do_return

