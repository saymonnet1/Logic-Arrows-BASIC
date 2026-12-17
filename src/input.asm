.bank 8
draw_input_line:
  ldi a, 0x0D
  st a, 0x3C
  ld a, view_start
  ldi c, VIEW_W
dil_loop:
  ld d, line_len
  cmp a, d
  jc dil_char
  ldi d, 32
  st d, 0x3C
  jmp dil_next
dil_char:
  ldi b, line_buf
  add b, a
  ld d, b
  st d, 0x3C
dil_next:
  inc a
  dec c
  jnz dil_loop
  ld a, cursor_pos
  ld b, view_start
  sub a, b
  ldi b, VIEW_W
  sub b, a
  test b
  jz dil_done
dil_cursor:
  ldi d, 0x11
  st d, 0x3C
  dec b
  jnz dil_cursor
dil_done:
  jmp do_return
