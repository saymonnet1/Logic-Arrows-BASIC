.bank 35
er_ptr db 0
err_syntax db 63,83,89,78,84,65,88,0
err_div db 63,68,73,86,47,48,0
err_mem db 63,77,69,77,0
err_other db 63,69,82,82,79,82,0

; Вывести сообщение об ошибке (код в common error) и сбросить error.
report_error:
  ld a, error
  ldi b, 1
  cmp a, b
  jz re_syntax
  ldi b, 2
  cmp a, b
  jz re_div
  ldi b, 3
  cmp a, b
  jz re_mem
  ldi a, err_other
  st a, er_ptr
  jmp re_loop
re_syntax:
  ldi a, err_syntax
  st a, er_ptr
  jmp re_loop
re_div:
  ldi a, err_div
  st a, er_ptr
  jmp re_loop
re_mem:
  ldi a, err_mem
  st a, er_ptr
re_loop:
  ld a, er_ptr
  ld b, a
  test b
  jz re_done
  st b, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, re_after
  jmp do_call
re_after:
  ld a, er_ptr
  inc a
  st a, er_ptr
  jmp re_loop
re_done:
  ldi a, 9
  ldi b, out_newline
  ldi c, re_end
  jmp do_call
re_end:
  clr a
  st a, error
  jmp do_return
