.bank 38
; Выполнить программу с первой строки до END, ошибки или конца.
run_program:
  clr a
  st a, error
  st a, line_no
  st a, line_no+1
  ldi a, 1
  st a, running
  ldi a, 54
  ldi b, gosub_clear
  ldi c, rp_after_gosub_clear
  jmp do_call
rp_after_gosub_clear:
  ldi a, 84
  ldi b, for_clear
  ldi c, rp_after_for_clear
  jmp do_call
rp_after_for_clear:
  ldi a, 106
  ldi b, read_reset
  ldi c, rp_after_read_reset
  jmp do_call
rp_after_read_reset:
  ldi a, 19
  ldi b, fn_cache_clear
  ldi c, rp_after_cache_clear
  jmp do_call
rp_after_cache_clear:
  ldi a, 47
  ldi b, run_line_cache_clear
  ldi c, rp_after_line_cache_clear
  jmp do_call
rp_after_line_cache_clear:
rp_loop:
  ldi a, 47
  ldi b, run_one_line
  ldi c, rp_after_line
  jmp do_call
rp_after_line:
  ld a, line_bank
  test a
  jz rp_done
  ld a, error
  test a
  jnz rp_done
  ld a, running
  test a
  jz rp_done
  jmp rp_loop
rp_done:
  clr a
  st a, running
  jmp do_return
