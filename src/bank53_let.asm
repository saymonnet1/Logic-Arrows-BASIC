.bank 53
; LET: пропустить пробелы и разобрать lvalue.
let_statement:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ls_after_skip
  jmp do_call
ls_after_skip:
  ldi a, 87
  ldi b, let_assignment
  ldi c, ls_done
  jmp do_call
ls_done:
  jmp do_return
