.bank 59
; Разобрать номер строки после GOTO/GOSUB/THEN и проверить, что строка есть.
; Результат: line_no = номер строки, error=1 при ошибке.
resolve_line_target:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rlt_after_skip
  jmp do_call
rlt_after_skip:
  ldi a, 27
  ldi b, parse_number
  ldi c, rlt_after_num
  jmp do_call
rlt_after_num:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
  ld a, line_no
  ld b, line_no+1
  or a, b
  test a
  jz rlt_bad
  ld a, line_no+1
  ldi b, 0x27
  cmp a, b
  jc rlt_range_ok
  jnz rlt_bad
  ld a, line_no
  ldi b, 0x0F
  cmp a, b
  jc rlt_range_ok
  jz rlt_range_ok
  jmp rlt_bad
rlt_range_ok:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, rlt_after_find
  jmp do_call
rlt_after_find:
  ld a, line_bank
  test a
  jz rlt_bad
  ld a, expr_tmp
  test a
  jz rlt_bad
  jmp do_return
rlt_bad:
  ldi a, 1
  st a, error
  jmp do_return
