.bank 6
; Удаление символа слева от курсора.
line_delete:
  ld a, cursor_pos
  test a
  jz ld_done
  ld c, cursor_pos
ld_loop:
  ld a, line_len
  cmp c, a
  jnc ld_shift_done
  ldi a, line_buf
  add a, c
  mov b, a
  dec b
  ld d, a
  st d, b
  inc c
  jmp ld_loop
ld_shift_done:
  ld a, line_len
  dec a
  st a, line_len
  ld a, cursor_pos
  dec a
  st a, cursor_pos
ld_done:
  jmp do_return
