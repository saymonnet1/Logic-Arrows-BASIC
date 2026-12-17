.bank 12
; Служебное состояние отрисовки области вывода.
do_count db 0

; Отрисовать две строки из банка 9 (адреса 0x80 и 0x8B) с переводами строк.
draw_output:
  ldi a, 0x80
  st a, bank_addr
  ldi a, 12
  ldi b, draw_row
  ldi c, dro_ret1
  jmp do_call
dro_ret1:
  ldi a, 0x8B
  st a, bank_addr
  ldi a, 12
  ldi b, draw_row
  ldi c, dro_ret2
  jmp do_call
dro_ret2:
  jmp do_return

; Вывести 11 символов из банка 9 по адресу bank_addr и перевод строки.
draw_row:
  ldi a, 11
  st a, do_count
dr_loop:
  ldi a, 9
  ldi b, bank_read_stub
  ldi c, dr_after
  jmp do_call
dr_after:
  ld a, bank_val
  st a, 0x3C
  ld a, do_count
  dec a
  st a, do_count
  jz dr_newline
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp dr_loop
dr_newline:
  ldi a, 0x0A
  st a, 0x3C
  jmp do_return
