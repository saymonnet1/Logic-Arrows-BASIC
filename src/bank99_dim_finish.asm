.bank 99
; Завершить DIM: проверить ')' и вызвать array_dim.
dim_finish:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, df_after_skip1
  jmp do_call
df_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc df_have_close
  jmp df_error
df_have_close:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz df_close_ok
  jmp df_error
df_close_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, df_after_close
  jmp do_call
df_after_close:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc df_error
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 94
  ldi b, array_dim
  ldi c, df_done
  jmp do_call
df_error:
  ldi a, 1
  st a, error
df_done:
  jmp do_return

sec_char db 0
; Проверить ожидаемый символ (key_char), пропуская пробелы, и съесть его.
sf_expect_char:
  ld a, key_char
  st a, sec_char
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sec_after_skip
  jmp do_call
sec_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc sec_error
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ld b, sec_char
  cmp a, b
  jnz sec_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
sec_error:
  ldi a, 1
  st a, error
  jmp do_return
