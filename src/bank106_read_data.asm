.bank 106
rd_line db 0,0
rd_bank db 0
rd_pos db 0
; Сбросить указатель чтения DATA.
read_reset:
  clr a
  st a, rd_line
  st a, rd_line+1
  st a, rd_bank
  jmp do_return
; Прочитать очередное значение DATA в expr_acc.
read_next_value:
  ld a, rd_bank
  test a
  jnz rv_have_line
  ld a, rd_line
  st a, line_no
  ld a, rd_line+1
  st a, line_no+1
  ldi a, 107
  ldi b, find_next_data_line
  ldi c, rv_after_find
  jmp do_call
rv_after_find:
  ld a, line_bank
  test a
  jz rv_error
  st a, rd_bank
  ld a, line_no
  st a, rd_line
  ld a, line_no+1
  st a, rd_line+1
  ld a, parse_pos
  st a, rd_pos
  jmp rv_parse
rv_have_line:
  ld a, rd_bank
  st a, line_bank
  ldi a, 17
  ldi b, program_load_line
  ldi c, rv_after_load
  jmp do_call
rv_after_load:
  ld a, rd_pos
  st a, parse_pos
rv_parse:
  ldi a, 28
  ldi b, parse_expr
  ldi c, rv_after_expr
  jmp do_call
rv_after_expr:
  ld a, error
  test a
  jnz rv_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc rv_line_end
rv_maybe_comma:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ","
  cmp a, b
  jz rv_comma
  jmp rv_error
rv_comma:
  ld a, parse_pos
  inc a
  st a, rd_pos
  jmp rv_done
rv_line_end:
  clr a
  st a, rd_bank
  jmp rv_done
rv_error:
  ldi a, 1
  st a, error
rv_done:
  jmp do_return
