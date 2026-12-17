.bank 93
as_bank db 0
as_base db 0
as_count db 0
; Запись элемента массива: key_char — буква, expr_tmp — индекс, expr_acc — значение.
array_set:
  ld a, expr_tmp+1
  test a
  jnz as_error
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, as_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz as_base_zero
  ldi a, 64
  st a, as_base
  jmp as_read_count
as_base_zero:
  clr a
  st a, as_base
as_read_count:
  ld a, as_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, as_bank
  ldi b, bank_read_stub
  ldi c, as_after_count
  jmp do_call
as_after_count:
  ld a, bank_val
  st a, as_count
  test a
  jz as_error
  ld a, expr_tmp
  ld b, as_count
  cmp a, b
  jc as_bounds_ok
  jmp as_error
as_bounds_ok:
  ld a, expr_tmp
  shl a
  ldi b, 0x80
  add a, b
  ld b, as_base
  add a, b
  st a, bank_addr
  ld a, expr_acc
  st a, bank_val
  ld a, as_bank
  ldi b, bank_write_stub
  ldi c, as_after_low
  jmp do_call
as_after_low:
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, expr_acc+1
  st a, bank_val
  ld a, as_bank
  ldi b, bank_write_stub
  ldi c, as_after_high
  jmp do_call
as_after_high:
  jmp do_return
as_error:
  ldi a, 1
  st a, error
  jmp do_return
