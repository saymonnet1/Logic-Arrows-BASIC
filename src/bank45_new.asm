.bank 45
; NEW: очистить программу, переменные и область вывода.
new_program:
  ldi a, 16
  ldi b, program_clear
  ldi c, np_after_clear
  jmp do_call
np_after_clear:
  ldi a, 10
  ldi b, clear_vars
  ldi c, np_after_vars
  jmp do_call
np_after_vars:
  ldi a, 45
  ldi b, array_clear_all
  ldi c, np_after_arrays
  jmp do_call
np_after_arrays:
  ldi a, 106
  ldi b, read_reset
  ldi c, np_after_read_reset
  jmp do_call
np_after_read_reset:
  ldi a, 96
  ldi b, str_clear_all
  ldi c, np_after_strings
  jmp do_call
np_after_strings:
  ldi a, 9
  ldi b, out_clear
  ldi c, np_done
  jmp do_call
np_done:
  jmp do_return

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
