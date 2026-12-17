.bank 69
iv_var db 0
input_parse_value:
  ld a, key_char
  st a, iv_var
  ldi a, 11
  ldi b, stack_reset
  ldi c, iv_reset
  jmp do_call
iv_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, iv_after_expr
  jmp do_call
iv_after_expr:
  ld a, error
  test a
  jnz iv_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, iv_after_skip
  jmp do_call
iv_after_skip:
  ld a, iv_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, iv_done
  jmp do_call
iv_done:
  jmp do_return
