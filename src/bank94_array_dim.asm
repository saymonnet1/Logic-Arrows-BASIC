.bank 94
ad_bank db 0
ad_base db 0
ad_count db 0
ad_len db 0
; DIM: key_char — буква, expr_tmp — максимальный индекс (0..30).
array_dim:
  ld a, expr_tmp+1
  test a
  jnz ad_error
  ld a, expr_tmp
  ldi b, 31
  cmp a, b
  jc ad_have
  jmp ad_error
ad_have:
  ld a, expr_tmp
  inc a
  st a, ad_count
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, ad_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz ad_base_zero
  ldi a, 64
  st a, ad_base
  jmp ad_clear
ad_base_zero:
  clr a
  st a, ad_base
ad_clear:
  ld a, ad_count
  shl a
  st a, ad_len
  ld a, ad_base
  ldi b, 0x80
  add a, b
  st a, bank_addr
ad_clear_loop:
  ld a, ad_len
  test a
  jz ad_write_count
  clr a
  st a, bank_val
  ld a, ad_bank
  ldi b, bank_write_stub
  ldi c, ad_clear_next
  jmp do_call
ad_clear_next:
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, ad_len
  dec a
  st a, ad_len
  jmp ad_clear_loop
ad_write_count:
  ld a, ad_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ad_count
  st a, bank_val
  ld a, ad_bank
  ldi b, bank_write_stub
  ldi c, ad_done
  jmp do_call
ad_done:
  jmp do_return
ad_error:
  ldi a, 1
  st a, error
  jmp do_return
