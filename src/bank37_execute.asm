.bank 37
ex_var db 0
ex_start db 0

execute_statement:
  ld a, parse_pos
  st a, ex_start
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc ex_letter
  jmp ex_dispatch
ex_letter:
  st a, ex_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ex_after_first
  jmp do_call
ex_after_first:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ex_check_eq
  jmp ex_restore_dispatch
ex_check_eq:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jnz ex_restore_dispatch
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, ex_var
  st a, key_char
  ldi a, 50
  ldi b, eval_assignment
  ldi c, ex_done
  jmp do_call
ex_restore_dispatch:
  ld a, ex_start
  st a, parse_pos
ex_dispatch:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "C"
  cmp a, b
  jz ex_cls
  ldi a, 60
  ldi b, dispatch_command
  ldi c, ex_done
  jmp do_call
ex_cls:
  ldi a, 72
  ldi b, cls_command
  ldi c, ex_done
  jmp do_call
ex_done:
  jmp do_return
