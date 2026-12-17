; Общая память: стартовый переход, вызовы между банками и состояние
; строки ввода. Область BASIC-программ: банки 128..254, стек вызовов — 255.
STACK_BANK equ 255
LINE_MAX equ 64
VIEW_W equ 11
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

line_len db 0
cursor_pos db 0
view_start db 0
key_char db 0
call_sp db 128
call_tmp db 0
; Адреса 3A..3F — порты ввода-вывода процессора. Буфер строки должен
; находиться выше них, иначе чтение и запись буфера попадут в клавиатуру,
; терминал или регистр банка. Заполнитель сдвигает line_buf на адрес 0x40.
portpad db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
line_buf db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
