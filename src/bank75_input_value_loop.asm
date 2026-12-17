.bank 75
ivl_count db 0
ivl_idx db 0
; Разобрать строку INPUT и присвоить значения переменным.
input_value_loop:
  ld a, key_char
  st a, ivl_count
  clr a
  st a, ivl_idx
ivl_loop:
  ld a, ivl_idx
  ld b, ivl_count
  cmp a, b
  jc ivl_have
  jmp ivl_final
ivl_have:
  ld a, ivl_idx
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ldi a, 73
  ldi b, bank_read_stub
  ldi c, ivl_after_target
  jmp do_call
ivl_after_target:
  ld a, bank_val
  st a, key_char
  ldi a, 69
  ldi b, input_parse_value
  ldi c, ivl_after_value
  jmp do_call
ivl_after_value:
  ld a, error
  test a
  jnz ivl_done
  ld a, ivl_idx
  inc a
  st a, ivl_idx
  ld a, ivl_idx
  ld b, ivl_count
  cmp a, b
  jc ivl_need_comma
  jmp ivl_final
ivl_need_comma:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ivl_after_comma_skip
  jmp do_call
ivl_after_comma_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ivl_comma_have
  jmp ivl_error
ivl_comma_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 44
  cmp a, b
  jz ivl_comma
  jmp ivl_error
ivl_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ivl_loop
ivl_final:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ivl_after_final_skip
  jmp do_call
ivl_after_final_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ivl_error
  jmp ivl_done
ivl_error:
  ldi a, 1
  st a, error
ivl_done:
  jmp do_return
