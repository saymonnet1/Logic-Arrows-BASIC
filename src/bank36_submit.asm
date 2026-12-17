.bank 36
; Обработка нажатия Enter: строка программы или прямая команда.
submit_line:
  clr a
  st a, error
  st a, running
  ld a, line_len
  test a
  jz sl_finish
  ldi a, 34
  ldi b, normalize_line
  ldi c, sl_norm
  jmp do_call
sl_norm:
  clr a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sl_skip
  jmp do_call
sl_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sl_have
  jmp sl_finish
sl_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc sl_program
  ldi a, 37
  ldi b, execute_statement
  ldi c, sl_check_error
  jmp do_call
sl_program:
  ldi a, 39
  ldi b, program_line_entry
  ldi c, sl_check_error
  jmp do_call
sl_check_error:
  ld a, error
  test a
  jz sl_finish
  ldi a, 35
  ldi b, report_error
  ldi c, sl_finish
  jmp do_call
sl_finish:
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  st a, line_no
  st a, line_no+1
  st a, running
  ldi a, 14
  ldi b, show_line
  ldi c, sl_done
  jmp do_call
sl_done:
  jmp do_return
