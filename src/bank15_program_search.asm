.bank 15
; Поиск строки с номером line_no. Если её нет, ищется первый свободный банк.
; Результат: line_bank — найденный банк (0 — нет), expr_tmp=1 — совпадение,
; expr_tmp=0 — свободный банк или отсутствие места.
sf_bank db 128
sf_free db 0

find_line_or_free:
  ldi a, 128
  st a, sf_bank
  clr a
  st a, sf_free
sf_loop:
  ld a, sf_bank
  st a, key_char
  ldi a, 14
  ldi b, read_line_info
  ldi c, sf_after
  jmp do_call
sf_after:
  ld a, expr_tmp
  test a
  jnz sf_used
  ld a, sf_free
  test a
  jnz sf_next
  ld a, sf_bank
  st a, sf_free
  jmp sf_next
sf_used:
  ld a, expr_acc+1
  ld b, line_no+1
  cmp a, b
  jnz sf_next
  ld a, expr_acc
  ld b, line_no
  cmp a, b
  jnz sf_next
  ; точное совпадение
  ld a, sf_bank
  st a, line_bank
  ldi a, 1
  st a, expr_tmp
  jmp do_return
sf_next:
  ld a, sf_bank
  inc a
  st a, sf_bank
  ldi b, 255
  cmp a, b
  jc sf_loop
  ld a, sf_free
  st a, line_bank
  clr a
  st a, expr_tmp
  jmp do_return
