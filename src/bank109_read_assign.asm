.bank 109
rva_type db 0
rva_var db 0
rva_sub db 0,0
rva_line db 0,0
rva_bank db 0
; Получить значение DATA и присвоить его цели READ.
read_value_assign:
  ld a, view_start
  st a, rva_type
  ld a, key_char
  st a, rva_var
  ld a, cursor_pos
  st a, rva_sub
  ld a, bank_val
  st a, rva_sub+1
  ld a, line_no
  st a, rva_line
  ld a, line_no+1
  st a, rva_line+1
  ld a, line_bank
  st a, rva_bank
  ldi a, 106
  ldi b, read_next_value
  ldi c, rva_after_fetch
  jmp do_call
rva_after_fetch:
  ld a, error
  test a
  jnz rva_restore
  ld a, rva_type
  test a
  jnz rva_array
  ld a, rva_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, rva_restore
  jmp do_call
rva_array:
  ld a, rva_var
  st a, key_char
  ld a, rva_sub
  st a, expr_tmp
  ld a, rva_sub+1
  st a, expr_tmp+1
  ldi a, 93
  ldi b, array_set
  ldi c, rva_restore
  jmp do_call
rva_restore:
  ld a, rva_line
  st a, line_no
  ld a, rva_line+1
  st a, line_no+1
  ld a, rva_bank
  st a, line_bank
  jmp do_return
