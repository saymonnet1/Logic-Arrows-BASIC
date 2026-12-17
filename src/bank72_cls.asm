.bank 72
; CLS: очистить область вывода и перерисовать экран.
cls_command:
  ldi a, 9
  ldi b, out_clear
  ldi c, cls_after_clear
  jmp do_call
cls_after_clear:
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, cls_done
  jmp do_call
cls_done:
  jmp do_return

rnd_seed db 0xE1, 0xAC
; Псевдослучайное число 1..32762 (16-битный LFSR, период 65535).
rnd_next:
  ld a, rnd_seed
  ldi b, 1
  and a, b
  mov c, a
  ld a, rnd_seed+1
  shr a
  st a, rnd_seed+1
  ld a, rnd_seed
  rcr a
  st a, rnd_seed
  mov a, c
  test a
  jz rnd_range
  ld a, rnd_seed+1
  ldi b, 0xB4
  xor a, b
  st a, rnd_seed+1
rnd_range:
  ld a, rnd_seed+1
  ldi b, 0x7F
  and a, b
  ldi b, 0x7F
  cmp a, b
  jnz rnd_add1
  ld a, rnd_seed
  ldi b, 0xFA
  cmp a, b
  jc rnd_add1
  ; value >= 0x7FFA: result = value - 0x7FF9
  ld a, rnd_seed
  ldi b, 0xF9
  sub a, b
  st a, expr_acc
  clr a
  st a, expr_acc+1
  jmp do_return
rnd_add1:
  ld a, rnd_seed
  ldi b, 1
  add a, b
  st a, expr_acc
  ld a, rnd_seed+1
  ldi b, 0x7F
  and a, b
  ldi b, 0
  adc a, b
  st a, expr_acc+1
  jmp do_return
