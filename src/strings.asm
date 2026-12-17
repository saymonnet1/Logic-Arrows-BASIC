.bank 4
; Строка состояния: OK F=<свободная память>.
print_status:
  ldi a, status_prefix
pss_loop:
  ld d, a
  test d
  jz pss_done
  st d, 0x3C
  inc a
  jmp pss_loop
pss_done:
  ld a, free_bytes
  st a, expr_acc
  ld a, free_bytes+1
  st a, expr_acc+1
  ldi a, 32
  ldi b, print_uint_term
  ldi c, pss_ret
  jmp do_call
pss_ret:
  jmp do_return
status_prefix db 79,75,32,70,61,0
