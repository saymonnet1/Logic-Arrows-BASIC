.bank 19
; Удалить текущую строку, обнулив её длину.
program_delete_line:
  ldi a, 0x82
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, pd_after
  jmp do_call
pd_after:
  ld a, free_bytes
  ldi b, 0x80
  add a, b
  st a, free_bytes
  ld a, free_bytes+1
  ldi b, 0
  adc a, b
  st a, free_bytes+1
  jmp do_return
