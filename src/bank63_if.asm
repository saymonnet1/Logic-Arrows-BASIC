.bank 63
; Начало IF: разобрать левое выражение и передать управление разбору условия.
if_statement:
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, if_after_reset
  jmp do_call
if_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, if_after_left
  jmp do_call
if_after_left:
  ld a, error
  test a
  jnz if_done
  ldi a, 56
  ldi b, if_operator
  ldi c, if_after_operator
  jmp do_call
if_after_operator:
  ld a, error
  test a
  jnz if_done
  ldi a, 64
  ldi b, if_after_condition
  ldi c, if_done
  jmp do_call
if_done:
  jmp do_return
