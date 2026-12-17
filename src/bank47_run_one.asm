.bank 47
rou_loaded_bank db 0
rou_loaded_pos db 0

; Сбросить кэш последней загруженной строки перед RUN.
run_line_cache_clear:
  clr a
  st a, rou_loaded_bank
  st a, rou_loaded_pos
  jmp do_return

; Найти, загрузить и выполнить одну строку программы.
run_one_line:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, rou_after_find
  jmp do_call
rou_after_find:
  ld a, line_bank
  test a
  jz rou_done
  ldi a, 0xFD
  st a, bank_addr
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, rou_after_type
  jmp do_call
rou_after_type:
  ld a, bank_val
  test a
  jnz rou_fast_next
  ld a, line_bank
  ld b, rou_loaded_bank
  cmp a, b
  jnz rou_need_load
  ; Строка уже в line_buf; восстановить начало оператора.
  ld a, rou_loaded_pos
  st a, parse_pos
  jmp rou_show_execute
rou_need_load:
  ldi a, 17
  ldi b, program_load_line
  ldi c, rou_after_load
  jmp do_call
rou_after_load:
  ld a, line_bank
  st a, rou_loaded_bank
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, rou_after_prefix
  jmp do_call
rou_after_prefix:
  ld a, parse_pos
  st a, rou_loaded_pos
rou_show_execute:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  ldi a, 37
  ldi b, execute_statement
  ldi c, rou_after_execute
  jmp do_call
rou_after_execute:
  ld a, op_char
  test a
  jnz rou_done
  clr a
  st a, rou_loaded_bank
  jmp rou_done
rou_fast_next:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  ldi a, 77
  ldi b, next_statement_fast
  ldi c, rou_done
  jmp do_call
rou_done:
  jmp do_return
