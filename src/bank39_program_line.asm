.bank 39
; Разбор номера строки программы и проверка диапазона.
program_line_entry:
  ldi a, 27
  ldi b, parse_number
  ldi c, ple_after_num
  jmp do_call
ple_after_num:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
  ld a, line_no
  ld b, line_no+1
  or a, b
  test a
  jz ple_bad
  ld a, line_no+1
  ldi b, 0x27
  cmp a, b
  jc ple_range_ok
  jnz ple_bad
  ld a, line_no
  ldi b, 0x0F
  cmp a, b
  jc ple_range_ok
  jz ple_range_ok
  jmp ple_bad
ple_range_ok:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ple_commit
  jmp do_call
ple_commit:
  ldi a, 43
  ldi b, program_line_commit
  ldi c, ple_done
  jmp do_call
ple_bad:
  ldi a, 1
  st a, error
ple_done:
  jmp do_return
