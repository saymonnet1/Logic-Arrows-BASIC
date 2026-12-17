.bank 83
; Решить по результату сравнения и знаку шага: продолжить цикл или пропустить.
for_decide:
  ld a, expr_acc+1
  test a
  jns fd_positive
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz fd_skip
  jmp fd_execute
fd_positive:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz fd_skip
fd_execute:
  ldi a, 48
  ldi b, for_push
  ldi c, fd_done
  jmp do_call
fd_skip:
  ldi a, 79
  ldi b, find_matching_next
  ldi c, fd_done
  jmp do_call
fd_done:
  jmp do_return
