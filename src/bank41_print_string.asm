.bank 41
; Вывести строковый литерал; parse_pos указывает на первую кавычку.
print_string_item:
  ld a, parse_pos
  inc a
  st a, parse_pos
psi_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc psi_have
  jmp psi_error
psi_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz psi_close
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, psi_after
  jmp do_call
psi_after:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp psi_loop
psi_close:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
psi_error:
  ldi a, 1
  st a, error
  jmp do_return
