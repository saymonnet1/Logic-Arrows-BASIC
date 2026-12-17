.bank 46
; Подготовить строку программы: пропустить номер и пробелы после него.
; Номер строки уже известен из заголовка, поэтому значение здесь не считается.
program_line_prefix:
  clr a
  st a, parse_pos
plp_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_chk
  jmp do_return
plp_chk:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz plp_digits
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_skip1
plp_digits:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_digit
  jmp do_return
plp_digit:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc plp_inc
  jmp plp_skip2
plp_inc:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_digits
plp_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_sp
  jmp do_return
plp_sp:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz plp_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_skip2
plp_done:
  jmp do_return
