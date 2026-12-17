.bank 55
; Разобрать правое выражение, сравнить и выставить условие в cursor_pos.
if_compare_right:
  ldi a, 28
  ldi b, parse_expr
  ldi c, ic_after_right
  jmp do_call
ic_after_right:
  ld a, error
  test a
  jnz ic_done
  ldi a, 11
  ldi b, pop_expr
  ldi c, ic_after_pop
  jmp do_call
ic_after_pop:
  ldi a, 58
  ldi b, cmp_signed
  ldi c, ic_after_cmp
  jmp do_call
ic_after_cmp:
  ld a, view_start
  ldi b, 1
  cmp a, b
  jz ic_eq
  ldi b, 2
  cmp a, b
  jz ic_ne
  ldi b, 3
  cmp a, b
  jz ic_lt
  ldi b, 4
  cmp a, b
  jz ic_gt
  ldi b, 5
  cmp a, b
  jz ic_le
  ; ge
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jnz ic_true
  jmp ic_false
ic_eq:
  ld a, bank_val
  test a
  jz ic_true
  jmp ic_false
ic_ne:
  ld a, bank_val
  test a
  jnz ic_true
  jmp ic_false
ic_lt:
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz ic_true
  jmp ic_false
ic_gt:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz ic_true
  jmp ic_false
ic_le:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jnz ic_true
  jmp ic_false
ic_true:
  ldi a, 1
  st a, cursor_pos
  jmp ic_done
ic_false:
  clr a
  st a, cursor_pos
ic_done:
  jmp do_return
