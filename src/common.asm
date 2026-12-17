; Общая память: запуск, вызовы между банками, состояние строки ввода.
; Область BASIC-программ: банки 128..250, строки — 251..254, стек вызовов — 255.
; Банк 9 — вывод, банк 10 — переменные, банк 11 — стек выражений.
STACK_BANK equ 255
LINE_MAX equ 48
VIEW_W equ 11
; Строковые переменные: 4 банка по 8 слотов, слот 16 байт (длина + 15 символов).
STR_BANK0 equ 251
STR_BANK1 equ 252
STR_BANK2 equ 253
STR_BANK3 equ 254
STR_BUF_BANK equ 254
STR_ACC_ADDR equ 0xA0
STR_TERM_ADDR equ 0xB0
STR_MAX_LEN equ 15
jmp main

; a = целевой банк, b = целевой адрес, c = адрес возврата в банке вызывающего
do_call:
  ld d, 0x3F
  st a, call_tmp
  ldi a, STACK_BANK
  st a, 0x3F
  ld a, call_sp
  st d, a
  inc a
  st c, a
  inc a
  st a, call_sp
  ld a, call_tmp
  st a, 0x3F
  jmp b
do_return:
  ld a, call_sp
  dec a
  dec a
  st a, call_sp
  ldi b, STACK_BANK
  st b, 0x3F
  ld b, a
  inc a
  ld c, a
  st b, 0x3F
  jmp c

; Состояние редактора строки.
line_len db 0
cursor_pos db 0
view_start db 0
key_char db 0
call_sp db 128
call_tmp db 0

; Состояние интерпретатора.
line_no db 0,0
line_bank db 0
free_bytes db 0,0
expr_acc db 0,0
expr_tmp db 0,0
parse_pos db 0
op_char db 0
error db 0
running db 0

; Адреса 3A..3F — порты ввода-вывода; под данные их использовать нельзя.
portpad db 0,0,0,0,0,0

; Буфер текущей строки (максимум 48 символов).
line_buf db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; Аргументы и заглушки для доступа к банкам памяти.
; bank_addr — адрес/индекс, bank_val — значение/символ.
; Эти же переменные используются как аргументы вспомогательных процедур;
; одновременно с доступом к банкам они не заняты.
bank_addr db 0
bank_val db 0
bank_read_stub:
  ld d, bank_addr
  ld a, d
  st a, bank_val
  jmp do_return
bank_write_stub:
  ld d, bank_addr
  ld a, bank_val
  st a, d
  jmp do_return
