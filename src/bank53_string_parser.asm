.bank 53
; Разобрать строковое выражение (сцепление через +) в буфер ACC.
parse_str_expr:
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, se_after_clear
  jmp do_call
se_after_clear:
se_loop:
  ldi a, 125
  ldi b, parse_str_term
  ldi c, se_after_term
  jmp do_call
se_after_term:
  ld a, error
  test a
  jnz se_done
  ldi a, 103
  ldi b, str_append_term_to_acc
  ldi c, se_after_append
  jmp do_call
se_after_append:
  ld a, error
  test a
  jnz se_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, se_after_skip
  jmp do_call
se_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc se_maybe_plus
  jmp se_done
se_maybe_plus:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "+"
  cmp a, b
  jnz se_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp se_loop
se_done:
  jmp do_return
