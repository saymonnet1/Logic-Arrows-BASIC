.bank 100
fx_sp db 0
fx_stack db 0,0,0,0,0,0,0,0
; Разобрать аргумент функции и выбрать её реализацию.
func_exec:
  ld a, fx_sp
  ldi b, 8
  cmp a, b
  jc fx_push_ok
  jmp fx_error
fx_push_ok:
  ld a, op_char
  ld b, fx_sp
  ldi c, fx_stack
  add b, c
  st a, b
  ld a, fx_sp
  inc a
  st a, fx_sp
  ldi a, 104
  ldi b, func_argument
  ldi c, fx_after_arg
  jmp do_call
fx_after_arg:
  ld a, error
  test a
  jnz fx_done
  ld a, fx_sp
  dec a
  st a, fx_sp
  ld b, fx_sp
  ldi c, fx_stack
  add b, c
  ld a, b
  ldi b, 0
  cmp a, b
  jz fx_abs
  ldi b, 1
  cmp a, b
  jz fx_int
  ldi b, 2
  cmp a, b
  jz fx_sgn
  jmp fx_sqr
fx_abs:
  ldi a, 104
  ldi b, fn_abs
  ldi c, fx_done
  jmp do_call
fx_int:
  ldi a, 104
  ldi b, fn_int
  ldi c, fx_done
  jmp do_call
fx_sgn:
  ldi a, 104
  ldi b, fn_sgn
  ldi c, fx_done
  jmp do_call
fx_sqr:
  ldi a, 101
  ldi b, fn_sqr
  ldi c, fx_done
  jmp do_call
fx_error:
  ldi a, 1
  st a, error
fx_done:
  jmp do_return
