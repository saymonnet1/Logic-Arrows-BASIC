.bank 72
; CLS: очистить область вывода и перерисовать экран.
cls_command:
  ldi a, 9
  ldi b, out_clear
  ldi c, cls_after_clear
  jmp do_call
cls_after_clear:
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, cls_done
  jmp do_call
cls_done:
  jmp do_return
