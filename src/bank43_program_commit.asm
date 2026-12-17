.bank 43
; Записать или удалить строку после разбора номера.
program_line_commit:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plc_store
  jmp plc_delete
plc_store:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, plc_after_find
  jmp do_call
plc_after_find:
  ld a, line_bank
  test a
  jz plc_nomem
  ldi a, 18
  ldi b, program_store_text
  ldi c, plc_after_store
  jmp do_call
plc_after_store:
  ld a, expr_tmp
  test a
  jnz plc_done
  ld a, free_bytes
  ldi b, 0x80
  sub a, b
  st a, free_bytes
  ld a, free_bytes+1
  ldi b, 0
  sbb a, b
  st a, free_bytes+1
  jmp plc_done
plc_nomem:
  ldi a, 3
  st a, error
  jmp plc_done
plc_delete:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, plc_after_find_del
  jmp do_call
plc_after_find_del:
  ld a, line_bank
  test a
  jz plc_done
  ld a, expr_tmp
  test a
  jz plc_done
  ldi a, 19
  ldi b, program_delete_line
  ldi c, plc_done
  jmp do_call
plc_done:
  jmp do_return
