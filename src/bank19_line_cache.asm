.bank 19
; Быстрый кэш переходов «номер строки → банк следующей строки».
; 8 записей по 4 байта: номер-порог (2), банк (1), резерв (1).
; Признак пустой записи — старший байт ключа 0xFF.
fnc_cache db 0, 0xFF, 0, 0, 0, 0xFF, 0, 0, 0, 0xFF, 0, 0, 0, 0xFF, 0, 0
fnc_key_low db 0
fnc_key_high db 0

; Очистить кэш перед RUN или LIST.
fn_cache_clear:
  ldi a, fnc_cache+1
  ldi c, 4
fnc_clear_loop:
  ldi d, 0xFF
  st d, a
  ldi b, 4
  add a, b
  dec c
  jnz fnc_clear_loop
  jmp do_return

; Найти следующую строку, используя кэш; при промахе — полный поиск.
find_next_line_cached:
  ld a, line_no
  ldi b, 3
  and a, b
  shl a
  shl a
  ldi b, fnc_cache
  add b, a
  ; Проверить ключ записи.
  ld a, b
  ld c, line_no
  cmp a, c
  jnz fnc_miss
  inc b
  ld a, b
  ld c, line_no+1
  cmp a, c
  jnz fnc_miss
  ; Попадание: B указывает на банк следующей строки.
  inc b
  ld a, b
  st a, line_bank
  test a
  jz fnc_done
  st a, key_char
  ldi a, 14
  ldi b, read_line_number
  ldi c, fnc_after_read
  jmp do_call
fnc_after_read:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
fnc_done:
  jmp do_return

fnc_miss:
  ld a, line_no
  st a, fnc_key_low
  ld a, line_no+1
  st a, fnc_key_high
  ldi a, 13
  ldi b, find_next_line
  ldi c, fnc_after_scan
  jmp do_call
fnc_after_scan:
  ; Восстановить адрес записи по сохранённому ключу.
  ld a, fnc_key_low
  ldi b, 3
  and a, b
  shl a
  shl a
  ldi b, fnc_cache
  add b, a
  ld a, fnc_key_low
  st a, b
  inc b
  ld a, fnc_key_high
  st a, b
  inc b
  ld a, line_bank
  st a, b
  jmp do_return
