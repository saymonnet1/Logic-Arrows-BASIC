.bank 44
lp_first db 0
; Вывести программу в буфер вывода.
list_program:
  ldi a, 9
  ldi b, out_clear
  ldi c, lp_start
  jmp do_call
lp_start:
  ldi a, 19
  ldi b, fn_cache_clear
  ldi c, lp_after_cache_clear
  jmp do_call
lp_after_cache_clear:
  ldi a, 1
  st a, lp_first
  clr a
  st a, line_no
  st a, line_no+1
lp_loop:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, lp_after_find
  jmp do_call
lp_after_find:
  ld a, line_bank
  test a
  jz lp_done
  ldi a, 17
  ldi b, program_load_line
  ldi c, lp_after_load
  jmp do_call
lp_after_load:
  ld a, lp_first
  test a
  jnz lp_first_line
  ldi a, 9
  ldi b, out_newline
  ldi c, lp_after_newline
  jmp do_call
lp_after_newline:
lp_first_line:
  clr a
  st a, lp_first
  clr a
  st a, parse_pos
lp_chars:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc lp_have
  jmp lp_loop
lp_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, lp_after_char
  jmp do_call
lp_after_char:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp lp_chars

lp_done:
  jmp do_return
