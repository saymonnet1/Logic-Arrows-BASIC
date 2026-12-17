.bank 64
; Обработка THEN после вычисления условия IF.
if_after_condition:
  ld a, cursor_pos
  test a
  jz it_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, it_after_skip1
  jmp do_call
it_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc it_have_then
  jmp it_error
it_have_then:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "T"
  cmp a, b
  jnz it_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, it_after_skip2
  jmp do_call
it_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc it_target
  jmp it_error
it_target:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc it_line
  ldi a, 37
  ldi b, execute_statement
  ldi c, it_done
  jmp do_call
it_line:
  ld a, running
  test a
  jz it_error
  ldi a, 59
  ldi b, resolve_line_target
  ldi c, it_after_target
  jmp do_call
it_after_target:
  ld a, error
  test a
  jnz it_done
  ld a, line_no
  ldi b, 1
  sub a, b
  st a, line_no
  ld a, line_no+1
  ldi b, 0
  sbb a, b
  st a, line_no+1
  jmp it_done
it_error:
  ldi a, 1
  st a, error
it_done:
  jmp do_return
