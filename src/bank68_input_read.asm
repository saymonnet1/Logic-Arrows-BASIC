.bank 68
; Показать приглашение и принять строку INPUT до Enter.
read_input_line:
  ldi a, "?"
  st a, line_buf
  ldi a, 32
  st a, line_buf+1
  ldi a, 2
  st a, line_len
  st a, cursor_pos
  clr a
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, ril_after_draw
  jmp do_call
ril_after_draw:
ril_loop:
  ld a, 0x3E
  test a
  jz ril_loop
  ldi b, 0x0A
  cmp a, b
  jz ril_done
  st a, key_char
  ldi a, 3
  ldi b, handle_key
  ldi c, ril_loop
  jmp do_call
ril_done:
  jmp do_return

; Ввод строкового значения: строка начинается с открывающей кавычки,
; поэтому строчные буквы внутри неё не преобразуются в заглавные.
read_string_line:
  ldi a, 34
  st a, line_buf
  ldi a, 1
  st a, line_len
  st a, cursor_pos
  clr a
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, ril_after_draw
  jmp do_call
