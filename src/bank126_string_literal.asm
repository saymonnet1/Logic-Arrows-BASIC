.bank 126
lit_len db 0
lit_dst db 0
; Строковый литерал в TERM; parse_pos указывает на кавычку.
parse_str_literal_term:
  ld a, parse_pos
  inc a
  st a, parse_pos
  clr a
  st a, lit_len
  ldi a, STR_TERM_ADDR+1
  st a, lit_dst
lit_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc lit_have
  jmp lit_error
lit_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz lit_close
  ld a, lit_len
  ldi b, 15
  cmp a, b
  jc lit_store
  jmp lit_error
lit_store:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ld a, lit_dst
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lit_after_write
  jmp do_call
lit_after_write:
  ld a, lit_len
  inc a
  st a, lit_len
  ld a, lit_dst
  inc a
  st a, lit_dst
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp lit_loop
lit_close:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ld a, lit_len
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lit_after_len
  jmp do_call
lit_after_len:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
lit_error:
  ldi a, 1
  st a, error
  jmp do_return
