.bank 2
draw_screen:
  ldi a, 0x0C
  st a, 0x3C
  ldi a, 4
  ldi b, print_status
  ldi c, ds_status
  jmp do_call
ds_status:
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 4
  ldi b, print_hello
  ldi c, ds_hello
  jmp do_call
ds_hello:
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 8
  ldi b, draw_input_line
  ldi c, ds_input
  jmp do_call
ds_input:
  jmp do_return
