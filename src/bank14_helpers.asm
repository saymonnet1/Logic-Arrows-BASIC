.bank 14
; Показать текущий номер строки на цифровом индикаторе.
show_line:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  jmp do_return

; Прочитать из банка, номер которого лежит в key_char, длину и номер строки.
; Результат: expr_tmp — длина (0 = свободный банк), expr_acc — номер строки.
read_line_info:
  ldi a, 0x82
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_len
  jmp do_call
rli_len:
  ld a, bank_val
  st a, expr_tmp
  test a
  jz rli_done
  ldi a, 0x80
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_low
  jmp do_call
rli_low:
  ld a, bank_val
  st a, expr_acc
  ldi a, 0x81
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_high
  jmp do_call
rli_high:
  ld a, bank_val
  st a, expr_acc+1
rli_done:
  jmp do_return

; Прочитать только номер строки из банка key_char в expr_acc.
read_line_number:
  ldi a, 0x80
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rln_low
  jmp do_call
rln_low:
  ld a, bank_val
  st a, expr_acc
  ldi a, 0x81
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rln_high
  jmp do_call
rln_high:
  ld a, bank_val
  st a, expr_acc+1
  jmp do_return
