.bank 3
handle_key:
  ld a, key_char
  ldi b, 0x11
  cmp a, b
  jz hk_left
  ldi b, 0x13
  cmp a, b
  jz hk_right
  ldi b, 0x08
  cmp a, b
  jz hk_back
  ldi b, 0x0A
  cmp a, b
  jz hk_enter
  ldi a, 5
  ldi b, line_insert
  ldi c, hk_after_action
  jmp do_call
hk_left:
  ld a, cursor_pos
  test a
  jz hk_ignore
  dec a
  st a, cursor_pos
  jmp hk_after_action
hk_right:
  ld a, cursor_pos
  ld b, line_len
  cmp a, b
  jc hk_right_inc
  jmp hk_ignore
hk_right_inc:
  inc a
  st a, cursor_pos
  jmp hk_after_action
hk_back:
  ldi a, 6
  ldi b, line_delete
  ldi c, hk_after_action
  jmp do_call
hk_enter:
  ldi a, 36
  ldi b, submit_line
  ldi c, hk_after_submit
  jmp do_call
hk_after_submit:
  ldi a, 2
  ldi b, draw_screen
  ldi c, hk_enter_done
  jmp do_call
hk_enter_done:
  jmp do_return
hk_after_action:
  ; Нормализуем строку сразу при вводе: строчные буквы вне строк
  ; автоматически становятся заглавными.
  ldi a, 34
  ldi b, normalize_line
  ldi c, hk_after_normalize
  jmp do_call
hk_after_normalize:
  ldi a, 7
  ldi b, fix_view
  ldi c, hk_after_view
  jmp do_call
hk_after_view:
  ldi a, 8
  ldi b, draw_input_line
  ldi c, hk_after_draw
  jmp do_call
hk_after_draw:
  jmp do_return
hk_ignore:
  jmp do_return
