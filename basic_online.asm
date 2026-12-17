; Интерпретатор BASIC для Chubrik v2: вариант для онлайн-компилятора
; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB
; Интерпретатор BASIC для Chubrik v2 (32 КБ), терминал 12×4



; Общая память: стартовый переход, вызовы между банками и состояние
; строки ввода. Область BASIC-программ: банки 128..254, стек вызовов — 255.
STACK_BANK equ 255
LINE_MAX equ 64
VIEW_W equ 11
jmp main

; a = целевой банк, b = целевой адрес, c = адрес возврата в банке вызывающего
do_call:
  ld d, 0x3F
  st a, call_tmp
  ldi a, STACK_BANK
  st a, 0x3F
  ld a, call_sp
  st d, a
  inc a
  st c, a
  inc a
  st a, call_sp
  ld a, call_tmp
  st a, 0x3F
  jmp b
do_return:
  ld a, call_sp
  dec a
  dec a
  st a, call_sp
  ldi b, STACK_BANK
  st b, 0x3F
  ld b, a
  inc a
  ld c, a
  st b, 0x3F
  jmp c

line_len db 0
cursor_pos db 0
view_start db 0
key_char db 0
call_sp db 128
call_tmp db 0
; Адреса 3A..3F — порты ввода-вывода процессора. Буфер строки должен
; находиться выше них, иначе чтение и запись буфера попадут в клавиатуру,
; терминал или регистр банка. Заполнитель сдвигает line_buf на адрес 0x40.
portpad db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
line_buf db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.bank BASIC_BANK_1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 128
  st a, call_sp
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, main_drawn
  jmp do_call
main_drawn:
main_loop:
  ld a, 0x3E
  test a
  jz main_loop
  st a, key_char
  ldi a, 3
  ldi b, handle_key
  ldi c, main_after_key
  jmp do_call
main_after_key:
  jmp main_loop

.bank BASIC_BANK_2
draw_screen:
  ldi a, 0x0C
  st a, 0x3C
  ldi a, 4
  ldi b, print_status
  ldi c, ds_status
  jmp do_call
ds_status:
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 4
  ldi b, print_hello
  ldi c, ds_hello
  jmp do_call
ds_hello:
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 8
  ldi b, draw_input_line
  ldi c, ds_input
  jmp do_call
ds_input:
  jmp do_return

.bank BASIC_BANK_3
handle_key:
  ld a, key_char
  ldi b, 0x11
  cmp a, b
  jz hk_left
  ldi b, 0x13
  cmp a, b
  jz hk_right
  ldi b, 0x08
  cmp a, b
  jz hk_back
  ldi b, 0x0A
  cmp a, b
  jz hk_enter
  ldi a, 5
  ldi b, line_insert
  ldi c, hk_after_action
  jmp do_call
hk_left:
  ld a, cursor_pos
  test a
  jz hk_ignore
  dec a
  st a, cursor_pos
  jmp hk_after_action
hk_right:
  ld a, cursor_pos
  ld b, line_len
  cmp a, b
  jc hk_right_inc
  jmp hk_ignore
hk_right_inc:
  inc a
  st a, cursor_pos
  jmp hk_after_action
hk_back:
  ldi a, 6
  ldi b, line_delete
  ldi c, hk_after_action
  jmp do_call
hk_enter:
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  jmp hk_after_action
hk_after_action:
  ldi a, 7
  ldi b, fix_view
  ldi c, hk_after_view
  jmp do_call
hk_after_view:
  ldi a, 8
  ldi b, draw_input_line
  ldi c, hk_after_draw
  jmp do_call
hk_after_draw:
  jmp do_return
hk_ignore:
  jmp do_return

.bank BASIC_BANK_4
print_status:
  ldi a, status_str
ps_loop:
  ld d, a
  test d
  jz ps_done
  st d, 0x3C
  inc a
  jmp ps_loop
ps_done:
  jmp do_return

print_hello:
  ldi a, hello_str
ph_loop:
  ld d, a
  test d
  jz ph_done
  st d, 0x3C
  inc a
  jmp ph_loop
ph_done:
  jmp do_return

status_str db 79,75,32,70,61,49,54,50,53,54,0
hello_str db 72,69,76,76,79,0

.bank BASIC_BANK_5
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

.bank BASIC_BANK_6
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

.bank BASIC_BANK_7
; Курсор должен оставаться в 11-символьном окне, а текст — видимым.
fix_view:
  ld a, cursor_pos
  ld b, view_start
  cmp a, b
  jnc fv_upper
  st a, view_start
  jmp fv_check_blank
fv_upper:
  sub a, b
  ldi b, VIEW_W
  cmp b, a
  jnc fv_check_blank
  ld a, cursor_pos
  ldi b, VIEW_W
  sub a, b
  st a, view_start
fv_check_blank:
  ld a, view_start
  ld b, line_len
  cmp a, b
  jc fv_done
  ld a, line_len
  ldi b, VIEW_W
  cmp a, b
  jc fv_zero
  sub a, b
  st a, view_start
  jmp fv_done
fv_zero:
  clr a
  st a, view_start
fv_done:
  jmp do_return

.bank BASIC_BANK_8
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
