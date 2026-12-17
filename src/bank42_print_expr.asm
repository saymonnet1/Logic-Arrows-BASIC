.bank 42
; Вычислить и напечатать выражение в PRINT.
print_expr_item:
  ldi a, 11
  ldi b, stack_reset
  ldi c, pei_reset
  jmp do_call
pei_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, pei_after
  jmp do_call
pei_after:
  ld a, error
  test a
  jnz pei_done
  ldi a, 33
  ldi b, print_int_out
  ldi c, pei_done
  jmp do_call
pei_done:
  jmp do_return

; Завершить разбор числовой функции: пропустить её имя и вызвать аргумент.
; op_char уже содержит идентификатор функции.
function_finish:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ff_after_skip
  jmp do_call
ff_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ff_have
  jmp ff_error
ff_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz ff_paren
  jmp ff_error
ff_paren:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 100
  ldi b, func_exec
  ldi c, ff_done
  jmp do_call
ff_error:
  ldi a, 1
  st a, error
ff_done:
  jmp do_return
