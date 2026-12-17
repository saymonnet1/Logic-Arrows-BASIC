.bank 9
; Буфер вывода: две строки по 11 символов. 12-й столбец оставлен под курсор.
out_row0 db 32,32,32,32,32,32,32,32,32,32,32
out_row1 db 32,32,32,32,32,32,32,32,32,32,32
out_pos db 0

; Сдвинуть нижнюю строку вывода вверх и очистить нижнюю.
out_scroll:
  ldi a, out_row1
  ldi b, out_row0
  ldi c, 11
os_copy:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz os_copy
  ldi a, out_row1
  ldi c, 11
  ldi d, 32
os_clear:
  st d, a
  inc a
  dec c
  jnz os_clear
  ldi a, 11
  st a, out_pos
  jmp do_return

; Вывести символ из common bank_val.
out_char:
  ld a, out_pos
  ldi b, 22
  cmp a, b
  jc oc_write
  ldi a, 9
  ldi b, out_scroll
  ldi c, oc_scrolled
  jmp do_call
oc_scrolled:
oc_write:
  ld b, out_pos
  ldi a, out_row0
  add a, b
  ld d, bank_val
  st d, a
  ld a, out_pos
  inc a
  st a, out_pos
  jmp do_return

; Переход на новую строку вывода.
out_newline:
  ld a, out_pos
  ldi b, 11
  cmp a, b
  jc on_blank
  jz on_done
  ldi a, 9
  ldi b, out_scroll
  ldi c, on_done
  jmp do_call
on_blank:
  ldi a, 11
  st a, out_pos
on_done:
  jmp do_return

; Очистить буфер вывода.
out_clear:
  ldi a, out_row0
  ldi c, 22
  ldi d, 32
ocl_loop:
  st d, a
  inc a
  dec c
  jnz ocl_loop
  clr a
  st a, out_pos
  jmp do_return
