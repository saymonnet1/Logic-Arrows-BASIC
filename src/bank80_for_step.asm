.bank 80
f3_var db 0
f3_limit db 0,0
f3_step db 0,0
; Разобрать необязательный STEP и проверить конец строки FOR.
for_parse_step:
  ld a, key_char
  st a, f3_var
  ld a, view_start
  st a, f3_limit
  ld a, bank_val
  st a, f3_limit+1
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f3_have_more
  jmp f3_no_step
f3_have_more:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "S"
  cmp a, b
  jz f3_do_step
  jmp f3_error
f3_do_step:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, f3_after_reset
  jmp do_call
f3_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f3_after_step
  jmp do_call
f3_after_step:
  ld a, error
  test a
  jnz f3_done
  ld a, expr_acc
  st a, f3_step
  ld a, expr_acc+1
  st a, f3_step+1
  jmp f3_check_end
f3_no_step:
  ldi a, 1
  st a, f3_step
  clr a
  st a, f3_step+1
f3_check_end:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f3_error
  ld a, f3_var
  st a, key_char
  ld a, f3_limit
  st a, expr_tmp
  ld a, f3_limit+1
  st a, expr_tmp+1
  ld a, f3_step
  st a, expr_acc
  ld a, f3_step+1
  st a, expr_acc+1
  ldi a, 78
  ldi b, for_setup
  ldi c, f3_done
  jmp do_call
f3_error:
  ldi a, 1
  st a, error
f3_done:
  jmp do_return
