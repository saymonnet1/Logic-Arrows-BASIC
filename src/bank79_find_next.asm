.bank 79
ms_depth db 0
; Найти NEXT, соответствующий текущему FOR.
find_matching_next:
  ldi a, 1
  st a, ms_depth
ms_loop:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, ms_after_find
  jmp do_call
ms_after_find:
  ld a, line_bank
  test a
  jz ms_error
  ldi a, 17
  ldi b, program_load_line
  ldi c, ms_after_load
  jmp do_call
ms_after_load:
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, ms_after_prefix
  jmp do_call
ms_after_prefix:
  ldi a, 85
  ldi b, classify_for_next
  ldi c, ms_after_class
  jmp do_call
ms_after_class:
  ld a, op_char
  test a
  jz ms_loop
  ldi b, 1
  cmp a, b
  jz ms_for
  ld a, ms_depth
  dec a
  st a, ms_depth
  test a
  jz ms_done
  jmp ms_loop
ms_for:
  ld a, ms_depth
  inc a
  st a, ms_depth
  jmp ms_loop
ms_error:
  ldi a, 1
  st a, error
ms_done:
  jmp do_return
