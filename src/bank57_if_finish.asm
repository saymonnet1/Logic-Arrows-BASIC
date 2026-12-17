.bank 57
; Завершить IF: без оператора — проверить ненулевое значение,
; с оператором — разобрать правое выражение и сравнить.
if_finish_operator:
  ld a, view_start
  test a
  jnz ifo_compare
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jz ifo_false
  ldi a, 1
  st a, cursor_pos
  jmp do_return
ifo_false:
  clr a
  st a, cursor_pos
  jmp do_return
ifo_compare:
  ldi a, 11
  ldi b, push_expr
  ldi c, ifo_after_push
  jmp do_call
ifo_after_push:
  ldi a, 55
  ldi b, if_compare_right
  ldi c, ifo_done
  jmp do_call
ifo_done:
  jmp do_return
