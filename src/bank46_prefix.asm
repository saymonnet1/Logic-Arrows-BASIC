.bank 46
; Подготовить строку программы: пропустить номер и пробелы после него.
program_line_prefix:
  clr a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, plp_after_skip1
  jmp do_call
plp_after_skip1:
  ldi a, 27
  ldi b, parse_number
  ldi c, plp_after_num
  jmp do_call
plp_after_num:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, plp_done
  jmp do_call
plp_done:
  jmp do_return
