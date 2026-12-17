.bank 54
; Стек для GOSUB/RETURN: до 16 адресов возврата (номера строк).
gs_stack db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
gs_sp db 0

gosub_push:
  ld a, gs_sp
  ldi b, 16
  cmp a, b
  jc gs_push_ok
  ldi a, 1
  st a, error
  jmp do_return
gs_push_ok:
  ld a, gs_sp
  shl a
  ldi b, gs_stack
  add b, a
  ld a, line_no
  st a, b
  inc b
  ld a, line_no+1
  st a, b
  ld a, gs_sp
  inc a
  st a, gs_sp
  jmp do_return

gosub_pop:
  ld a, gs_sp
  test a
  jnz gs_pop_ok
  ldi a, 1
  st a, error
  jmp do_return
gs_pop_ok:
  dec a
  st a, gs_sp
  shl a
  ldi b, gs_stack
  add b, a
  ld a, b
  st a, line_no
  inc b
  ld a, b
  st a, line_no+1
  jmp do_return

gosub_clear:
  clr a
  st a, gs_sp
  jmp do_return
