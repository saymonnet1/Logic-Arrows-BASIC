.bank 41
pse_len db 0
pse_idx db 0
; Разобрать строковое выражение и вывести его в терминал.
print_string_expr:
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, pse_after_expr
  jmp do_call
pse_after_expr:
  ld a, error
  test a
  jnz pse_done
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, pse_after_len
  jmp do_call
pse_after_len:
  ld a, bank_val
  st a, pse_len
  clr a
  st a, pse_idx
pse_loop:
  ld a, pse_idx
  ld b, pse_len
  cmp a, b
  jc pse_char
  jmp pse_done
pse_char:
  ld a, pse_idx
  ldi b, STR_ACC_ADDR+1
  add a, b
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, pse_after_read
  jmp do_call
pse_after_read:
  ld a, bank_val
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pse_after_out
  jmp do_call
pse_after_out:
  ld a, pse_idx
  inc a
  st a, pse_idx
  jmp pse_loop
pse_done:
  jmp do_return

; Сохранить введённую строку и проверить, что разобран весь ввод.
string_input_store:
  ld a, error
  test a
  jnz sis_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnz sis_error
  ld a, op_char
  st a, key_char
  ldi a, 86
  ldi b, str_acc_to_var
  ldi c, sis_done
  jmp do_call
sis_error:
  ldi a, 1
  st a, error
sis_done:
  jmp do_return
