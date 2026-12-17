.bank 5
; Вставка key_char в позицию курсора, если символ печатный и есть место.
line_insert:
  ld a, key_char
  ldi b, 0x20
  cmp a, b
  jc li_done
  ldi b, 0x7F
  cmp a, b
  jnc li_done
  ld a, line_len
  ldi b, LINE_MAX
  cmp a, b
  jnc li_done
  ld c, line_len
li_shift:
  ld a, cursor_pos
  cmp c, a
  jz li_store
  jc li_done
  ldi a, line_buf
  add a, c
  mov b, a
  dec b
  ld d, b
  st d, a
  dec c
  jmp li_shift
li_store:
  ldi a, line_buf
  add a, c
  ld d, key_char
  st d, a
  ld a, line_len
  inc a
  st a, line_len
  ld a, cursor_pos
  inc a
  st a, cursor_pos
  jmp do_return
li_done:
  jmp do_return
