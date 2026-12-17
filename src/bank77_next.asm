.bank 77
nx_line db 0,0
; NEXT: взять верхний цикл и либо продолжить, либо закрыть его.
next_statement:
  ld a, running
  test a
  jz next_statement_fast
  ldi a, 0xFD
  st a, bank_addr
  ldi a, 1
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, nx_after_mark
  jmp do_call
nx_after_mark:
next_statement_fast:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz nx_error
  ld a, line_no
  st a, nx_line
  ld a, line_no+1
  st a, nx_line+1
  ldi a, 48
  ldi b, for_restore
  ldi c, nx_after_restore
  jmp do_call
nx_after_restore:
  ld a, error
  test a
  jnz nx_done
  ldi a, 81
  ldi b, next_step
  ldi c, nx_after_step
  jmp do_call
nx_after_step:
  ld a, error
  test a
  jnz nx_done
  ld a, op_char
  test a
  jz nx_stop
  jmp nx_done
nx_stop:
  ldi a, 84
  ldi b, for_pop
  ldi c, nx_after_pop
  jmp do_call
nx_after_pop:
  ld a, nx_line
  st a, line_no
  ld a, nx_line+1
  st a, line_no+1
  jmp nx_done
nx_error:
  ldi a, 1
  st a, error
nx_done:
  jmp do_return
