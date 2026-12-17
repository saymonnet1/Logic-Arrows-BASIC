.bank 96
ac_var db 0
ac_bank db 0
ac_base db 0
; Сбросить все массивы (при NEW и начальной загрузке).
array_clear_all:
  clr a
  st a, ac_var
ac_loop:
  ld a, ac_var
  ldi b, 26
  cmp a, b
  jc ac_have
  jmp do_return
ac_have:
  ld a, ac_var
  shr a
  ldi b, 112
  add a, b
  st a, ac_bank
  ld a, ac_var
  ldi b, 1
  and a, b
  test a
  jz ac_base_zero
  ldi a, 64
  st a, ac_base
  jmp ac_write
ac_base_zero:
  clr a
  st a, ac_base
ac_write:
  ld a, ac_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, ac_bank
  ldi b, bank_write_stub
  ldi c, ac_after_write
  jmp do_call
ac_after_write:
  ld a, ac_var
  inc a
  st a, ac_var
  jmp ac_loop
