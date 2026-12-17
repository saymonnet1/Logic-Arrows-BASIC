.bank 11
; Стек выражений: запись из трёх байт (операция, левое слово low, high).
expr_stack db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
stack_sp db 0

; Сбросить стек выражений.
stack_reset:
  clr a
  st a, stack_sp
  jmp do_return

; Положить op_char и expr_acc в стек.
push_expr:
  ld a, stack_sp
  ldi b, 30
  cmp a, b
  jnc pe_done
  ldi b, expr_stack
  add b, a
  ld a, op_char
  st a, b
  inc b
  ld a, expr_acc
  st a, b
  inc b
  ld a, expr_acc+1
  st a, b
  ld a, stack_sp
  ldi b, 3
  add a, b
  st a, stack_sp
pe_done:
  jmp do_return

; Снять верхнюю запись: op_char и expr_tmp (левое значение).
pop_expr:
  ld a, stack_sp
  ldi b, 3
  sub a, b
  st a, stack_sp
  ldi b, expr_stack
  add b, a
  ld a, b
  st a, op_char
  inc b
  ld a, b
  st a, expr_tmp
  inc b
  ld a, b
  st a, expr_tmp+1
  jmp do_return
