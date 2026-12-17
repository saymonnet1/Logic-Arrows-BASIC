.bank 13
; Служебные данные поиска следующей строки.
pb_bank db 128
pb_best_low db 0xFF
pb_best_high db 0xFF
pb_best_bank db 0

; Найти следующую строку с номером больше line_no.
; При успехе: line_bank = банк строки, line_no = её номер.
; Если строк больше нет: line_bank = 0.
find_next_line:
  ldi a, 128
  st a, pb_bank
  ldi a, 0xFF
  st a, pb_best_low
  st a, pb_best_high
  clr a
  st a, pb_best_bank
fn_loop:
  ld a, pb_bank
  st a, key_char
  ldi a, 14
  ldi b, read_line_info
  ldi c, fn_after_read
  jmp do_call
fn_after_read:
  ld a, expr_tmp
  test a
  jz fn_next
  ; candidate > line_no ?
  ld a, expr_acc+1
  ld b, line_no+1
  cmp a, b
  jc fn_next
  jnz fn_candidate_gt
  ld a, expr_acc
  ld b, line_no
  cmp a, b
  jc fn_next
  jz fn_next
fn_candidate_gt:
  ; candidate < best ?
  ld a, expr_acc+1
  ld b, pb_best_high
  cmp a, b
  jc fn_better
  jnz fn_next
  ld a, expr_acc
  ld b, pb_best_low
  cmp a, b
  jc fn_better
  jmp fn_next
fn_better:
  ld a, expr_acc
  st a, pb_best_low
  ld a, expr_acc+1
  st a, pb_best_high
  ld a, pb_bank
  st a, pb_best_bank
fn_next:
  ld a, pb_bank
  inc a
  st a, pb_bank
  ldi b, 255
  cmp a, b
  jc fn_loop
  ld a, pb_best_bank
  st a, line_bank
  test a
  jz fn_done
  ld a, pb_best_low
  st a, line_no
  ld a, pb_best_high
  st a, line_no+1
fn_done:
  jmp do_return
