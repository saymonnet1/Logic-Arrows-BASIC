.bank 32
pr_mode db 0
pr_idx db 0
pr_char db 0
pr_digits db 0,0,0,0,0

; Беззнаковое число expr_acc -> буфер вывода.
print_uint_out:
  clr a
  st a, pr_mode
  jmp pr_uint_core

; Беззнаковое число expr_acc -> терминал (для строки состояния).
print_uint_term:
  ldi a, 1
  st a, pr_mode
  jmp pr_uint_core

; Вывести символ pr_char в выбранный режимом pr_mode поток.
pr_putchar:
  ld a, pr_mode
  test a
  jnz prp_term
  ld a, pr_char
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, prp_done
  jmp do_call
prp_term:
  ld a, pr_char
  st a, 0x3C
prp_done:
  jmp do_return

pr_uint_core:
  clr a
  st a, pr_idx
pr_digit_loop:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 10
  st a, expr_acc
  clr a
  st a, expr_acc+1
  ldi a, 23
  ldi b, math_div
  ldi c, pr_after_div
  jmp do_call
pr_after_div:
  ld a, pr_idx
  ldi b, pr_digits
  add b, a
  ld a, expr_tmp
  st a, b
  ld a, pr_idx
  inc a
  st a, pr_idx
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jnz pr_digit_loop
  ld a, pr_idx
  dec a
  st a, pr_idx
pr_print_loop:
  ld a, pr_idx
  ldi b, pr_digits
  add b, a
  ld a, b
  ldi b, "0"
  add a, b
  st a, pr_char
  ldi a, 32
  ldi b, pr_putchar
  ldi c, pr_after_put
  jmp do_call
pr_after_put:
  ld a, pr_idx
  test a
  jz pr_done
  dec a
  st a, pr_idx
  jmp pr_print_loop
pr_done:
  jmp do_return
