.bank 67
; INPUT: собрать список переменных в банке 74 и принять строку значений.
input_statement:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  clr a
  st a, key_char
in_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_after_skip1
  jmp do_call
in_after_skip1:
  ldi a, 74
  ldi b, input_next_target
  ldi c, in_after_target
  jmp do_call
in_after_target:
  ld a, error
  test a
  jnz in_done
  ld a, view_start
  test a
  jnz in_string
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_after_skip2
  jmp do_call
in_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc in_maybe_comma
  jmp in_read_values
in_maybe_comma:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 44
  cmp a, b
  jz in_comma
  jmp in_error
in_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp in_loop
in_read_values:
  ldi a, 70
  ldi b, input_read_values
  ldi c, in_done
  jmp do_call
in_string:
  ld a, key_char
  ldi b, 1
  cmp a, b
  jnz in_error
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_string_after_skip
  jmp do_call
in_string_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc in_error
  ldi a, 50
  ldi b, string_input
  ldi c, in_done
  jmp do_call
in_error:
  ldi a, 1
  st a, error
in_done:
  jmp do_return
