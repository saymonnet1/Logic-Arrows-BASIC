.bank 45
; NEW: очистить программу, переменные и область вывода.
new_program:
  ldi a, 16
  ldi b, program_clear
  ldi c, np_after_clear
  jmp do_call
np_after_clear:
  ldi a, 10
  ldi b, clear_vars
  ldi c, np_after_vars
  jmp do_call
np_after_vars:
  ldi a, 96
  ldi b, array_clear_all
  ldi c, np_after_arrays
  jmp do_call
np_after_arrays:
  ldi a, 106
  ldi b, read_reset
  ldi c, np_after_read_reset
  jmp do_call
np_after_read_reset:
  ldi a, 9
  ldi b, out_clear
  ldi c, np_done
  jmp do_call
np_done:
  jmp do_return
