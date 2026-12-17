.bank 16
; Очистить программную память: банки 128..254, поле длины = 0.
pc_bank db 128

program_clear:
  ldi a, 0x82
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, 128
  st a, pc_bank
pc_loop:
  ld a, pc_bank
  ldi b, bank_write_stub
  ldi c, pc_next
  jmp do_call
pc_next:
  ld a, pc_bank
  inc a
  st a, pc_bank
  ldi b, 255
  cmp a, b
  jc pc_loop
  ldi a, 0x80
  st a, free_bytes
  ldi a, 0x3F
  st a, free_bytes+1
  clr a
  st a, line_no
  st a, line_no+1
  st a, line_bank
  jmp do_return
