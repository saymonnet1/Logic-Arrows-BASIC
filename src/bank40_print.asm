.bank 40
; Напечатать один элемент: строку или выражение.
print_item:
  clr a
  st a, view_start
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz pitem_string
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc pitem_numeric
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc pitem_numeric
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz pitem_string
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "L"
  cmp a, b
  jz pitem_maybe_func
  ldi b, "R"
  cmp a, b
  jz pitem_check_r
  ldi b, "M"
  cmp a, b
  jz pitem_maybe_func
  ldi b, "C"
  cmp a, b
  jz pitem_maybe_func
  jmp pitem_numeric
pitem_check_r:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "N"
  cmp a, b
  jz pitem_numeric
  jmp pitem_maybe_func
pitem_maybe_func:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc pitem_string
pitem_numeric:
  ldi a, 42
  ldi b, print_expr_item
  ldi c, pitem_done
  jmp do_call
pitem_string:
  ldi a, 41
  ldi b, print_string_expr
  ldi c, pitem_done
  jmp do_call
pitem_done:
  jmp do_return
