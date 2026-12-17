.bank 52
sc_src_bank db 0
sc_src_addr db 0
sc_dst_bank db 0
sc_dst_addr db 0
sc_len db 0

; Копировать строку: key_char=src bank, cursor_pos=src addr,
; op_char=dst bank, bank_val=dst addr.
str_copy:
  ld a, key_char
  st a, sc_src_bank
  ld a, cursor_pos
  st a, sc_src_addr
  ld a, op_char
  st a, sc_dst_bank
  ld a, bank_val
  st a, sc_dst_addr
  ld a, sc_src_addr
  st a, bank_addr
  ld a, sc_src_bank
  ldi b, bank_read_stub
  ldi c, sc_after_len
  jmp do_call
sc_after_len:
  ld a, bank_val
  st a, sc_len
  ld a, sc_dst_addr
  st a, bank_addr
  ld a, sc_len
  st a, bank_val
  ld a, sc_dst_bank
  ldi b, bank_write_stub
  ldi c, sc_after_wlen
  jmp do_call
sc_after_wlen:
  ld a, sc_len
  test a
  jz sc_done
  ld a, sc_src_addr
  inc a
  st a, sc_src_addr
  ld a, sc_dst_addr
  inc a
  st a, sc_dst_addr
sc_loop:
  ld a, sc_src_addr
  st a, bank_addr
  ld a, sc_src_bank
  ldi b, bank_read_stub
  ldi c, sc_after_read
  jmp do_call
sc_after_read:
  ld a, sc_dst_addr
  st a, bank_addr
  ld a, sc_dst_bank
  ldi b, bank_write_stub
  ldi c, sc_after_write
  jmp do_call
sc_after_write:
  ld a, sc_src_addr
  inc a
  st a, sc_src_addr
  ld a, sc_dst_addr
  inc a
  st a, sc_dst_addr
  ld a, sc_len
  dec a
  st a, sc_len
  jnz sc_loop
sc_done:
  jmp do_return
