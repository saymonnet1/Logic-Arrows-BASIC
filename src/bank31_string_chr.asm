.bank 31
; CHR$(n): строка из одного символа.
parse_chr:
  ld a, parse_pos
  ldi b, 3
  add a, b
  ld b, line_len
  cmp a, b
  jc chr_have_dollar
  jmp chr_error
chr_have_dollar:
  ld a, parse_pos
  ldi b, 3
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz chr_name_ok
  jmp chr_error
chr_name_ok:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, "("
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, chr_after_open
  jmp do_call
chr_after_open:
  ld a, error
  test a
  jnz chr_done
  ldi a, 51
  ldi b, sf_num_arg
  ldi c, chr_after_num
  jmp do_call
chr_after_num:
  ld a, error
  test a
  jnz chr_done
  ldi a, ")"
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, chr_after_close
  jmp do_call
chr_after_close:
  ld a, error
  test a
  jnz chr_done
  ld a, expr_acc+1
  test a
  jz chr_ok
  jmp chr_error
chr_ok:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, 1
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, chr_after_len
  jmp do_call
chr_after_len:
  ldi a, STR_TERM_ADDR+1
  st a, bank_addr
  ld a, expr_acc
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, chr_done
  jmp do_call
chr_error:
  ldi a, 1
  st a, error
chr_done:
  jmp do_return
