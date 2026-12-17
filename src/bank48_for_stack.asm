.bank 48
; Стек FOR/NEXT: до 4 вложенных циклов (по 7 байт: переменная, предел, шаг, строка FOR).
for_frames db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
for_ptr db 0

for_push:
  ld a, for_ptr
  ldi b, 28
  cmp a, b
  jc fp_push_ok
  ldi a, 1
  st a, error
  jmp do_return
fp_push_ok:
  ldi b, for_frames
  add b, a
  ld a, key_char
  st a, b
  inc b
  ld a, expr_tmp
  st a, b
  inc b
  ld a, expr_tmp+1
  st a, b
  inc b
  ld a, expr_acc
  st a, b
  inc b
  ld a, expr_acc+1
  st a, b
  inc b
  ld a, line_no
  st a, b
  inc b
  ld a, line_no+1
  st a, b
  ld a, for_ptr
  ldi b, 7
  add a, b
  st a, for_ptr
  jmp do_return

for_restore:
  ld a, for_ptr
  test a
  jnz fp_restore_ok
  ldi a, 1
  st a, error
  jmp do_return
fp_restore_ok:
  ldi b, 7
  sub a, b
  ldi b, for_frames
  add b, a
  ld a, b
  st a, key_char
  inc b
  ld a, b
  st a, expr_tmp
  inc b
  ld a, b
  st a, expr_tmp+1
  inc b
  ld a, b
  st a, expr_acc
  inc b
  ld a, b
  st a, expr_acc+1
  inc b
  ld a, b
  st a, line_no
  inc b
  ld a, b
  st a, line_no+1
  jmp do_return
