.bank 17
; Загрузить текст текущей строки (line_bank) в line_buf.
pl_idx db 0

program_load_line:
  ldi a, 0x82
  st a, bank_addr
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, pl_len
  jmp do_call
pl_len:
  ld a, bank_val
  st a, line_len
  ldi a, 0x83
  st a, bank_addr
  clr a
  st a, pl_idx
pl_loop:
  ld a, pl_idx
  ld b, line_len
  cmp a, b
  jc pl_read
  jmp do_return
pl_read:
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, pl_after
  jmp do_call
pl_after:
  ld a, pl_idx
  ldi b, line_buf
  add b, a
  ld a, bank_val
  st a, b
  ld a, pl_idx
  inc a
  st a, pl_idx
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp pl_loop
