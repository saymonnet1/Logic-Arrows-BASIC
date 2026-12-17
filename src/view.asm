.bank 7
; Курсор должен оставаться в 11-символьном окне, а текст — видимым.
fix_view:
  ld a, cursor_pos
  ld b, view_start
  cmp a, b
  jnc fv_upper
  st a, view_start
  jmp fv_check_blank
fv_upper:
  sub a, b
  ldi b, VIEW_W
  cmp b, a
  jnc fv_check_blank
  ld a, cursor_pos
  ldi b, VIEW_W
  sub a, b
  st a, view_start
fv_check_blank:
  ld a, view_start
  ld b, line_len
  cmp a, b
  jc fv_done
  ld a, line_len
  ldi b, VIEW_W
  cmp a, b
  jc fv_zero
  sub a, b
  st a, view_start
  jmp fv_done
fv_zero:
  clr a
  st a, view_start
fv_done:
  jmp do_return
