.bank 96
sca_var db 0
sca_bank db 0
sca_addr db 0
sca_banks db 251,252,253,254
; Сбросить все строковые переменные и буферы (длины = 0).
str_clear_all:
  clr a
  st a, sca_var
sca_loop:
  ld a, sca_var
  ldi b, 32
  cmp a, b
  jc sca_have
  jmp do_return
sca_have:
  ld a, sca_var
  shr a
  shr a
  shr a
  ldi b, sca_banks
  add b, a
  ld a, b
  st a, sca_bank
  ld a, sca_var
  ldi b, 7
  and a, b
  shl a
  shl a
  shl a
  shl a
  ldi b, 0x80
  add a, b
  st a, sca_addr
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, sca_bank
  ldi b, bank_write_stub
  ldi c, sca_after
  jmp do_call
sca_after:
  ld a, sca_var
  inc a
  st a, sca_var
  jmp sca_loop

; Префикс LEFT$: имя, '(', строковый аргумент.
left_prefix:
  ld a, parse_pos
  ldi b, 4
  add a, b
  ld b, line_len
  cmp a, b
  jnc lpf_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jnz lpf_error
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  ldi a, "("
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lpf_after_open
  jmp do_call
lpf_after_open:
  ld a, error
  test a
  jnz lpf_done
  ldi a, 125
  ldi b, parse_str_term
  ldi c, lpf_done
  jmp do_call
lpf_error:
  ldi a, 1
  st a, error
lpf_done:
  jmp do_return

