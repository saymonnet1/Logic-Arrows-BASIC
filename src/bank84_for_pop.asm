.bank 84
; Снять/очистить стек FOR (данные стека остаются в банке 48).
for_pop:
  ldi a, for_ptr
  st a, bank_addr
  ldi a, 48
  ldi b, bank_read_stub
  ldi c, fp84_after_read
  jmp do_call
fp84_after_read:
  ld a, bank_val
  test a
  jnz fp84_pop_ok
  ldi a, 1
  st a, error
  jmp do_return
fp84_pop_ok:
  ld a, bank_val
  ldi b, 7
  sub a, b
  st a, bank_val
  ldi a, for_ptr
  st a, bank_addr
  ldi a, 48
  ldi b, bank_write_stub
  ldi c, fp84_done
  jmp do_call
fp84_done:
  jmp do_return
for_clear:
  ldi a, for_ptr
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, 48
  ldi b, bank_write_stub
  ldi c, fp84_clear_done
  jmp do_call
fp84_clear_done:
  jmp do_return
