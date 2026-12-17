.bank 27
pn_value db 0
pn_first db 0

; Разобрать целое число. Первая цифра не требует умножения на 10.
; Остальные шаги используют x*10 = x*2 + x*8 вместо общего умножения.
parse_number:
  clr a
  st a, expr_acc
  st a, expr_acc+1
  ldi a, 1
  st a, pn_first
pn_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pn_have
  jmp do_return
pn_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  st a, pn_value
  ldi b, 10
  cmp a, b
  jc pn_digit
  jmp do_return
pn_digit:
  ld a, pn_first
  test a
  jz pn_accum
  ld a, pn_value
  st a, expr_acc
  clr a
  st a, pn_first
  jmp pn_advance
pn_accum:
  ; expr_acc = x*2
  ld a, expr_acc
  shl a
  st a, expr_acc
  ld a, expr_acc+1
  rcl a
  st a, expr_acc+1
  ; expr_tmp = x*2; затем два сдвига дают x*8
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi c, 2
pn_shift2:
  ld a, expr_tmp
  shl a
  st a, expr_tmp
  ld a, expr_tmp+1
  rcl a
  st a, expr_tmp+1
  dec c
  jnz pn_shift2
  ; expr_acc = x*2 + x*8
  ld a, expr_acc
  ld b, expr_tmp
  add a, b
  st a, expr_acc
  ld a, expr_acc+1
  ld b, expr_tmp+1
  adc a, b
  st a, expr_acc+1
  ; + digit
  ld a, expr_acc
  ld b, pn_value
  add a, b
  st a, expr_acc
  ld a, expr_acc+1
  ldi b, 0
  adc a, b
  st a, expr_acc+1
pn_advance:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pn_loop
