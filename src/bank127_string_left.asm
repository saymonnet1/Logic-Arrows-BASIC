.bank 127
lf_len db 0
lf_count db 0
; LEFT$(s,n): префикс разбирается в банке 91, здесь — аргументы и результат.
parse_left:
  ldi a, 96
  ldi b, left_prefix
  ldi c, lf_after_prefix
  jmp do_call
lf_after_prefix:
  ld a, error
  test a
  jnz lf_done
  ldi a, ","
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lf_after_comma
  jmp do_call
lf_after_comma:
  ld a, error
  test a
  jnz lf_done
  ldi a, 51
  ldi b, sf_num_arg
  ldi c, lf_after_num
  jmp do_call
lf_after_num:
  ld a, error
  test a
  jnz lf_done
  ldi a, ")"
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lf_after_close
  jmp do_call
lf_after_close:
  ld a, error
  test a
  jnz lf_done
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, lf_after_len
  jmp do_call
lf_after_len:
  ld a, bank_val
  st a, lf_len
  ld a, expr_acc+1
  test a
  jns lf_nonneg
  clr a
  st a, lf_count
  jmp lf_write_len
lf_nonneg:
  test a
  jnz lf_whole
  ld a, expr_acc
  ld b, lf_len
  cmp a, b
  jc lf_use_low
  jmp lf_whole
lf_use_low:
  st a, lf_count
  jmp lf_write_len
lf_whole:
  ld a, lf_len
  st a, lf_count
lf_write_len:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ld a, lf_count
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lf_done
  jmp do_call
lf_done:
  jmp do_return
