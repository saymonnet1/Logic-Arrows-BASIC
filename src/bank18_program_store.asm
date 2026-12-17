.bank 18
; Временные данные записи/удаления строки.
ps_header db 0,0,0
ps_idx db 0

; Записать текущую строку (line_no, line_buf, line_len) в банк line_bank.
; expr_tmp из поиска: 1 — замена, 0 — новая строка.
program_store_text:
  ld a, line_no
  st a, ps_header
  ld a, line_no+1
  st a, ps_header+1
  ld a, line_len
  st a, ps_header+2
  clr a
  st a, ps_idx
ps_hloop:
  ld a, ps_idx
  ldi b, 3
  cmp a, b
  jc ps_hwrite
  jmp ps_type_clear
ps_hwrite:
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ps_idx
  ldi b, ps_header
  add b, a
  ld a, b
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_hnext
  jmp do_call
ps_hnext:
  ld a, ps_idx
  inc a
  st a, ps_idx
  jmp ps_hloop
ps_type_clear:
  ldi a, 0xFD
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_type_done
  jmp do_call
ps_type_done:
ps_text_start:
  ldi a, 0x83
  st a, bank_addr
  clr a
  st a, ps_idx
ps_tloop:
  ld a, ps_idx
  ld b, line_len
  cmp a, b
  jc ps_twrite
  jmp do_return
ps_twrite:
  ld a, ps_idx
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_tnext
  jmp do_call
ps_tnext:
  ld a, ps_idx
  inc a
  st a, ps_idx
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp ps_tloop
