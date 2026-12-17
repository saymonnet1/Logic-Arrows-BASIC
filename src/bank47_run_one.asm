.bank 47
; Найти, загрузить и выполнить одну строку программы.
run_one_line:
  ldi a, 13
  ldi b, find_next_line
  ldi c, rou_after_find
  jmp do_call
rou_after_find:
  ld a, line_bank
  test a
  jz rou_done
  ldi a, 17
  ldi b, program_load_line
  ldi c, rou_after_load
  jmp do_call
rou_after_load:
  ldi a, 14
  ldi b, show_line
  ldi c, rou_after_show
  jmp do_call
rou_after_show:
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, rou_after_prefix
  jmp do_call
rou_after_prefix:
  ldi a, 37
  ldi b, execute_statement
  ldi c, rou_done
  jmp do_call
rou_done:
  jmp do_return
