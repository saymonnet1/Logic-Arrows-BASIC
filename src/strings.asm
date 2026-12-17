.bank 4
print_status:
  ldi a, status_str
ps_loop:
  ld d, a
  test d
  jz ps_done
  st d, 0x3C
  inc a
  jmp ps_loop
ps_done:
  jmp do_return

print_hello:
  ldi a, hello_str
ph_loop:
  ld d, a
  test d
  jz ph_done
  st d, 0x3C
  inc a
  jmp ph_loop
ph_done:
  jmp do_return

status_str db 79,75,32,70,61,49,54,50,53,54,0
hello_str db 72,69,76,76,79,0
