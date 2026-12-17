.bank 65
gc_cur_low db 0
gc_cur_high db 0
gc_tgt_low db 0
gc_tgt_high db 0

; GOSUB: запомнить текущую строку, проверить цель и передать управление.
gosub_command:
  ld a, running
  test a
  jz gc_error
  ld a, line_no
  st a, gc_cur_low
  ld a, line_no+1
  st a, gc_cur_high
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  ldi a, 59
  ldi b, resolve_line_target
  ldi c, gc_after_target
  jmp do_call
gc_after_target:
  ld a, error
  test a
  jnz gc_done
  ld a, line_no
  st a, gc_tgt_low
  ld a, line_no+1
  st a, gc_tgt_high
  ld a, gc_cur_low
  st a, line_no
  ld a, gc_cur_high
  st a, line_no+1
  ldi a, 54
  ldi b, gosub_push
  ldi c, gc_after_push
  jmp do_call
gc_after_push:
  ld a, error
  test a
  jnz gc_done
  ld a, gc_tgt_low
  st a, line_no
  ld a, gc_tgt_high
  st a, line_no+1
  ld a, line_no
  ldi b, 1
  sub a, b
  st a, line_no
  ld a, line_no+1
  ldi b, 0
  sbb a, b
  st a, line_no+1
  jmp gc_done
gc_error:
  ldi a, 1
  st a, error
gc_done:
  jmp do_return
