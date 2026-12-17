.bank 111
; Команды на R: RUN и R E ...
dispatch_r2:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc dr_error
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "U"
  cmp a, b
  jz dr_run
  ldi b, "E"
  cmp a, b
  jz dr_re
  jmp dr_error
dr_re:
  ldi a, 110
  ldi b, dispatch_re
  ldi c, dr_done
  jmp do_call
dr_run:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dr_error
  ldi a, 38
  ldi b, run_program
  ldi c, dr_done
  jmp do_call
dr_error:
  ldi a, 1
  st a, error
dr_done:
  jmp do_return

; Определить: переменная/массив (банк 97) или функция (банк 89).
parse_ident:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc idf_error
idf_first_ok:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc idf_variable
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc idf_variable
idf_function:
  ldi a, 89
  ldi b, parse_function
  ldi c, idf_done
  jmp do_call
idf_variable:
  ldi a, 97
  ldi b, parse_scalar_or_array
  ldi c, idf_done
  jmp do_call
idf_error:
  ldi a, 1
  st a, error
idf_done:
  jmp do_return
