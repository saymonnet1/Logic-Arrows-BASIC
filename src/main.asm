.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 0x05
  st a, 0x3E
  ldi a, 128
  st a, call_sp
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  st a, error
  st a, running
  ldi a, 16
  ldi b, program_clear
  ldi c, main_cleared
  jmp do_call
main_cleared:
  ldi a, 45
  ldi b, array_clear_all
  ldi c, main_arrays_cleared
  jmp do_call
main_arrays_cleared:
  ldi a, 96
  ldi b, str_clear_all
  ldi c, main_strings_cleared
  jmp do_call
main_strings_cleared:
  ldi a, 14
  ldi b, show_line
  ldi c, main_indicator
  jmp do_call
main_indicator:
  ldi a, 2
  ldi b, draw_screen
  ldi c, main_drawn
  jmp do_call
main_drawn:
main_loop:
  ld a, 0x3E
  test a
  jz main_loop
  st a, key_char
  ldi a, 3
  ldi b, handle_key
  ldi c, main_after_key
  jmp do_call
main_after_key:
  jmp main_loop
