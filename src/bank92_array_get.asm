.bank 92
ag_bank db 0
ag_base db 0
ag_count db 0
; Чтение элемента массива: key_char — буква, expr_tmp — индекс.
array_get:
  ld a, expr_tmp+1
  test a
  jnz ag_error
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, ag_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz ag_base_zero
  ldi a, 64
  st a, ag_base
  jmp ag_read_count
ag_base_zero:
  clr a
  st a, ag_base
ag_read_count:
  ld a, ag_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_count
  jmp do_call
ag_after_count:
  ld a, bank_val
  st a, ag_count
  test a
  jz ag_error
  ld a, expr_tmp
  ld b, ag_count
  cmp a, b
  jc ag_bounds_ok
  jmp ag_error
ag_bounds_ok:
  ld a, expr_tmp
  shl a
  ldi b, 0x80
  add a, b
  ld b, ag_base
  add a, b
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_low
  jmp do_call
ag_after_low:
  ld a, bank_val
  st a, expr_acc
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_high
  jmp do_call
ag_after_high:
  ld a, bank_val
  st a, expr_acc+1
  jmp do_return
ag_error:
  ldi a, 1
  st a, error
  jmp do_return
