.bank 70
ir_count db 0
; INPUT: показать приглашение, прочитать строку и передать её в банк 75.
input_read_values:
  ld a, key_char
  st a, ir_count
  test a
  jnz ir_prompt
  jmp ir_error
ir_prompt:
  ldi a, 68
  ldi b, read_input_line
  ldi c, ir_after_read
  jmp do_call
ir_after_read:
  clr a
  st a, parse_pos
  ld a, line_len
  test a
  jz ir_prep_spaces
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "?"
  cmp a, b
  jnz ir_prep_spaces
  ld a, parse_pos
  inc a
  st a, parse_pos
ir_prep_spaces:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ir_start_loop
  jmp do_call
ir_start_loop:
  ld a, ir_count
  st a, key_char
  ldi a, 75
  ldi b, input_value_loop
  ldi c, ir_done
  jmp do_call
ir_error:
  ldi a, 1
  st a, error
ir_done:
  jmp do_return
