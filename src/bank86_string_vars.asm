.bank 86
sl_bank db 0
sl_addr db 0
sl_banks db 251,252,253,254
sv_var db 0
sv_dir db 0

; Вычислить банк и адрес слота строковой переменной (key_char = 0..31).
str_var_loc:
  ld a, key_char
  shr a
  shr a
  shr a
  ldi b, sl_banks
  add b, a
  ld a, b
  st a, sl_bank
  ld a, key_char
  ldi b, 7
  and a, b
  shl a
  shl a
  shl a
  shl a
  ldi b, 0x80
  add a, b
  st a, sl_addr
  jmp do_return

; Переменная -> буфер TERM (key_char = индекс переменной).
str_var_to_term:
  ld a, key_char
  st a, sv_var
  clr a
  st a, sv_dir
  jmp sv_common

; Буфер ACC -> переменная (key_char = индекс переменной).
str_acc_to_var:
  ld a, key_char
  st a, sv_var
  ldi a, 1
  st a, sv_dir
sv_common:
  ld a, sv_var
  st a, key_char
  ldi a, 86
  ldi b, str_var_loc
  ldi c, sv_after_loc
  jmp do_call
sv_after_loc:
  ld a, sv_dir
  test a
  jnz sv_to_var
  ld a, sl_bank
  st a, key_char
  ld a, sl_addr
  st a, cursor_pos
  ldi a, STR_BUF_BANK
  st a, op_char
  ldi a, STR_TERM_ADDR
  st a, bank_val
  jmp sv_do_copy
sv_to_var:
  ldi a, STR_BUF_BANK
  st a, key_char
  ldi a, STR_ACC_ADDR
  st a, cursor_pos
  ld a, sl_bank
  st a, op_char
  ld a, sl_addr
  st a, bank_val
sv_do_copy:
  ldi a, 52
  ldi b, str_copy
  ldi c, sv_done
  jmp do_call
sv_done:
  jmp do_return
