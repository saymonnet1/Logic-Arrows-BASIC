.bank 58
; Сравнить знаковые 16-битные expr_tmp (левое) и expr_acc (правое).
; Результат в bank_val: 0 — равны, 1 — левое меньше, 2 — левое больше.
cmp_signed:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  test a
  jz cs_same
  ; знаки различаются
  ld a, expr_tmp+1
  test a
  jns cs_left_gt
  ldi a, 1
  st a, bank_val
  jmp do_return
cs_left_gt:
  ldi a, 2
  st a, bank_val
  jmp do_return
cs_same:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  cmp a, b
  jc cs_left_lt
  jnz cs_left_gt
  ld a, expr_tmp
  ld b, expr_acc
  cmp a, b
  jc cs_left_lt
  jnz cs_left_gt
  clr a
  st a, bank_val
  jmp do_return
cs_left_lt:
  ldi a, 1
  st a, bank_val
  jmp do_return
