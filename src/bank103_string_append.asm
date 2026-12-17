.bank 103
sa_len1 db 0
sa_len2 db 0
sa_src db 0
sa_dst db 0
; ACC = ACC + TERM; при переполнении — ошибка.
str_append_term_to_acc:
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_len1
  jmp do_call
sa_after_len1:
  ld a, bank_val
  st a, sa_len1
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_len2
  jmp do_call
sa_after_len2:
  ld a, bank_val
  st a, sa_len2
  ld a, sa_len1
  ld b, sa_len2
  add a, b
  ldi b, 16
  cmp a, b
  jnc sa_error
  st a, bank_val
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, sa_after_wlen
  jmp do_call
sa_after_wlen:
  ld a, sa_len2
  test a
  jz sa_done
  ldi a, STR_TERM_ADDR+1
  st a, sa_src
  ld a, sa_len1
  ldi b, STR_ACC_ADDR+1
  add a, b
  st a, sa_dst
sa_loop:
  ld a, sa_src
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_read
  jmp do_call
sa_after_read:
  ld a, sa_dst
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, sa_after_write
  jmp do_call
sa_after_write:
  ld a, sa_src
  inc a
  st a, sa_src
  ld a, sa_dst
  inc a
  st a, sa_dst
  ld a, sa_len2
  dec a
  st a, sa_len2
  jnz sa_loop
  jmp sa_done
sa_error:
  ldi a, 1
  st a, error
sa_done:
  jmp do_return
