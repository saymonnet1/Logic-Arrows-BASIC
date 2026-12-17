.bank 49
; Цикл PRINT: элементы, разделители, перевод строки.
print_loop:
pml_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pml_after_skip
  jmp do_call
pml_after_skip:
  ld a, error
  test a
  jnz pml_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pml_have
  jmp pml_end
pml_have:
  ldi a, 40
  ldi b, print_item
  ldi c, pml_after_item
  jmp do_call
pml_after_item:
  ld a, error
  test a
  jnz pml_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pml_after_skip2
  jmp do_call
pml_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pml_sep
  jmp pml_end
pml_sep:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 59
  cmp a, b
  jz pml_semi
  ldi b, 44
  cmp a, b
  jz pml_comma
  jmp pml_error
pml_semi:
  ldi a, 1
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pml_loop
pml_comma:
  clr a
  st a, view_start
  ldi a, 32
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pml_after_comma
  jmp do_call
pml_after_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pml_loop
pml_end:
  ld a, view_start
  test a
  jnz pml_done
  ldi a, 9
  ldi b, out_newline
  ldi c, pml_done
  jmp do_call
pml_done:
  jmp do_return
pml_error:
  ldi a, 1
  st a, error
  jmp do_return
