; Интерпретатор BASIC для Chubrik v2: вариант для онлайн-компилятора
; Input: Assembly · Chubrik v2; Output: Diskette · Chubrik v2 · 32 KB
; Интерпретатор BASIC для Chubrik v2 (32 КБ), терминал 12×4



; Общая память: запуск, вызовы между банками, состояние строки ввода.
; Область BASIC-программ: банки 128..250, строки — 251..254, стек вызовов — 255.
; Банк 9 — вывод, банк 10 — переменные, банк 11 — стек выражений.
STACK_BANK equ 255
LINE_MAX equ 48
VIEW_W equ 11
; Строковые переменные: 4 банка по 8 слотов, слот 16 байт (длина + 15 символов).
STR_BANK0 equ 251
STR_BANK1 equ 252
STR_BANK2 equ 253
STR_BANK3 equ 254
STR_BUF_BANK equ 254
STR_ACC_ADDR equ 0xA0
STR_TERM_ADDR equ 0xB0
STR_MAX_LEN equ 15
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

; Состояние редактора строки.
line_len db 0
cursor_pos db 0
view_start db 0
key_char db 0
call_sp db 128
call_tmp db 0

; Состояние интерпретатора.
line_no db 0,0
line_bank db 0
free_bytes db 0,0
expr_acc db 0,0
expr_tmp db 0,0
parse_pos db 0
op_char db 0
error db 0
running db 0

; Адреса 3A..3F — порты ввода-вывода; под данные их использовать нельзя.
portpad db 0,0,0,0,0,0

; Буфер текущей строки (максимум 48 символов).
line_buf db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; Аргументы и заглушки для доступа к банкам памяти.
; bank_addr — адрес/индекс, bank_val — значение/символ.
; Эти же переменные используются как аргументы вспомогательных процедур;
; одновременно с доступом к банкам они не заняты.
bank_addr db 0
bank_val db 0
bank_read_stub:
  ld d, bank_addr
  ld a, d
  st a, bank_val
  jmp do_return
bank_write_stub:
  ld d, bank_addr
  ld a, bank_val
  st a, d
  jmp do_return

.bank BASIC_BANK_1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 0x05
  st a, 0x3E
  ldi a, 128
  st a, call_sp
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  st a, error
  st a, running
  ldi a, 16
  ldi b, program_clear
  ldi c, main_cleared
  jmp do_call
main_cleared:
  ldi a, 45
  ldi b, array_clear_all
  ldi c, main_arrays_cleared
  jmp do_call
main_arrays_cleared:
  ldi a, 96
  ldi b, str_clear_all
  ldi c, main_strings_cleared
  jmp do_call
main_strings_cleared:
  ldi a, 14
  ldi b, show_line
  ldi c, main_indicator
  jmp do_call
main_indicator:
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
  ldi a, 0x0D
  st a, 0x3C
  ldi a, 4
  ldi b, print_status
  ldi c, ds_status
  jmp do_call
ds_status:
  ldi a, 0x0A
  st a, 0x3C
  ldi a, 12
  ldi b, draw_output
  ldi c, ds_output
  jmp do_call
ds_output:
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
  ldi a, 36
  ldi b, submit_line
  ldi c, hk_after_submit
  jmp do_call
hk_after_submit:
  ldi a, 2
  ldi b, draw_screen
  ldi c, hk_enter_done
  jmp do_call
hk_enter_done:
  jmp do_return
hk_after_action:
  ; Нормализуем строку сразу при вводе: строчные буквы вне строк
  ; автоматически становятся заглавными.
  ldi a, 34
  ldi b, normalize_line
  ldi c, hk_after_normalize
  jmp do_call
hk_after_normalize:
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
; Строка состояния: OK F=<свободная память>.
print_status:
  ldi a, status_prefix
pss_loop:
  ld d, a
  test d
  jz pss_done
  st d, 0x3C
  inc a
  jmp pss_loop
pss_done:
  ld a, free_bytes
  st a, expr_acc
  ld a, free_bytes+1
  st a, expr_acc+1
  ldi a, 32
  ldi b, print_uint_term
  ldi c, pss_ret
  jmp do_call
pss_ret:
  jmp do_return
status_prefix db 79,75,32,70,61,0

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

.bank BASIC_BANK_9
; Буфер вывода: две строки по 11 символов. 12-й столбец оставлен под курсор.
out_row0 db 32,32,32,32,32,32,32,32,32,32,32
out_row1 db 32,32,32,32,32,32,32,32,32,32,32
out_pos db 0

; Сдвинуть нижнюю строку вывода вверх и очистить нижнюю.
out_scroll:
  ldi a, out_row1
  ldi b, out_row0
  ldi c, 11
os_copy:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz os_copy
  ldi a, out_row1
  ldi c, 11
  ldi d, 32
os_clear:
  st d, a
  inc a
  dec c
  jnz os_clear
  ldi a, 11
  st a, out_pos
  jmp do_return

; Вывести символ из common bank_val.
out_char:
  ld a, out_pos
  ldi b, 22
  cmp a, b
  jc oc_write
  ldi a, 9
  ldi b, out_scroll
  ldi c, oc_scrolled
  jmp do_call
oc_scrolled:
oc_write:
  ld b, out_pos
  ldi a, out_row0
  add a, b
  ld d, bank_val
  st d, a
  ld a, out_pos
  inc a
  st a, out_pos
  jmp do_return

; Переход на новую строку вывода.
out_newline:
  ld a, out_pos
  ldi b, 11
  cmp a, b
  jc on_blank
  jz on_done
  ldi a, 9
  ldi b, out_scroll
  ldi c, on_done
  jmp do_call
on_blank:
  ldi a, 11
  st a, out_pos
on_done:
  jmp do_return

; Очистить буфер вывода.
out_clear:
  ldi a, out_row0
  ldi c, 22
  ldi d, 32
ocl_loop:
  st d, a
  inc a
  dec c
  jnz ocl_loop
  clr a
  st a, out_pos
  jmp do_return

.bank BASIC_BANK_10
; 26 переменных A..Z, каждая по два байта (младший, старший).
vars db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; Получить значение переменной: index в common bank_addr -> expr_acc.
get_var:
  ld a, bank_addr
  shl a
  ldi b, vars
  add b, a
  ld a, b
  st a, expr_acc
  inc b
  ld a, b
  st a, expr_acc+1
  jmp do_return

; Записать expr_acc в переменную с индексом bank_addr.
set_var:
  ld a, bank_addr
  shl a
  ldi b, vars
  add b, a
  ld a, expr_acc
  st a, b
  inc b
  ld a, expr_acc+1
  st a, b
  jmp do_return

; Очистить все переменные.
clear_vars:
  ldi b, vars
  ldi c, 52
  clr a
cv_loop:
  st a, b
  inc b
  dec c
  jnz cv_loop
  jmp do_return

.bank BASIC_BANK_11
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

.bank BASIC_BANK_12
; Служебное состояние отрисовки области вывода.
do_count db 0

; Отрисовать две строки из банка 9 (адреса 0x80 и 0x8B) с переводами строк.
draw_output:
  ldi a, 0x80
  st a, bank_addr
  ldi a, 12
  ldi b, draw_row
  ldi c, dro_ret1
  jmp do_call
dro_ret1:
  ldi a, 0x8B
  st a, bank_addr
  ldi a, 12
  ldi b, draw_row
  ldi c, dro_ret2
  jmp do_call
dro_ret2:
  jmp do_return

; Вывести 11 символов из банка 9 по адресу bank_addr и перевод строки.
draw_row:
  ldi a, 11
  st a, do_count
dr_loop:
  ldi a, 9
  ldi b, bank_read_stub
  ldi c, dr_after
  jmp do_call
dr_after:
  ld a, bank_val
  st a, 0x3C
  ld a, do_count
  dec a
  st a, do_count
  jz dr_newline
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp dr_loop
dr_newline:
  ldi a, 0x0A
  st a, 0x3C
  jmp do_return

.bank BASIC_BANK_13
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
  ldi b, 251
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

.bank BASIC_BANK_14
; Показать текущий номер строки на цифровом индикаторе.
show_line:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  jmp do_return

; Прочитать из банка, номер которого лежит в key_char, длину и номер строки.
; Результат: expr_tmp — длина (0 = свободный банк), expr_acc — номер строки.
read_line_info:
  ldi a, 0x82
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_len
  jmp do_call
rli_len:
  ld a, bank_val
  st a, expr_tmp
  test a
  jz rli_done
  ldi a, 0x80
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_low
  jmp do_call
rli_low:
  ld a, bank_val
  st a, expr_acc
  ldi a, 0x81
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rli_high
  jmp do_call
rli_high:
  ld a, bank_val
  st a, expr_acc+1
rli_done:
  jmp do_return

; Прочитать только номер строки из банка key_char в expr_acc.
read_line_number:
  ldi a, 0x80
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rln_low
  jmp do_call
rln_low:
  ld a, bank_val
  st a, expr_acc
  ldi a, 0x81
  st a, bank_addr
  ld a, key_char
  ldi b, bank_read_stub
  ldi c, rln_high
  jmp do_call
rln_high:
  ld a, bank_val
  st a, expr_acc+1
  jmp do_return

.bank BASIC_BANK_15
; Поиск строки с номером line_no. Если её нет, ищется первый свободный банк.
; Результат: line_bank — найденный банк (0 — нет), expr_tmp=1 — совпадение,
; expr_tmp=0 — свободный банк или отсутствие места.
sf_bank db 128
sf_free db 0

find_line_or_free:
  ldi a, 128
  st a, sf_bank
  clr a
  st a, sf_free
sf_loop:
  ld a, sf_bank
  st a, key_char
  ldi a, 14
  ldi b, read_line_info
  ldi c, sf_after
  jmp do_call
sf_after:
  ld a, expr_tmp
  test a
  jnz sf_used
  ld a, sf_free
  test a
  jnz sf_next
  ld a, sf_bank
  st a, sf_free
  jmp sf_next
sf_used:
  ld a, expr_acc+1
  ld b, line_no+1
  cmp a, b
  jnz sf_next
  ld a, expr_acc
  ld b, line_no
  cmp a, b
  jnz sf_next
  ; точное совпадение
  ld a, sf_bank
  st a, line_bank
  ldi a, 1
  st a, expr_tmp
  jmp do_return
sf_next:
  ld a, sf_bank
  inc a
  st a, sf_bank
  ldi b, 251
  cmp a, b
  jc sf_loop
  ld a, sf_free
  st a, line_bank
  clr a
  st a, expr_tmp
  jmp do_return

.bank BASIC_BANK_16
; Очистить программную память: банки 128..250, поле длины = 0.
pc_bank db 128

program_clear:
  ldi a, 0x82
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, 128
  st a, pc_bank
pc_loop:
  ld a, pc_bank
  ldi b, bank_write_stub
  ldi c, pc_next
  jmp do_call
pc_next:
  ld a, pc_bank
  inc a
  st a, pc_bank
  ldi b, 251
  cmp a, b
  jc pc_loop
  ldi a, 0x80
  st a, free_bytes
  ldi a, 0x3D
  st a, free_bytes+1
  clr a
  st a, line_no
  st a, line_no+1
  st a, line_bank
  jmp do_return

.bank BASIC_BANK_17
; Загрузить текст текущей строки (line_bank) в line_buf.
pl_idx db 0

program_load_line:
  ldi a, 0x82
  st a, bank_addr
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, pl_len
  jmp do_call
pl_len:
  ld a, bank_val
  st a, line_len
  ldi a, 0x83
  st a, bank_addr
  clr a
  st a, pl_idx
pl_loop:
  ld a, pl_idx
  ld b, line_len
  cmp a, b
  jc pl_read
  jmp do_return
pl_read:
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, pl_after
  jmp do_call
pl_after:
  ld a, pl_idx
  ldi b, line_buf
  add b, a
  ld a, bank_val
  st a, b
  ld a, pl_idx
  inc a
  st a, pl_idx
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp pl_loop

; Удалить текущую строку, обнулив её длину.
program_delete_line:
  ldi a, 0x82
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, pd_after
  jmp do_call
pd_after:
  ld a, free_bytes
  ldi b, 0x80
  add a, b
  st a, free_bytes
  ld a, free_bytes+1
  ldi b, 0
  adc a, b
  st a, free_bytes+1
  jmp do_return

.bank BASIC_BANK_18
; Временные данные записи/удаления строки.
ps_header db 0,0,0
ps_idx db 0

; Записать текущую строку (line_no, line_buf, line_len) в банк line_bank.
; expr_tmp из поиска: 1 — замена, 0 — новая строка.
program_store_text:
  ld a, line_no
  st a, ps_header
  ld a, line_no+1
  st a, ps_header+1
  ld a, line_len
  st a, ps_header+2
  clr a
  st a, ps_idx
ps_hloop:
  ld a, ps_idx
  ldi b, 3
  cmp a, b
  jc ps_hwrite
  jmp ps_type_clear
ps_hwrite:
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ps_idx
  ldi b, ps_header
  add b, a
  ld a, b
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_hnext
  jmp do_call
ps_hnext:
  ld a, ps_idx
  inc a
  st a, ps_idx
  jmp ps_hloop
ps_type_clear:
  ldi a, 0xFD
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_type_done
  jmp do_call
ps_type_done:
ps_text_start:
  ldi a, 0x83
  st a, bank_addr
  clr a
  st a, ps_idx
ps_tloop:
  ld a, ps_idx
  ld b, line_len
  cmp a, b
  jc ps_twrite
  jmp do_return
ps_twrite:
  ld a, ps_idx
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, ps_tnext
  jmp do_call
ps_tnext:
  ld a, ps_idx
  inc a
  st a, ps_idx
  ld a, bank_addr
  inc a
  st a, bank_addr
  jmp ps_tloop

.bank BASIC_BANK_19
; Быстрый кэш переходов «номер строки → банк следующей строки».
; 8 записей по 4 байта: номер-порог (2), банк (1), резерв (1).
; Признак пустой записи — старший байт ключа 0xFF.
fnc_cache db 0, 0xFF, 0, 0, 0, 0xFF, 0, 0, 0, 0xFF, 0, 0, 0, 0xFF, 0, 0
fnc_key_low db 0
fnc_key_high db 0

; Очистить кэш перед RUN или LIST.
fn_cache_clear:
  ldi a, fnc_cache+1
  ldi c, 4
fnc_clear_loop:
  ldi d, 0xFF
  st d, a
  ldi b, 4
  add a, b
  dec c
  jnz fnc_clear_loop
  jmp do_return

; Найти следующую строку, используя кэш; при промахе — полный поиск.
find_next_line_cached:
  ld a, line_no
  ldi b, 3
  and a, b
  shl a
  shl a
  ldi b, fnc_cache
  add b, a
  ; Проверить ключ записи.
  ld a, b
  ld c, line_no
  cmp a, c
  jnz fnc_miss
  inc b
  ld a, b
  ld c, line_no+1
  cmp a, c
  jnz fnc_miss
  ; Попадание: B указывает на банк следующей строки.
  inc b
  ld a, b
  st a, line_bank
  test a
  jz fnc_done
  st a, key_char
  ldi a, 14
  ldi b, read_line_number
  ldi c, fnc_after_read
  jmp do_call
fnc_after_read:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
fnc_done:
  jmp do_return

fnc_miss:
  ld a, line_no
  st a, fnc_key_low
  ld a, line_no+1
  st a, fnc_key_high
  ldi a, 13
  ldi b, find_next_line
  ldi c, fnc_after_scan
  jmp do_call
fnc_after_scan:
  ; Восстановить адрес записи по сохранённому ключу.
  ld a, fnc_key_low
  ldi b, 3
  and a, b
  shl a
  shl a
  ldi b, fnc_cache
  add b, a
  ld a, fnc_key_low
  st a, b
  inc b
  ld a, fnc_key_high
  st a, b
  inc b
  ld a, line_bank
  st a, b
  jmp do_return

.bank BASIC_BANK_20
; 16-битные целые: expr_acc = expr_tmp + expr_acc.
math_add:
  ld a, expr_tmp
  ld b, expr_acc
  add a, b
  st a, expr_acc
  ld a, expr_tmp+1
  ld b, expr_acc+1
  adc a, b
  st a, expr_acc+1
  jmp do_return

; expr_acc = expr_tmp - expr_acc.
math_sub:
  ld a, expr_tmp
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  ld a, expr_tmp+1
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
  jmp do_return

; expr_acc = -expr_acc.
math_neg:
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
  jmp do_return

.bank BASIC_BANK_21
mm_sign db 0

; expr_acc = expr_tmp * expr_acc (знаковая 16-битная, младшие 16 бит).
math_mul:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  st a, mm_sign
  ; |expr_tmp|
  ld a, expr_tmp+1
  test a
  jns mm_tmp_pos
  clr a
  ld b, expr_tmp
  sub a, b
  st a, expr_tmp
  clr a
  ld b, expr_tmp+1
  sbb a, b
  st a, expr_tmp+1
mm_tmp_pos:
  ; |expr_acc|
  ld a, expr_acc+1
  test a
  jns mm_acc_pos
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
mm_acc_pos:
  ldi a, 22
  ldi b, mul_u16
  ldi c, mm_after
  jmp do_call
mm_after:
  ld a, mm_sign
  test a
  jz mm_done
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
mm_done:
  jmp do_return

.bank BASIC_BANK_22
mu_res db 0,0
mu_count db 0

; Беззнаковое умножение expr_tmp * expr_acc, младшие 16 бит в expr_acc.
mul_u16:
  clr a
  st a, mu_res
  st a, mu_res+1
  ldi a, 16
  st a, mu_count
mu_loop:
  ld a, expr_acc
  ldi b, 1
  and a, b
  test a
  jz mu_no_add
  ld a, mu_res
  ld b, expr_tmp
  add a, b
  st a, mu_res
  ld a, mu_res+1
  ld b, expr_tmp+1
  adc a, b
  st a, mu_res+1
mu_no_add:
  ld a, expr_tmp
  shl a
  st a, expr_tmp
  ld a, expr_tmp+1
  rcl a
  st a, expr_tmp+1
  ld a, expr_acc+1
  shr a
  st a, expr_acc+1
  ld a, expr_acc
  rcr a
  st a, expr_acc
  ld a, mu_count
  dec a
  st a, mu_count
  jnz mu_loop
  ld a, mu_res
  st a, expr_acc
  ld a, mu_res+1
  st a, expr_acc+1
  jmp do_return

.bank BASIC_BANK_23
md_sign db 0

; expr_acc = expr_tmp / expr_acc (знаковое целое, усечение к нулю).
math_div:
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jnz md_nonzero
  ldi a, 2
  st a, error
  clr a
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return
md_nonzero:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  st a, md_sign
  ; |expr_tmp|
  ld a, expr_tmp+1
  test a
  jns md_tmp_pos
  clr a
  ld b, expr_tmp
  sub a, b
  st a, expr_tmp
  clr a
  ld b, expr_tmp+1
  sbb a, b
  st a, expr_tmp+1
md_tmp_pos:
  ; |expr_acc|
  ld a, expr_acc+1
  test a
  jns md_acc_pos
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
md_acc_pos:
  ldi a, 24
  ldi b, div_u16
  ldi c, md_after
  jmp do_call
md_after:
  ld a, md_sign
  test a
  jz md_done
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
md_done:
  jmp do_return

.bank BASIC_BANK_24
dq_rem db 0,0
dq_quot db 0,0
dq_count db 0

; Беззнаковое деление expr_tmp / expr_acc (делитель не равен нулю).
; Восстановительное двоичное деление: (степень:остаток) = (остаток:делимое)
; сдвигается как 32-битное значение, 16 шагов.
div_u16:
  ld a, expr_tmp
  st a, dq_quot
  ld a, expr_tmp+1
  st a, dq_quot+1
  clr a
  st a, dq_rem
  st a, dq_rem+1
  ldi a, 16
  st a, dq_count
dq_loop:
  ; (dq_rem:dq_quot) <<= 1
  ld a, dq_quot
  shl a
  st a, dq_quot
  ld a, dq_quot+1
  rcl a
  st a, dq_quot+1
  ld a, dq_rem
  rcl a
  st a, dq_rem
  ld a, dq_rem+1
  rcl a
  st a, dq_rem+1
  ; if rem >= divisor: rem -= divisor; quotient |= 1
  ld a, dq_rem+1
  ld b, expr_acc+1
  cmp a, b
  jc dq_next
  jnz dq_sub
  ld a, dq_rem
  ld b, expr_acc
  cmp a, b
  jc dq_next
dq_sub:
  ld a, dq_rem
  ld b, expr_acc
  sub a, b
  st a, dq_rem
  ld a, dq_rem+1
  ld b, expr_acc+1
  sbb a, b
  st a, dq_rem+1
  ld a, dq_quot
  ldi b, 1
  or a, b
  st a, dq_quot
dq_next:
  ld a, dq_count
  dec a
  st a, dq_count
  jnz dq_loop
  ld a, dq_quot
  st a, expr_acc
  ld a, dq_quot+1
  st a, expr_acc+1
  ; Остаток остаётся в expr_tmp: им пользуется печать чисел.
  ld a, dq_rem
  st a, expr_tmp
  ld a, dq_rem+1
  st a, expr_tmp+1
  jmp do_return

.bank BASIC_BANK_25
; Разобрать множитель: число, переменную, (выражение), унарный + или -.
parse_factor:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pf_after_skip
  jmp do_call
pf_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pf_have
  jmp pf_error
pf_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz pf_paren
  ldi b, "+"
  cmp a, b
  jz pf_plus
  ldi b, "-"
  cmp a, b
  jz pf_minus
  ; цифра?
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc pf_number
  ; переменная (или ошибка)
  jmp pf_variable
pf_paren:
  ldi a, 30
  ldi b, parse_paren
  ldi c, pf_done
  jmp do_call
pf_plus:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 25
  ldi b, parse_factor
  ldi c, pf_done
  jmp do_call
pf_minus:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 25
  ldi b, parse_factor
  ldi c, pf_minus_after
  jmp do_call
pf_minus_after:
  ldi a, 20
  ldi b, math_neg
  ldi c, pf_done
  jmp do_call
pf_variable:
  ldi a, 111
  ldi b, parse_ident
  ldi c, pf_done
  jmp do_call
pf_number:
  ldi a, 27
  ldi b, parse_number
  ldi c, pf_done
  jmp do_call
pf_error:
  ldi a, 1
  st a, error
  jmp do_return
pf_done:
  jmp do_return

.bank BASIC_BANK_26
; Разобрать терм: множители, умножение и деление.
parse_term:
  ldi a, 25
  ldi b, parse_factor
  ldi c, pt_loop
  jmp do_call
pt_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pt_after_skip
  jmp do_call
pt_after_skip:
  ld a, error
  test a
  jnz pt_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pt_have
  jmp pt_done
pt_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "*"
  cmp a, b
  jz pt_mul
  ldi b, "/"
  cmp a, b
  jz pt_div
  jmp pt_done
pt_mul:
  ldi a, "*"
  st a, op_char
  jmp pt_op_common
pt_div:
  ldi a, "/"
  st a, op_char
pt_op_common:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, push_expr
  ldi c, pt_after_push
  jmp do_call
pt_after_push:
  ldi a, 25
  ldi b, parse_factor
  ldi c, pt_after_rhs
  jmp do_call
pt_after_rhs:
  ldi a, 11
  ldi b, pop_expr
  ldi c, pt_after_pop
  jmp do_call
pt_after_pop:
  ld a, op_char
  ldi b, "*"
  cmp a, b
  jz pt_do_mul
  ldi a, 23
  ldi b, math_div
  ldi c, pt_loop
  jmp do_call
pt_do_mul:
  ldi a, 21
  ldi b, math_mul
  ldi c, pt_loop
  jmp do_call
pt_done:
  jmp do_return

.bank BASIC_BANK_27
pn_value db 0
pn_first db 0

; Разобрать целое число. Первая цифра не требует умножения на 10.
; Остальные шаги используют x*10 = x*2 + x*8 вместо общего умножения.
parse_number:
  clr a
  st a, expr_acc
  st a, expr_acc+1
  ldi a, 1
  st a, pn_first
pn_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pn_have
  jmp do_return
pn_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  st a, pn_value
  ldi b, 10
  cmp a, b
  jc pn_digit
  jmp do_return
pn_digit:
  ld a, pn_first
  test a
  jz pn_accum
  ld a, pn_value
  st a, expr_acc
  clr a
  st a, pn_first
  jmp pn_advance
pn_accum:
  ; expr_acc = x*2
  ld a, expr_acc
  shl a
  st a, expr_acc
  ld a, expr_acc+1
  rcl a
  st a, expr_acc+1
  ; expr_tmp = x*2; затем два сдвига дают x*8
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi c, 2
pn_shift2:
  ld a, expr_tmp
  shl a
  st a, expr_tmp
  ld a, expr_tmp+1
  rcl a
  st a, expr_tmp+1
  dec c
  jnz pn_shift2
  ; expr_acc = x*2 + x*8
  ld a, expr_acc
  ld b, expr_tmp
  add a, b
  st a, expr_acc
  ld a, expr_acc+1
  ld b, expr_tmp+1
  adc a, b
  st a, expr_acc+1
  ; + digit
  ld a, expr_acc
  ld b, pn_value
  add a, b
  st a, expr_acc
  ld a, expr_acc+1
  ldi b, 0
  adc a, b
  st a, expr_acc+1
pn_advance:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pn_loop

.bank BASIC_BANK_28
; Разобрать выражение: термы, сложение и вычитание.
parse_expr:
  ldi a, 26
  ldi b, parse_term
  ldi c, px_loop
  jmp do_call
px_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, px_after_skip
  jmp do_call
px_after_skip:
  ld a, error
  test a
  jnz px_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc px_have
  jmp px_done
px_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "+"
  cmp a, b
  jz px_plus
  ldi b, "-"
  cmp a, b
  jz px_minus
  jmp px_done
px_plus:
  ldi a, "+"
  st a, op_char
  jmp px_op_common
px_minus:
  ldi a, "-"
  st a, op_char
px_op_common:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, push_expr
  ldi c, px_after_push
  jmp do_call
px_after_push:
  ldi a, 26
  ldi b, parse_term
  ldi c, px_after_rhs
  jmp do_call
px_after_rhs:
  ldi a, 11
  ldi b, pop_expr
  ldi c, px_after_pop
  jmp do_call
px_after_pop:
  ld a, op_char
  ldi b, "+"
  cmp a, b
  jz px_do_add
  ldi a, 20
  ldi b, math_sub
  ldi c, px_loop
  jmp do_call
px_do_add:
  ldi a, 20
  ldi b, math_add
  ldi c, px_loop
  jmp do_call
px_done:
  jmp do_return

.bank BASIC_BANK_29
; Пропустить пробелы в line_buf начиная с parse_pos.
skip_spaces:
ss_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ss_have
  jmp do_return
ss_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz ss_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ss_loop
ss_done:
  jmp do_return

.bank BASIC_BANK_30
; Разобрать (выражение). parse_pos указывает на '('.
parse_paren:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 28
  ldi b, parse_expr
  ldi c, pp_after_expr
  jmp do_call
pp_after_expr:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pp_after_skip
  jmp do_call
pp_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pp_have
  jmp pp_error
pp_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jnz pp_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
pp_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_31
; CHR$(n): строка из одного символа.
parse_chr:
  ld a, parse_pos
  ldi b, 3
  add a, b
  ld b, line_len
  cmp a, b
  jc chr_have_dollar
  jmp chr_error
chr_have_dollar:
  ld a, parse_pos
  ldi b, 3
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz chr_name_ok
  jmp chr_error
chr_name_ok:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, "("
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, chr_after_open
  jmp do_call
chr_after_open:
  ld a, error
  test a
  jnz chr_done
  ldi a, 51
  ldi b, sf_num_arg
  ldi c, chr_after_num
  jmp do_call
chr_after_num:
  ld a, error
  test a
  jnz chr_done
  ldi a, ")"
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, chr_after_close
  jmp do_call
chr_after_close:
  ld a, error
  test a
  jnz chr_done
  ld a, expr_acc+1
  test a
  jz chr_ok
  jmp chr_error
chr_ok:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, 1
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, chr_after_len
  jmp do_call
chr_after_len:
  ldi a, STR_TERM_ADDR+1
  st a, bank_addr
  ld a, expr_acc
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, chr_done
  jmp do_call
chr_error:
  ldi a, 1
  st a, error
chr_done:
  jmp do_return

.bank BASIC_BANK_32
pr_mode db 0
pr_idx db 0
pr_char db 0
pr_digits db 0,0,0,0,0

; Беззнаковое число expr_acc -> буфер вывода.
print_uint_out:
  clr a
  st a, pr_mode
  jmp pr_uint_core

; Беззнаковое число expr_acc -> терминал (для строки состояния).
print_uint_term:
  ldi a, 1
  st a, pr_mode
  jmp pr_uint_core

; Вывести символ pr_char в выбранный режимом pr_mode поток.
pr_putchar:
  ld a, pr_mode
  test a
  jnz prp_term
  ld a, pr_char
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, prp_done
  jmp do_call
prp_term:
  ld a, pr_char
  st a, 0x3C
prp_done:
  jmp do_return

pr_uint_core:
  clr a
  st a, pr_idx
pr_digit_loop:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 10
  st a, expr_acc
  clr a
  st a, expr_acc+1
  ldi a, 23
  ldi b, math_div
  ldi c, pr_after_div
  jmp do_call
pr_after_div:
  ld a, pr_idx
  ldi b, pr_digits
  add b, a
  ld a, expr_tmp
  st a, b
  ld a, pr_idx
  inc a
  st a, pr_idx
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jnz pr_digit_loop
  ld a, pr_idx
  dec a
  st a, pr_idx
pr_print_loop:
  ld a, pr_idx
  ldi b, pr_digits
  add b, a
  ld a, b
  ldi b, "0"
  add a, b
  st a, pr_char
  ldi a, 32
  ldi b, pr_putchar
  ldi c, pr_after_put
  jmp do_call
pr_after_put:
  ld a, pr_idx
  test a
  jz pr_done
  dec a
  st a, pr_idx
  jmp pr_print_loop
pr_done:
  jmp do_return

.bank BASIC_BANK_33
; Знаковое число expr_acc -> буфер вывода.
print_int_out:
  ld a, expr_acc+1
  test a
  jns pi_pos
  ldi a, "-"
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pi_after_minus
  jmp do_call
pi_after_minus:
  clr a
  ld b, expr_acc
  sub a, b
  st a, expr_acc
  clr a
  ld b, expr_acc+1
  sbb a, b
  st a, expr_acc+1
pi_pos:
  ldi a, 32
  ldi b, print_uint_out
  ldi c, pi_done
  jmp do_call
pi_done:
  jmp do_return

.bank BASIC_BANK_34
nl_instr db 0

; Привести буквы вне строковых литералов к верхнему регистру.
; parse_pos используется как индекс и по завершении равен line_len.
normalize_line:
  clr a
  st a, nl_instr
  st a, parse_pos
nl_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc nl_have
  jmp do_return
nl_have:
  ld b, parse_pos
  ldi c, line_buf
  add b, c
  ld a, b
  ldi b, 34
  cmp a, b
  jz nl_toggle
  ld b, nl_instr
  test b
  jnz nl_next
  ldi b, "a"
  cmp a, b
  jc nl_next
  ldi b, 0x20
  sub a, b
  ld d, parse_pos
  ldi b, line_buf
  add b, d
  st a, b
  jmp nl_next
nl_toggle:
  ld a, nl_instr
  ldi b, 1
  xor a, b
  st a, nl_instr
nl_next:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp nl_loop

.bank BASIC_BANK_35
er_ptr db 0
err_syntax db 63,83,89,78,84,65,88,0
err_div db 63,68,73,86,47,48,0
err_mem db 63,77,69,77,0
err_other db 63,69,82,82,79,82,0

; Вывести сообщение об ошибке (код в common error) и сбросить error.
report_error:
  ld a, error
  ldi b, 1
  cmp a, b
  jz re_syntax
  ldi b, 2
  cmp a, b
  jz re_div
  ldi b, 3
  cmp a, b
  jz re_mem
  ldi a, err_other
  st a, er_ptr
  jmp re_loop
re_syntax:
  ldi a, err_syntax
  st a, er_ptr
  jmp re_loop
re_div:
  ldi a, err_div
  st a, er_ptr
  jmp re_loop
re_mem:
  ldi a, err_mem
  st a, er_ptr
re_loop:
  ld a, er_ptr
  ld b, a
  test b
  jz re_done
  st b, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, re_after
  jmp do_call
re_after:
  ld a, er_ptr
  inc a
  st a, er_ptr
  jmp re_loop
re_done:
  ldi a, 9
  ldi b, out_newline
  ldi c, re_end
  jmp do_call
re_end:
  clr a
  st a, error
  jmp do_return

.bank BASIC_BANK_36
; Обработка нажатия Enter: строка программы или прямая команда.
submit_line:
  clr a
  st a, error
  st a, running
  ld a, line_len
  test a
  jz sl_finish
  ldi a, 34
  ldi b, normalize_line
  ldi c, sl_norm
  jmp do_call
sl_norm:
  clr a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sl_skip
  jmp do_call
sl_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sl_have
  jmp sl_finish
sl_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc sl_program
  ldi a, 37
  ldi b, execute_statement
  ldi c, sl_check_error
  jmp do_call
sl_program:
  ldi a, 39
  ldi b, program_line_entry
  ldi c, sl_check_error
  jmp do_call
sl_check_error:
  ld a, error
  test a
  jz sl_finish
  ldi a, 35
  ldi b, report_error
  ldi c, sl_finish
  jmp do_call
sl_finish:
  clr a
  st a, line_len
  st a, cursor_pos
  st a, view_start
  st a, line_no
  st a, line_no+1
  st a, running
  ldi a, 14
  ldi b, show_line
  ldi c, sl_done
  jmp do_call
sl_done:
  jmp do_return

.bank BASIC_BANK_37
ex_start db 0
; Выполнить оператор: сначала попытка присваивания, затем команда.
execute_statement:
  ld a, parse_pos
  st a, ex_start
  ldi a, 50
  ldi b, try_assignment_all
  ldi c, ex_after_try
  jmp do_call
ex_after_try:
  ld a, op_char
  test a
  jnz ex_done
  ld a, ex_start
  st a, parse_pos
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "C"
  cmp a, b
  jz ex_cls
  ldi b, "D"
  cmp a, b
  jz ex_d
  ldi a, 60
  ldi b, dispatch_command
  ldi c, ex_command_done
  jmp do_call
ex_cls:
  ldi a, 72
  ldi b, cls_command
  ldi c, ex_command_done
  jmp do_call
ex_d:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc exd_have
  jmp exd_error
exd_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "I"
  cmp a, b
  jz exd_dim
  ldi b, "A"
  cmp a, b
  jz exd_data
  jmp exd_error
exd_dim:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 90
  ldi b, dim_command
  ldi c, ex_command_done
  jmp do_call
exd_data:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  jmp ex_command_done
exd_error:
  ldi a, 1
  st a, error
ex_command_done:
  clr a
  st a, op_char
ex_done:
  jmp do_return

.bank BASIC_BANK_38
; Выполнить программу с первой строки до END, ошибки или конца.
run_program:
  clr a
  st a, error
  st a, line_no
  st a, line_no+1
  ldi a, 1
  st a, running
  ldi a, 54
  ldi b, gosub_clear
  ldi c, rp_after_gosub_clear
  jmp do_call
rp_after_gosub_clear:
  ldi a, 84
  ldi b, for_clear
  ldi c, rp_after_for_clear
  jmp do_call
rp_after_for_clear:
  ldi a, 106
  ldi b, read_reset
  ldi c, rp_after_read_reset
  jmp do_call
rp_after_read_reset:
  ldi a, 19
  ldi b, fn_cache_clear
  ldi c, rp_after_cache_clear
  jmp do_call
rp_after_cache_clear:
  ldi a, 47
  ldi b, run_line_cache_clear
  ldi c, rp_after_line_cache_clear
  jmp do_call
rp_after_line_cache_clear:
rp_loop:
  ldi a, 47
  ldi b, run_one_line
  ldi c, rp_after_line
  jmp do_call
rp_after_line:
  ld a, line_bank
  test a
  jz rp_done
  ld a, error
  test a
  jnz rp_done
  ld a, running
  test a
  jz rp_done
  jmp rp_loop
rp_done:
  clr a
  st a, running
  jmp do_return

.bank BASIC_BANK_39
; Разбор номера строки программы и проверка диапазона.
program_line_entry:
  ldi a, 27
  ldi b, parse_number
  ldi c, ple_after_num
  jmp do_call
ple_after_num:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
  ld a, line_no
  ld b, line_no+1
  or a, b
  test a
  jz ple_bad
  ld a, line_no+1
  ldi b, 0x27
  cmp a, b
  jc ple_range_ok
  jnz ple_bad
  ld a, line_no
  ldi b, 0x0F
  cmp a, b
  jc ple_range_ok
  jz ple_range_ok
  jmp ple_bad
ple_range_ok:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ple_commit
  jmp do_call
ple_commit:
  ldi a, 43
  ldi b, program_line_commit
  ldi c, ple_done
  jmp do_call
ple_bad:
  ldi a, 1
  st a, error
ple_done:
  jmp do_return

.bank BASIC_BANK_40
; Напечатать один элемент: строку или выражение.
print_item:
  clr a
  st a, view_start
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz pitem_string
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc pitem_numeric
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc pitem_numeric
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz pitem_string
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "L"
  cmp a, b
  jz pitem_maybe_func
  ldi b, "R"
  cmp a, b
  jz pitem_check_r
  ldi b, "M"
  cmp a, b
  jz pitem_maybe_func
  ldi b, "C"
  cmp a, b
  jz pitem_maybe_func
  jmp pitem_numeric
pitem_check_r:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "N"
  cmp a, b
  jz pitem_numeric
  jmp pitem_maybe_func
pitem_maybe_func:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc pitem_string
pitem_numeric:
  ldi a, 42
  ldi b, print_expr_item
  ldi c, pitem_done
  jmp do_call
pitem_string:
  ldi a, 41
  ldi b, print_string_expr
  ldi c, pitem_done
  jmp do_call
pitem_done:
  jmp do_return

.bank BASIC_BANK_41
pse_len db 0
pse_idx db 0
; Разобрать строковое выражение и вывести его в терминал.
print_string_expr:
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, pse_after_expr
  jmp do_call
pse_after_expr:
  ld a, error
  test a
  jnz pse_done
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, pse_after_len
  jmp do_call
pse_after_len:
  ld a, bank_val
  st a, pse_len
  clr a
  st a, pse_idx
pse_loop:
  ld a, pse_idx
  ld b, pse_len
  cmp a, b
  jc pse_char
  jmp pse_done
pse_char:
  ld a, pse_idx
  ldi b, STR_ACC_ADDR+1
  add a, b
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, pse_after_read
  jmp do_call
pse_after_read:
  ld a, bank_val
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pse_after_out
  jmp do_call
pse_after_out:
  ld a, pse_idx
  inc a
  st a, pse_idx
  jmp pse_loop
pse_done:
  jmp do_return

; Сохранить введённую строку и проверить, что разобран весь ввод.
string_input_store:
  ld a, error
  test a
  jnz sis_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnz sis_error
  ld a, op_char
  st a, key_char
  ldi a, 86
  ldi b, str_acc_to_var
  ldi c, sis_done
  jmp do_call
sis_error:
  ldi a, 1
  st a, error
sis_done:
  jmp do_return

.bank BASIC_BANK_42
; Вычислить и напечатать выражение в PRINT.
print_expr_item:
  ldi a, 11
  ldi b, stack_reset
  ldi c, pei_reset
  jmp do_call
pei_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, pei_after
  jmp do_call
pei_after:
  ld a, error
  test a
  jnz pei_done
  ldi a, 33
  ldi b, print_int_out
  ldi c, pei_done
  jmp do_call
pei_done:
  jmp do_return

; Завершить разбор числовой функции: пропустить её имя и вызвать аргумент.
; op_char уже содержит идентификатор функции.
function_finish:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ff_after_skip
  jmp do_call
ff_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ff_have
  jmp ff_error
ff_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz ff_paren
  jmp ff_error
ff_paren:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 100
  ldi b, func_exec
  ldi c, ff_done
  jmp do_call
ff_error:
  ldi a, 1
  st a, error
ff_done:
  jmp do_return

.bank BASIC_BANK_43
; Записать или удалить строку после разбора номера.
program_line_commit:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plc_store
  jmp plc_delete
plc_store:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, plc_after_find
  jmp do_call
plc_after_find:
  ld a, line_bank
  test a
  jz plc_nomem
  ldi a, 18
  ldi b, program_store_text
  ldi c, plc_after_store
  jmp do_call
plc_after_store:
  ld a, expr_tmp
  test a
  jnz plc_done
  ld a, free_bytes
  ldi b, 0x80
  sub a, b
  st a, free_bytes
  ld a, free_bytes+1
  ldi b, 0
  sbb a, b
  st a, free_bytes+1
  jmp plc_done
plc_nomem:
  ldi a, 3
  st a, error
  jmp plc_done
plc_delete:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, plc_after_find_del
  jmp do_call
plc_after_find_del:
  ld a, line_bank
  test a
  jz plc_done
  ld a, expr_tmp
  test a
  jz plc_done
  ldi a, 17
  ldi b, program_delete_line
  ldi c, plc_done
  jmp do_call
plc_done:
  jmp do_return

.bank BASIC_BANK_44
lp_first db 0
; Вывести программу в буфер вывода.
list_program:
  ldi a, 9
  ldi b, out_clear
  ldi c, lp_start
  jmp do_call
lp_start:
  ldi a, 19
  ldi b, fn_cache_clear
  ldi c, lp_after_cache_clear
  jmp do_call
lp_after_cache_clear:
  ldi a, 1
  st a, lp_first
  clr a
  st a, line_no
  st a, line_no+1
lp_loop:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, lp_after_find
  jmp do_call
lp_after_find:
  ld a, line_bank
  test a
  jz lp_done
  ldi a, 17
  ldi b, program_load_line
  ldi c, lp_after_load
  jmp do_call
lp_after_load:
  ld a, lp_first
  test a
  jnz lp_first_line
  ldi a, 9
  ldi b, out_newline
  ldi c, lp_after_newline
  jmp do_call
lp_after_newline:
lp_first_line:
  clr a
  st a, lp_first
  clr a
  st a, parse_pos
lp_chars:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc lp_have
  jmp lp_loop
lp_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, lp_after_char
  jmp do_call
lp_after_char:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp lp_chars

lp_done:
  jmp do_return

.bank BASIC_BANK_45
; NEW: очистить программу, переменные и область вывода.
new_program:
  ldi a, 16
  ldi b, program_clear
  ldi c, np_after_clear
  jmp do_call
np_after_clear:
  ldi a, 10
  ldi b, clear_vars
  ldi c, np_after_vars
  jmp do_call
np_after_vars:
  ldi a, 45
  ldi b, array_clear_all
  ldi c, np_after_arrays
  jmp do_call
np_after_arrays:
  ldi a, 106
  ldi b, read_reset
  ldi c, np_after_read_reset
  jmp do_call
np_after_read_reset:
  ldi a, 96
  ldi b, str_clear_all
  ldi c, np_after_strings
  jmp do_call
np_after_strings:
  ldi a, 9
  ldi b, out_clear
  ldi c, np_done
  jmp do_call
np_done:
  jmp do_return

ac_var db 0
ac_bank db 0
ac_base db 0
; Сбросить все массивы (при NEW и начальной загрузке).
array_clear_all:
  clr a
  st a, ac_var
ac_loop:
  ld a, ac_var
  ldi b, 26
  cmp a, b
  jc ac_have
  jmp do_return
ac_have:
  ld a, ac_var
  shr a
  ldi b, 112
  add a, b
  st a, ac_bank
  ld a, ac_var
  ldi b, 1
  and a, b
  test a
  jz ac_base_zero
  ldi a, 64
  st a, ac_base
  jmp ac_write
ac_base_zero:
  clr a
  st a, ac_base
ac_write:
  ld a, ac_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, ac_bank
  ldi b, bank_write_stub
  ldi c, ac_after_write
  jmp do_call
ac_after_write:
  ld a, ac_var
  inc a
  st a, ac_var
  jmp ac_loop

.bank BASIC_BANK_46
; Подготовить строку программы: пропустить номер и пробелы после него.
; Номер строки уже известен из заголовка, поэтому значение здесь не считается.
program_line_prefix:
  clr a
  st a, parse_pos
plp_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_chk
  jmp do_return
plp_chk:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz plp_digits
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_skip1
plp_digits:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_digit
  jmp do_return
plp_digit:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc plp_inc
  jmp plp_skip2
plp_inc:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_digits
plp_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc plp_sp
  jmp do_return
plp_sp:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 32
  cmp a, b
  jnz plp_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp plp_skip2
plp_done:
  jmp do_return

.bank BASIC_BANK_47
rou_loaded_bank db 0
rou_loaded_pos db 0

; Сбросить кэш последней загруженной строки перед RUN.
run_line_cache_clear:
  clr a
  st a, rou_loaded_bank
  st a, rou_loaded_pos
  jmp do_return

; Найти, загрузить и выполнить одну строку программы.
run_one_line:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, rou_after_find
  jmp do_call
rou_after_find:
  ld a, line_bank
  test a
  jz rou_done
  ldi a, 0xFD
  st a, bank_addr
  ld a, line_bank
  ldi b, bank_read_stub
  ldi c, rou_after_type
  jmp do_call
rou_after_type:
  ld a, bank_val
  test a
  jnz rou_fast_next
  ld a, line_bank
  ld b, rou_loaded_bank
  cmp a, b
  jnz rou_need_load
  ; Строка уже в line_buf; восстановить начало оператора.
  ld a, rou_loaded_pos
  st a, parse_pos
  jmp rou_show_execute
rou_need_load:
  ldi a, 17
  ldi b, program_load_line
  ldi c, rou_after_load
  jmp do_call
rou_after_load:
  ld a, line_bank
  st a, rou_loaded_bank
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, rou_after_prefix
  jmp do_call
rou_after_prefix:
  ld a, parse_pos
  st a, rou_loaded_pos
rou_show_execute:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  ldi a, 37
  ldi b, execute_statement
  ldi c, rou_after_execute
  jmp do_call
rou_after_execute:
  ld a, op_char
  test a
  jnz rou_done
  clr a
  st a, rou_loaded_bank
  jmp rou_done
rou_fast_next:
  ld a, line_no
  st a, 0x3A
  ld a, line_no+1
  st a, 0x3B
  ldi a, 77
  ldi b, next_statement_fast
  ldi c, rou_done
  jmp do_call
rou_done:
  jmp do_return

.bank BASIC_BANK_48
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

.bank BASIC_BANK_49
; Цикл PRINT: элементы, разделители, перевод строки.
print_loop:
pml_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pml_after_skip
  jmp do_call
pml_after_skip:
  ld a, error
  test a
  jnz pml_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pml_have
  jmp pml_end
pml_have:
  ldi a, 40
  ldi b, print_item
  ldi c, pml_after_item
  jmp do_call
pml_after_item:
  ld a, error
  test a
  jnz pml_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, pml_after_skip2
  jmp do_call
pml_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc pml_sep
  jmp pml_end
pml_sep:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 59
  cmp a, b
  jz pml_semi
  ldi b, 44
  cmp a, b
  jz pml_comma
  jmp pml_error
pml_semi:
  ldi a, 1
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pml_loop
pml_comma:
  clr a
  st a, view_start
  ldi a, 32
  st a, bank_val
  ldi a, 9
  ldi b, out_char
  ldi c, pml_after_comma
  jmp do_call
pml_after_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp pml_loop
pml_end:
  ld a, view_start
  test a
  jnz pml_done
  ldi a, 9
  ldi b, out_newline
  ldi c, pml_done
  jmp do_call
pml_done:
  jmp do_return
pml_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_50
ta_mode db 0
; Выбрать строковое или числовое присваивание.
try_assignment_all:
  clr a
  st a, ta_mode
  jmp ta_common
let_assignment_all:
  ldi a, 1
  st a, ta_mode
ta_common:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc ta_not_string
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc ta_not_string
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jnz ta_not_string
  ldi a, 95
  ldi b, string_assignment
  ldi c, ta_done
  jmp do_call
ta_not_string:
  ld a, ta_mode
  test a
  jnz ta_let
  ldi a, 87
  ldi b, try_assignment
  ldi c, ta_done
  jmp do_call
ta_let:
  ldi a, 87
  ldi b, let_assignment
  ldi c, ta_done
  jmp do_call
ta_done:
  jmp do_return

; Ввод строки для INPUT A$: op_char = индекс переменной.
string_input:
  ldi a, 68
  ldi b, read_string_line
  ldi c, si_after_read
  jmp do_call
si_after_read:
  ld a, line_len
  ldi b, line_buf
  add b, a
  inc a
  st a, line_len
  ldi a, 34
  st a, b
  clr a
  st a, parse_pos
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, si_after_expr
  jmp do_call
si_after_expr:
  ldi a, 41
  ldi b, string_input_store
  ldi c, si_done
  jmp do_call
si_done:
  jmp do_return

.bank BASIC_BANK_51
; Команды на L: LET или LIST.
dispatch_l:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc dcl_have
  jmp dcl_error
dcl_have:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "E"
  cmp a, b
  jz dcl_let
  ldi b, "I"
  cmp a, b
  jz dcl_list
  jmp dcl_error
dcl_let:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dcl_let_skip
  jmp do_call
dcl_let_skip:
  ldi a, 50
  ldi b, let_assignment_all
  ldi c, dcl_done
  jmp do_call
dcl_list:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dcl_error
  ldi a, 44
  ldi b, list_program
  ldi c, dcl_done
  jmp do_call
dcl_error:
  ldi a, 1
  st a, error
dcl_done:
  jmp do_return

; Разобрать числовой аргумент строковой функции.
sf_num_arg:
  ldi a, 11
  ldi b, stack_reset
  ldi c, sna_after_reset
  jmp do_call
sna_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, sna_done
  jmp do_call
sna_done:
  jmp do_return

.bank BASIC_BANK_52
sc_src_bank db 0
sc_src_addr db 0
sc_dst_bank db 0
sc_dst_addr db 0
sc_len db 0

; Копировать строку: key_char=src bank, cursor_pos=src addr,
; op_char=dst bank, bank_val=dst addr.
str_copy:
  ld a, key_char
  st a, sc_src_bank
  ld a, cursor_pos
  st a, sc_src_addr
  ld a, op_char
  st a, sc_dst_bank
  ld a, bank_val
  st a, sc_dst_addr
  ld a, sc_src_addr
  st a, bank_addr
  ld a, sc_src_bank
  ldi b, bank_read_stub
  ldi c, sc_after_len
  jmp do_call
sc_after_len:
  ld a, bank_val
  st a, sc_len
  ld a, sc_dst_addr
  st a, bank_addr
  ld a, sc_len
  st a, bank_val
  ld a, sc_dst_bank
  ldi b, bank_write_stub
  ldi c, sc_after_wlen
  jmp do_call
sc_after_wlen:
  ld a, sc_len
  test a
  jz sc_done
  ld a, sc_src_addr
  inc a
  st a, sc_src_addr
  ld a, sc_dst_addr
  inc a
  st a, sc_dst_addr
sc_loop:
  ld a, sc_src_addr
  st a, bank_addr
  ld a, sc_src_bank
  ldi b, bank_read_stub
  ldi c, sc_after_read
  jmp do_call
sc_after_read:
  ld a, sc_dst_addr
  st a, bank_addr
  ld a, sc_dst_bank
  ldi b, bank_write_stub
  ldi c, sc_after_write
  jmp do_call
sc_after_write:
  ld a, sc_src_addr
  inc a
  st a, sc_src_addr
  ld a, sc_dst_addr
  inc a
  st a, sc_dst_addr
  ld a, sc_len
  dec a
  st a, sc_len
  jnz sc_loop
sc_done:
  jmp do_return

.bank BASIC_BANK_53
; Разобрать строковое выражение (сцепление через +) в буфер ACC.
parse_str_expr:
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, se_after_clear
  jmp do_call
se_after_clear:
se_loop:
  ldi a, 125
  ldi b, parse_str_term
  ldi c, se_after_term
  jmp do_call
se_after_term:
  ld a, error
  test a
  jnz se_done
  ldi a, 103
  ldi b, str_append_term_to_acc
  ldi c, se_after_append
  jmp do_call
se_after_append:
  ld a, error
  test a
  jnz se_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, se_after_skip
  jmp do_call
se_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc se_maybe_plus
  jmp se_done
se_maybe_plus:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "+"
  cmp a, b
  jnz se_done
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp se_loop
se_done:
  jmp do_return

.bank BASIC_BANK_54
; Стек для GOSUB/RETURN: до 16 адресов возврата (номера строк).
gs_stack db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
gs_sp db 0

gosub_push:
  ld a, gs_sp
  ldi b, 16
  cmp a, b
  jc gs_push_ok
  ldi a, 1
  st a, error
  jmp do_return
gs_push_ok:
  ld a, gs_sp
  shl a
  ldi b, gs_stack
  add b, a
  ld a, line_no
  st a, b
  inc b
  ld a, line_no+1
  st a, b
  ld a, gs_sp
  inc a
  st a, gs_sp
  jmp do_return

gosub_pop:
  ld a, gs_sp
  test a
  jnz gs_pop_ok
  ldi a, 1
  st a, error
  jmp do_return
gs_pop_ok:
  dec a
  st a, gs_sp
  shl a
  ldi b, gs_stack
  add b, a
  ld a, b
  st a, line_no
  inc b
  ld a, b
  st a, line_no+1
  jmp do_return

gosub_clear:
  clr a
  st a, gs_sp
  jmp do_return

.bank BASIC_BANK_55
; Разобрать правое выражение, сравнить и выставить условие в cursor_pos.
if_compare_right:
  ldi a, 28
  ldi b, parse_expr
  ldi c, ic_after_right
  jmp do_call
ic_after_right:
  ld a, error
  test a
  jnz ic_done
  ldi a, 11
  ldi b, pop_expr
  ldi c, ic_after_pop
  jmp do_call
ic_after_pop:
  ldi a, 58
  ldi b, cmp_signed
  ldi c, ic_after_cmp
  jmp do_call
ic_after_cmp:
  ld a, view_start
  ldi b, 1
  cmp a, b
  jz ic_eq
  ldi b, 2
  cmp a, b
  jz ic_ne
  ldi b, 3
  cmp a, b
  jz ic_lt
  ldi b, 4
  cmp a, b
  jz ic_gt
  ldi b, 5
  cmp a, b
  jz ic_le
  ; ge
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jnz ic_true
  jmp ic_false
ic_eq:
  ld a, bank_val
  test a
  jz ic_true
  jmp ic_false
ic_ne:
  ld a, bank_val
  test a
  jnz ic_true
  jmp ic_false
ic_lt:
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz ic_true
  jmp ic_false
ic_gt:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz ic_true
  jmp ic_false
ic_le:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jnz ic_true
  jmp ic_false
ic_true:
  ldi a, 1
  st a, cursor_pos
  jmp ic_done
ic_false:
  clr a
  st a, cursor_pos
ic_done:
  jmp do_return

.bank BASIC_BANK_56
; Разобрать первый символ оператора сравнения после левого выражения IF.
if_operator:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc io_have
  jmp io_noop
io_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz io_eq
  ldi b, "<"
  cmp a, b
  jz io_lt
  ldi b, ">"
  cmp a, b
  jz io_gt
  jmp io_noop
io_eq:
  ldi a, 1
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_finish
io_lt:
  ldi a, 3
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_tail
io_gt:
  ldi a, 4
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp io_tail
io_noop:
  clr a
  st a, view_start
  jmp io_finish
io_tail:
  ldi a, 66
  ldi b, if_tail_operator
  ldi c, io_done
  jmp do_call
io_finish:
  ldi a, 57
  ldi b, if_finish_operator
  ldi c, io_done
  jmp do_call
io_done:
  jmp do_return

.bank BASIC_BANK_57
; Завершить IF: без оператора — проверить ненулевое значение,
; с оператором — разобрать правое выражение и сравнить.
if_finish_operator:
  ld a, view_start
  test a
  jnz ifo_compare
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jz ifo_false
  ldi a, 1
  st a, cursor_pos
  jmp do_return
ifo_false:
  clr a
  st a, cursor_pos
  jmp do_return
ifo_compare:
  ldi a, 11
  ldi b, push_expr
  ldi c, ifo_after_push
  jmp do_call
ifo_after_push:
  ldi a, 55
  ldi b, if_compare_right
  ldi c, ifo_done
  jmp do_call
ifo_done:
  jmp do_return

.bank BASIC_BANK_58
; Сравнить знаковые 16-битные expr_tmp (левое) и expr_acc (правое).
; Результат в bank_val: 0 — равны, 1 — левое меньше, 2 — левое больше.
cmp_signed:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  xor a, b
  ldi b, 0x80
  and a, b
  test a
  jz cs_same
  ; знаки различаются
  ld a, expr_tmp+1
  test a
  jns cs_left_gt
  ldi a, 1
  st a, bank_val
  jmp do_return
cs_left_gt:
  ldi a, 2
  st a, bank_val
  jmp do_return
cs_same:
  ld a, expr_tmp+1
  ld b, expr_acc+1
  cmp a, b
  jc cs_left_lt
  jnz cs_left_gt
  ld a, expr_tmp
  ld b, expr_acc
  cmp a, b
  jc cs_left_lt
  jnz cs_left_gt
  clr a
  st a, bank_val
  jmp do_return
cs_left_lt:
  ldi a, 1
  st a, bank_val
  jmp do_return

.bank BASIC_BANK_59
; Разобрать номер строки после GOTO/GOSUB/THEN и проверить, что строка есть.
; Результат: line_no = номер строки, error=1 при ошибке.
resolve_line_target:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rlt_after_skip
  jmp do_call
rlt_after_skip:
  ldi a, 27
  ldi b, parse_number
  ldi c, rlt_after_num
  jmp do_call
rlt_after_num:
  ld a, expr_acc
  st a, line_no
  ld a, expr_acc+1
  st a, line_no+1
  ld a, line_no
  ld b, line_no+1
  or a, b
  test a
  jz rlt_bad
  ld a, line_no+1
  ldi b, 0x27
  cmp a, b
  jc rlt_range_ok
  jnz rlt_bad
  ld a, line_no
  ldi b, 0x0F
  cmp a, b
  jc rlt_range_ok
  jz rlt_range_ok
  jmp rlt_bad
rlt_range_ok:
  ldi a, 15
  ldi b, find_line_or_free
  ldi c, rlt_after_find
  jmp do_call
rlt_after_find:
  ld a, line_bank
  test a
  jz rlt_bad
  ld a, expr_tmp
  test a
  jz rlt_bad
  jmp do_return
rlt_bad:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_60
; Диспетчер команд по первой букве (после нормализации).
dispatch_command:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "P"
  cmp a, b
  jz dc_p
  ldi b, "L"
  cmp a, b
  jz dc_l
  ldi b, "R"
  cmp a, b
  jz dc_r
  ldi b, "E"
  cmp a, b
  jz dc_endstop
  ldi b, "N"
  cmp a, b
  jz dc_n
  ldi b, "G"
  cmp a, b
  jz dc_g
  ldi b, "I"
  cmp a, b
  jz dc_i
  ldi b, "S"
  cmp a, b
  jz dc_endstop
  ldi b, "F"
  cmp a, b
  jz dc_f
  jmp dc_error
dc_p:
  ldi a, 61
  ldi b, cmd_print
  ldi c, dc_done
  jmp do_call
dc_l:
  ldi a, 51
  ldi b, dispatch_l
  ldi c, dc_done
  jmp do_call
dc_r:
  ldi a, 111
  ldi b, dispatch_r2
  ldi c, dc_done
  jmp do_call
dc_n:
  ldi a, 61
  ldi b, cmd_new
  ldi c, dc_done
  jmp do_call
dc_g:
  ldi a, 62
  ldi b, dispatch_g
  ldi c, dc_done
  jmp do_call
dc_i:
  ldi a, 63
  ldi b, if_statement
  ldi c, dc_done
  jmp do_call
dc_f:
  ldi a, 71
  ldi b, for_statement
  ldi c, dc_done
  jmp do_call
dc_endstop:
  ldi a, 61
  ldi b, cmd_end
  ldi c, dc_done
  jmp do_call
dc_error:
  ldi a, 1
  st a, error
dc_done:
  jmp do_return

.bank BASIC_BANK_61
cmd_print:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  clr a
  st a, view_start
  ldi a, 49
  ldi b, print_loop
  ldi c, cmd_done
  jmp do_call

cmd_end:
cmd_stop:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  clr a
  st a, running
  jmp do_return

cmd_new:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc cmd_new_have3
  jmp cmd_new_do
cmd_new_have3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "X"
  cmp a, b
  jz cmd_next
cmd_new_do:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz cmd_error
  ldi a, 45
  ldi b, new_program
  ldi c, cmd_done
  jmp do_call
cmd_next:
  ldi a, 77
  ldi b, next_statement
  ldi c, cmd_done
  jmp do_call
cmd_error:
  ldi a, 1
  st a, error
cmd_done:
  jmp do_return

.bank BASIC_BANK_62
; Команды на G: GOTO и GOSUB.
dispatch_g:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc g_have_2
  jmp g_error
g_have_2:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "O"
  cmp a, b
  jz g_check_3
  jmp g_error
g_check_3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc g_have_3
  jmp g_error
g_have_3:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "T"
  cmp a, b
  jz g_goto
  ldi b, "S"
  cmp a, b
  jz g_gosub
  jmp g_error
g_goto:
  ld a, running
  test a
  jz g_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 59
  ldi b, resolve_line_target
  ldi c, g_after_target
  jmp do_call
g_after_target:
  ld a, error
  test a
  jnz g_done
  ld a, line_no
  ldi b, 1
  sub a, b
  st a, line_no
  ld a, line_no+1
  ldi b, 0
  sbb a, b
  st a, line_no+1
  jmp g_done
g_gosub:
  ldi a, 65
  ldi b, gosub_command
  ldi c, g_done
  jmp do_call
g_error:
  ldi a, 1
  st a, error
g_done:
  jmp do_return

.bank BASIC_BANK_63
; Начало IF: разобрать левое выражение и передать управление разбору условия.
if_statement:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc if_have2
  jmp if_error
if_have2:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "F"
  cmp a, b
  jz if_do
  ldi b, "N"
  cmp a, b
  jz if_input
  jmp if_error
if_input:
  ldi a, 67
  ldi b, input_statement
  ldi c, if_done
  jmp do_call
if_do:
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, if_after_reset
  jmp do_call
if_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, if_after_left
  jmp do_call
if_after_left:
  ld a, error
  test a
  jnz if_done
  ldi a, 56
  ldi b, if_operator
  ldi c, if_after_operator
  jmp do_call
if_after_operator:
  ld a, error
  test a
  jnz if_done
  ldi a, 64
  ldi b, if_after_condition
  ldi c, if_done
  jmp do_call
if_error:
  ldi a, 1
  st a, error
if_done:
  jmp do_return

.bank BASIC_BANK_64
; Обработка THEN после вычисления условия IF.
if_after_condition:
  ld a, cursor_pos
  test a
  jz it_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, it_after_skip1
  jmp do_call
it_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc it_have_then
  jmp it_error
it_have_then:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "T"
  cmp a, b
  jnz it_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, it_after_skip2
  jmp do_call
it_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc it_target
  jmp it_error
it_target:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "0"
  sub a, b
  ldi b, 10
  cmp a, b
  jc it_line
  ldi a, 37
  ldi b, execute_statement
  ldi c, it_done
  jmp do_call
it_line:
  ld a, running
  test a
  jz it_error
  ldi a, 59
  ldi b, resolve_line_target
  ldi c, it_after_target
  jmp do_call
it_after_target:
  ld a, error
  test a
  jnz it_done
  ld a, line_no
  ldi b, 1
  sub a, b
  st a, line_no
  ld a, line_no+1
  ldi b, 0
  sbb a, b
  st a, line_no+1
  jmp it_done
it_error:
  ldi a, 1
  st a, error
it_done:
  jmp do_return

.bank BASIC_BANK_65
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

.bank BASIC_BANK_66
; Обработать второй символ операторов <, >, <=, >=, <>.
if_tail_operator:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ito_have
  jmp ito_finish
ito_have:
  ld a, view_start
  ldi b, 3
  cmp a, b
  jz ito_lt
  ; >
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jnz ito_finish
  ldi a, 6
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ito_finish
ito_lt:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz ito_le
  ldi b, ">"
  cmp a, b
  jz ito_ne
  jmp ito_finish
ito_le:
  ldi a, 5
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ito_finish
ito_ne:
  ldi a, 2
  st a, view_start
  ld a, parse_pos
  inc a
  st a, parse_pos
ito_finish:
  ldi a, 57
  ldi b, if_finish_operator
  ldi c, ito_done
  jmp do_call
ito_done:
  jmp do_return

.bank BASIC_BANK_67
; INPUT: собрать список переменных в банке 74 и принять строку значений.
input_statement:
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  clr a
  st a, key_char
in_loop:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_after_skip1
  jmp do_call
in_after_skip1:
  ldi a, 74
  ldi b, input_next_target
  ldi c, in_after_target
  jmp do_call
in_after_target:
  ld a, error
  test a
  jnz in_done
  ld a, view_start
  test a
  jnz in_string
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_after_skip2
  jmp do_call
in_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc in_maybe_comma
  jmp in_read_values
in_maybe_comma:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 44
  cmp a, b
  jz in_comma
  jmp in_error
in_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp in_loop
in_read_values:
  ldi a, 70
  ldi b, input_read_values
  ldi c, in_done
  jmp do_call
in_string:
  ld a, key_char
  ldi b, 1
  cmp a, b
  jnz in_error
  ldi a, 29
  ldi b, skip_spaces
  ldi c, in_string_after_skip
  jmp do_call
in_string_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc in_error
  ldi a, 50
  ldi b, string_input
  ldi c, in_done
  jmp do_call
in_error:
  ldi a, 1
  st a, error
in_done:
  jmp do_return

.bank BASIC_BANK_68
; Показать приглашение и принять строку INPUT до Enter.
read_input_line:
  ldi a, "?"
  st a, line_buf
  ldi a, 32
  st a, line_buf+1
  ldi a, 2
  st a, line_len
  st a, cursor_pos
  clr a
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, ril_after_draw
  jmp do_call
ril_after_draw:
ril_loop:
  ld a, 0x3E
  test a
  jz ril_loop
  ldi b, 0x0A
  cmp a, b
  jz ril_done
  st a, key_char
  ldi a, 3
  ldi b, handle_key
  ldi c, ril_loop
  jmp do_call
ril_done:
  jmp do_return

; Ввод строкового значения: строка начинается с открывающей кавычки,
; поэтому строчные буквы внутри неё не преобразуются в заглавные.
read_string_line:
  ldi a, 34
  st a, line_buf
  ldi a, 1
  st a, line_len
  st a, cursor_pos
  clr a
  st a, view_start
  ldi a, 2
  ldi b, draw_screen
  ldi c, ril_after_draw
  jmp do_call

.bank BASIC_BANK_69
iv_var db 0
input_parse_value:
  ld a, key_char
  st a, iv_var
  ldi a, 11
  ldi b, stack_reset
  ldi c, iv_reset
  jmp do_call
iv_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, iv_after_expr
  jmp do_call
iv_after_expr:
  ld a, error
  test a
  jnz iv_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, iv_after_skip
  jmp do_call
iv_after_skip:
  ld a, iv_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, iv_done
  jmp do_call
iv_done:
  jmp do_return

.bank BASIC_BANK_70
ir_count db 0
; INPUT: показать приглашение, прочитать строку и передать её в банк 75.
input_read_values:
  ld a, key_char
  st a, ir_count
  test a
  jnz ir_prompt
  jmp ir_error
ir_prompt:
  ldi a, 68
  ldi b, read_input_line
  ldi c, ir_after_read
  jmp do_call
ir_after_read:
  clr a
  st a, parse_pos
  ld a, line_len
  test a
  jz ir_prep_spaces
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "?"
  cmp a, b
  jnz ir_prep_spaces
  ld a, parse_pos
  inc a
  st a, parse_pos
ir_prep_spaces:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ir_start_loop
  jmp do_call
ir_start_loop:
  ld a, ir_count
  st a, key_char
  ldi a, 75
  ldi b, input_value_loop
  ldi c, ir_done
  jmp do_call
ir_error:
  ldi a, 1
  st a, error
ir_done:
  jmp do_return

.bank BASIC_BANK_71
f1_var db 0
; Заголовок FOR var = ...; разбор выражения начала — в банке 82.
for_statement:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz f1_error
  ldi a, 29
  ldi b, skip_spaces
  ldi c, f1_after_skip1
  jmp do_call
f1_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f1_have_var
  jmp f1_error
f1_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc f1_var_ok
  jmp f1_error
f1_var_ok:
  st a, f1_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, f1_after_skip2
  jmp do_call
f1_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f1_have_eq
  jmp f1_error
f1_have_eq:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz f1_eq_ok
  jmp f1_error
f1_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, f1_var
  st a, key_char
  ldi a, 82
  ldi b, for_parse_start
  ldi c, f1_done
  jmp do_call
f1_error:
  ldi a, 1
  st a, error
f1_done:
  jmp do_return

.bank BASIC_BANK_72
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

.bank BASIC_BANK_73
; Индексы переменных INPUT (до 8).
in_vars_data db 0,0,0,0,0,0,0,0

.bank BASIC_BANK_74
in_tmp db 0
; Разобрать одну переменную списка INPUT и записать её индекс в банк 73.
input_next_target:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc int_have
  jmp int_error
int_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc int_var_ok
  jmp int_error
int_var_ok:
  st a, in_tmp
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc int_check_dollar
  jmp int_numeric
int_check_dollar:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz int_string
int_numeric:
  clr a
  st a, view_start
  ld a, key_char
  ldi b, 8
  cmp a, b
  jc int_room
  jmp int_error
int_string:
  ldi a, 1
  st a, view_start
  ld a, in_tmp
  st a, op_char
  ld a, key_char
  inc a
  st a, key_char
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  jmp do_return
int_room:
  ld a, key_char
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, in_tmp
  st a, bank_val
  ldi a, 73
  ldi b, bank_write_stub
  ldi c, int_after_write
  jmp do_call
int_after_write:
  ld a, key_char
  inc a
  st a, key_char
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
int_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_75
ivl_count db 0
ivl_idx db 0
; Разобрать строку INPUT и присвоить значения переменным.
input_value_loop:
  ld a, key_char
  st a, ivl_count
  clr a
  st a, ivl_idx
ivl_loop:
  ld a, ivl_idx
  ld b, ivl_count
  cmp a, b
  jc ivl_have
  jmp ivl_final
ivl_have:
  ld a, ivl_idx
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ldi a, 73
  ldi b, bank_read_stub
  ldi c, ivl_after_target
  jmp do_call
ivl_after_target:
  ld a, bank_val
  st a, key_char
  ldi a, 69
  ldi b, input_parse_value
  ldi c, ivl_after_value
  jmp do_call
ivl_after_value:
  ld a, error
  test a
  jnz ivl_done
  ld a, ivl_idx
  inc a
  st a, ivl_idx
  ld a, ivl_idx
  ld b, ivl_count
  cmp a, b
  jc ivl_need_comma
  jmp ivl_final
ivl_need_comma:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ivl_after_comma_skip
  jmp do_call
ivl_after_comma_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ivl_comma_have
  jmp ivl_error
ivl_comma_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 44
  cmp a, b
  jz ivl_comma
  jmp ivl_error
ivl_comma:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp ivl_loop
ivl_final:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, ivl_after_final_skip
  jmp do_call
ivl_after_final_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ivl_error
  jmp ivl_done
ivl_error:
  ldi a, 1
  st a, error
ivl_done:
  jmp do_return

.bank BASIC_BANK_76
f2_var db 0
; Разобрать TO и выражение конца FOR, затем передать в банк 80.
for_parse_end:
  ld a, key_char
  st a, f2_var
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, f2_after_reset
  jmp do_call
f2_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f2_after_end
  jmp do_call
f2_after_end:
  ld a, error
  test a
  jnz f2_done
  ld a, expr_acc
  st a, view_start
  ld a, expr_acc+1
  st a, bank_val
  ld a, f2_var
  st a, key_char
  ldi a, 80
  ldi b, for_parse_step
  ldi c, f2_done
  jmp do_call
f2_done:
  jmp do_return

.bank BASIC_BANK_77
nx_line db 0,0
; NEXT: взять верхний цикл и либо продолжить, либо закрыть его.
next_statement:
  ld a, running
  test a
  jz next_statement_fast
  ldi a, 0xFD
  st a, bank_addr
  ldi a, 1
  st a, bank_val
  ld a, line_bank
  ldi b, bank_write_stub
  ldi c, nx_after_mark
  jmp do_call
nx_after_mark:
next_statement_fast:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz nx_error
  ld a, line_no
  st a, nx_line
  ld a, line_no+1
  st a, nx_line+1
  ldi a, 48
  ldi b, for_restore
  ldi c, nx_after_restore
  jmp do_call
nx_after_restore:
  ld a, error
  test a
  jnz nx_done
  ldi a, 81
  ldi b, next_step
  ldi c, nx_after_step
  jmp do_call
nx_after_step:
  ld a, error
  test a
  jnz nx_done
  ld a, op_char
  test a
  jz nx_stop
  jmp nx_done
nx_stop:
  ldi a, 84
  ldi b, for_pop
  ldi c, nx_after_pop
  jmp do_call
nx_after_pop:
  ld a, nx_line
  st a, line_no
  ld a, nx_line+1
  st a, line_no+1
  jmp nx_done
nx_error:
  ldi a, 1
  st a, error
nx_done:
  jmp do_return

.bank BASIC_BANK_78
gsu_var db 0
gsu_limit db 0,0
gsu_step db 0,0
; Проверить начальное условие FOR и либо завести цикл, либо перейти к NEXT.
for_setup:
  ld a, key_char
  st a, gsu_var
  ld a, expr_tmp
  st a, gsu_limit
  ld a, expr_tmp+1
  st a, gsu_limit+1
  ld a, expr_acc
  st a, gsu_step
  ld a, expr_acc+1
  st a, gsu_step+1
  ld a, gsu_step
  ld b, gsu_step+1
  or a, b
  test a
  jz gsu_error
  ld a, gsu_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, gsu_after_get
  jmp do_call
gsu_after_get:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ld a, gsu_limit
  st a, expr_acc
  ld a, gsu_limit+1
  st a, expr_acc+1
  ldi a, 58
  ldi b, cmp_signed
  ldi c, gsu_after_cmp
  jmp do_call
gsu_after_cmp:
  ld a, gsu_var
  st a, key_char
  ld a, gsu_limit
  st a, expr_tmp
  ld a, gsu_limit+1
  st a, expr_tmp+1
  ld a, gsu_step
  st a, expr_acc
  ld a, gsu_step+1
  st a, expr_acc+1
  ldi a, 83
  ldi b, for_decide
  ldi c, gsu_done
  jmp do_call
gsu_error:
  ldi a, 1
  st a, error
gsu_done:
  jmp do_return

.bank BASIC_BANK_79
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

.bank BASIC_BANK_80
f3_var db 0
f3_limit db 0,0
f3_step db 0,0
; Разобрать необязательный STEP и проверить конец строки FOR.
for_parse_step:
  ld a, key_char
  st a, f3_var
  ld a, view_start
  st a, f3_limit
  ld a, bank_val
  st a, f3_limit+1
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f3_have_more
  jmp f3_no_step
f3_have_more:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "S"
  cmp a, b
  jz f3_do_step
  jmp f3_error
f3_do_step:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, f3_after_reset
  jmp do_call
f3_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f3_after_step
  jmp do_call
f3_after_step:
  ld a, error
  test a
  jnz f3_done
  ld a, expr_acc
  st a, f3_step
  ld a, expr_acc+1
  st a, f3_step+1
  jmp f3_check_end
f3_no_step:
  ldi a, 1
  st a, f3_step
  clr a
  st a, f3_step+1
f3_check_end:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc f3_error
  ld a, f3_var
  st a, key_char
  ld a, f3_limit
  st a, expr_tmp
  ld a, f3_limit+1
  st a, expr_tmp+1
  ld a, f3_step
  st a, expr_acc
  ld a, f3_step+1
  st a, expr_acc+1
  ldi a, 78
  ldi b, for_setup
  ldi c, f3_done
  jmp do_call
f3_error:
  ldi a, 1
  st a, error
f3_done:
  jmp do_return

.bank BASIC_BANK_81
ns_var db 0
ns_limit db 0,0
ns_step db 0,0
; Увеличить переменную верхнего FOR на шаг и проверить условие.
next_step:
  ld a, key_char
  st a, ns_var
  ld a, expr_tmp
  st a, ns_limit
  ld a, expr_tmp+1
  st a, ns_limit+1
  ld a, expr_acc
  st a, ns_step
  ld a, expr_acc+1
  st a, ns_step+1
  ld a, ns_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, ns_after_get
  jmp do_call
ns_after_get:
  ld a, ns_step
  st a, expr_tmp
  ld a, ns_step+1
  st a, expr_tmp+1
  ldi a, 20
  ldi b, math_add
  ldi c, ns_after_add
  jmp do_call
ns_after_add:
  ld a, ns_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, ns_after_set
  jmp do_call
ns_after_set:
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ld a, ns_limit
  st a, expr_acc
  ld a, ns_limit+1
  st a, expr_acc+1
  ldi a, 58
  ldi b, cmp_signed
  ldi c, ns_after_cmp
  jmp do_call
ns_after_cmp:
  ld a, ns_step+1
  test a
  jns ns_positive
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz ns_stop
  jmp ns_continue
ns_positive:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz ns_stop
ns_continue:
  ldi a, 1
  st a, op_char
  jmp do_return
ns_stop:
  clr a
  st a, op_char
  jmp do_return

.bank BASIC_BANK_82
f4_var db 0
; Разобрать начальное выражение FOR и присвоить его переменной.
for_parse_start:
  ld a, key_char
  st a, f4_var
  ldi a, 11
  ldi b, stack_reset
  ldi c, f4_after_reset
  jmp do_call
f4_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, f4_after_start
  jmp do_call
f4_after_start:
  ld a, error
  test a
  jnz f4_done
  ld a, f4_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, f4_after_set
  jmp do_call
f4_after_set:
  ld a, f4_var
  st a, key_char
  ldi a, 76
  ldi b, for_parse_end
  ldi c, f4_done
  jmp do_call
f4_done:
  jmp do_return

.bank BASIC_BANK_83
; Решить по результату сравнения и знаку шага: продолжить цикл или пропустить.
for_decide:
  ld a, expr_acc+1
  test a
  jns fd_positive
  ld a, bank_val
  ldi b, 1
  cmp a, b
  jz fd_skip
  jmp fd_execute
fd_positive:
  ld a, bank_val
  ldi b, 2
  cmp a, b
  jz fd_skip
fd_execute:
  ldi a, 48
  ldi b, for_push
  ldi c, fd_done
  jmp do_call
fd_skip:
  ldi a, 79
  ldi b, find_matching_next
  ldi c, fd_done
  jmp do_call
fd_done:
  jmp do_return

.bank BASIC_BANK_84
; Снять/очистить стек FOR (данные стека остаются в банке 48).
for_pop:
  ldi a, for_ptr
  st a, bank_addr
  ldi a, 48
  ldi b, bank_read_stub
  ldi c, fp84_after_read
  jmp do_call
fp84_after_read:
  ld a, bank_val
  test a
  jnz fp84_pop_ok
  ldi a, 1
  st a, error
  jmp do_return
fp84_pop_ok:
  ld a, bank_val
  ldi b, 7
  sub a, b
  st a, bank_val
  ldi a, for_ptr
  st a, bank_addr
  ldi a, 48
  ldi b, bank_write_stub
  ldi c, fp84_done
  jmp do_call
fp84_done:
  jmp do_return
for_clear:
  ldi a, for_ptr
  st a, bank_addr
  clr a
  st a, bank_val
  ldi a, 48
  ldi b, bank_write_stub
  ldi c, fp84_clear_done
  jmp do_call
fp84_clear_done:
  jmp do_return

.bank BASIC_BANK_85
; Определить, начинается ли строка с FOR (1) или NEXT (2).
classify_for_next:
  clr a
  st a, op_char
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc clf_have
  jmp do_return
clf_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "F"
  cmp a, b
  jz clf_for
  ldi b, "N"
  cmp a, b
  jz clf_next
  jmp do_return
clf_for:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc clf_for_have2
  jmp do_return
clf_for_have2:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "O"
  cmp a, b
  jnz do_return
  ldi a, 1
  st a, op_char
  jmp do_return
clf_next:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc clf_next_have3
  jmp do_return
clf_next_have3:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "E"
  cmp a, b
  jnz do_return
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "X"
  cmp a, b
  jnz do_return
  ldi a, 2
  st a, op_char
  jmp do_return

.bank BASIC_BANK_86
sl_bank db 0
sl_addr db 0
sl_banks db 251,252,253,254
sv_var db 0
sv_dir db 0

; Вычислить банк и адрес слота строковой переменной (key_char = 0..31).
str_var_loc:
  ld a, key_char
  shr a
  shr a
  shr a
  ldi b, sl_banks
  add b, a
  ld a, b
  st a, sl_bank
  ld a, key_char
  ldi b, 7
  and a, b
  shl a
  shl a
  shl a
  shl a
  ldi b, 0x80
  add a, b
  st a, sl_addr
  jmp do_return

; Переменная -> буфер TERM (key_char = индекс переменной).
str_var_to_term:
  ld a, key_char
  st a, sv_var
  clr a
  st a, sv_dir
  jmp sv_common

; Буфер ACC -> переменная (key_char = индекс переменной).
str_acc_to_var:
  ld a, key_char
  st a, sv_var
  ldi a, 1
  st a, sv_dir
sv_common:
  ld a, sv_var
  st a, key_char
  ldi a, 86
  ldi b, str_var_loc
  ldi c, sv_after_loc
  jmp do_call
sv_after_loc:
  ld a, sv_dir
  test a
  jnz sv_to_var
  ld a, sl_bank
  st a, key_char
  ld a, sl_addr
  st a, cursor_pos
  ldi a, STR_BUF_BANK
  st a, op_char
  ldi a, STR_TERM_ADDR
  st a, bank_val
  jmp sv_do_copy
sv_to_var:
  ldi a, STR_BUF_BANK
  st a, key_char
  ldi a, STR_ACC_ADDR
  st a, cursor_pos
  ld a, sl_bank
  st a, op_char
  ld a, sl_addr
  st a, bank_val
sv_do_copy:
  ldi a, 52
  ldi b, str_copy
  ldi c, sv_done
  jmp do_call
sv_done:
  jmp do_return

.bank BASIC_BANK_87
la_var db 0
la_require db 0
; Проверить/разобрать левую часть присваивания. op_char=1, если это было присваивание.
try_assignment:
  clr a
  st a, la_require
  jmp la_common
; Разобрать lvalue после LET (присваивание обязательно).
let_assignment:
  ldi a, 1
  st a, la_require
la_common:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc la_bad
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc la_var_ok
  jmp la_bad
la_var_ok:
  st a, la_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, la_after_skip
  jmp do_call
la_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc la_bad
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz la_scalar
  ldi b, "("
  cmp a, b
  jz la_array
  jmp la_bad
la_scalar:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, la_var
  st a, key_char
  ldi a, 88
  ldi b, assign_scalar
  ldi c, la_after_eval
  jmp do_call
la_array:
  ld a, la_var
  st a, key_char
  ldi a, 98
  ldi b, parse_array_lvalue
  ldi c, la_after_array
  jmp do_call
la_after_eval:
la_after_array:
  ldi a, 1
  st a, op_char
  jmp do_return
la_bad:
  ld a, la_require
  test a
  jnz la_error
  clr a
  st a, op_char
  jmp do_return
la_error:
  ldi a, 1
  st a, error
  st a, op_char
  jmp do_return

.bank BASIC_BANK_88
eav_type db 0
eav_var db 0
eav_sub db 0,0
; Вычислить правую часть и записать в скаляр или элемент массива.
eval_assignment_value:
  ld a, view_start
  st a, eav_type
  ld a, key_char
  st a, eav_var
  ld a, cursor_pos
  st a, eav_sub
  ld a, bank_val
  st a, eav_sub+1
  ldi a, 11
  ldi b, stack_reset
  ldi c, eav_after_reset
  jmp do_call
eav_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, eav_after_expr
  jmp do_call
eav_after_expr:
  ld a, error
  test a
  jnz eav_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, eav_after_skip
  jmp do_call
eav_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc eav_error
  ld a, eav_type
  test a
  jnz eav_array
  ld a, eav_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, eav_done
  jmp do_call
eav_array:
  ld a, eav_var
  st a, key_char
  ld a, eav_sub
  st a, expr_tmp
  ld a, eav_sub+1
  st a, expr_tmp+1
  ldi a, 93
  ldi b, array_set
  ldi c, eav_done
  jmp do_call
eav_error:
  ldi a, 1
  st a, error
eav_done:
  jmp do_return

; Присвоить RHS скалярной переменной (key_char — буква).
assign_scalar:
  clr a
  st a, view_start
  st a, cursor_pos
  st a, bank_val
  ldi a, 88
  ldi b, eval_assignment_value
  ldi c, asc88_done
  jmp do_call
asc88_done:
  jmp do_return

.bank BASIC_BANK_89
; Разобрать имя числовой функции. RND — без аргументов, остальные — с (arg).
parse_function:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  cmp a, b
  jz pfn_name_abs
  ldi b, "I"
  cmp a, b
  jz pfn_name_int
  ldi b, "S"
  cmp a, b
  jz pfn_name_s
  ldi b, "R"
  cmp a, b
  jz pfn_name_rnd
  jmp pfn_error
pfn_name_abs:
  clr a
  st a, op_char
  jmp pfn_call_finish
pfn_name_int:
  ldi a, 1
  st a, op_char
  jmp pfn_call_finish
pfn_name_s:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "G"
  cmp a, b
  jz pfn_name_sgn
  ldi b, "Q"
  cmp a, b
  jz pfn_name_sqr
  jmp pfn_error
pfn_name_sgn:
  ldi a, 2
  st a, op_char
  jmp pfn_call_finish
pfn_name_sqr:
  ldi a, 3
  st a, op_char
pfn_call_finish:
  ldi a, 42
  ldi b, function_finish
  ldi c, pfn_done
  jmp do_call
pfn_name_rnd:
  ; RND — случайное число 1..32762, без аргументов.
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "N"
  cmp a, b
  jnz pfn_error
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "D"
  cmp a, b
  jnz pfn_error
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ldi a, 72
  ldi b, rnd_next
  ldi c, pfn_done
  jmp do_call
pfn_error:
  ldi a, 1
  st a, error
pfn_done:
  jmp do_return

.bank BASIC_BANK_90
dim_var db 0
; DIM A(n): размер задаётся десятичным числом.
dim_command:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dm_after_skip1
  jmp do_call
dm_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc dm_have_var
  jmp dm_error
dm_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc dm_var_ok
  jmp dm_error
dm_var_ok:
  st a, dim_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, dm_after_skip2
  jmp do_call
dm_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc dm_have_paren
  jmp dm_error
dm_have_paren:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz dm_paren_ok
  jmp dm_error
dm_paren_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 27
  ldi b, parse_number
  ldi c, dm_after_num
  jmp do_call
dm_after_num:
  ld a, dim_var
  st a, key_char
  ldi a, 99
  ldi b, dim_finish
  ldi c, dm_done
  jmp do_call
dm_error:
  ldi a, 1
  st a, error
dm_done:
  jmp do_return

.bank BASIC_BANK_91
; Выбор строковой функции по первой букве имени.
parse_string_function:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "L"
  cmp a, b
  jz sf_left
  ldi b, "R"
  cmp a, b
  jz sf_right
  ldi b, "M"
  cmp a, b
  jz sf_mid
  ldi b, "C"
  cmp a, b
  jz sf_chr
  ldi a, 1
  st a, error
  jmp do_return
sf_left:
  ldi a, 127
  ldi b, parse_left
  ldi c, sf_done
  jmp do_call
sf_right:
  ldi a, 91
  ldi b, parse_right
  ldi c, sf_done
  jmp do_call
sf_mid:
  ldi a, 91
  ldi b, parse_mid
  ldi c, sf_done
  jmp do_call
sf_chr:
  ldi a, 31
  ldi b, parse_chr
  ldi c, sf_done
  jmp do_call
sf_done:
  jmp do_return

; Временные заглушки оставшихся строковых функций.
parse_right:
parse_mid:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_92
ag_bank db 0
ag_base db 0
ag_count db 0
; Чтение элемента массива: key_char — буква, expr_tmp — индекс.
array_get:
  ld a, expr_tmp+1
  test a
  jnz ag_error
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, ag_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz ag_base_zero
  ldi a, 64
  st a, ag_base
  jmp ag_read_count
ag_base_zero:
  clr a
  st a, ag_base
ag_read_count:
  ld a, ag_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_count
  jmp do_call
ag_after_count:
  ld a, bank_val
  st a, ag_count
  test a
  jz ag_error
  ld a, expr_tmp
  ld b, ag_count
  cmp a, b
  jc ag_bounds_ok
  jmp ag_error
ag_bounds_ok:
  ld a, expr_tmp
  shl a
  ldi b, 0x80
  add a, b
  ld b, ag_base
  add a, b
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_low
  jmp do_call
ag_after_low:
  ld a, bank_val
  st a, expr_acc
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, ag_bank
  ldi b, bank_read_stub
  ldi c, ag_after_high
  jmp do_call
ag_after_high:
  ld a, bank_val
  st a, expr_acc+1
  jmp do_return
ag_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_93
as_bank db 0
as_base db 0
as_count db 0
; Запись элемента массива: key_char — буква, expr_tmp — индекс, expr_acc — значение.
array_set:
  ld a, expr_tmp+1
  test a
  jnz as_error
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, as_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz as_base_zero
  ldi a, 64
  st a, as_base
  jmp as_read_count
as_base_zero:
  clr a
  st a, as_base
as_read_count:
  ld a, as_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, as_bank
  ldi b, bank_read_stub
  ldi c, as_after_count
  jmp do_call
as_after_count:
  ld a, bank_val
  st a, as_count
  test a
  jz as_error
  ld a, expr_tmp
  ld b, as_count
  cmp a, b
  jc as_bounds_ok
  jmp as_error
as_bounds_ok:
  ld a, expr_tmp
  shl a
  ldi b, 0x80
  add a, b
  ld b, as_base
  add a, b
  st a, bank_addr
  ld a, expr_acc
  st a, bank_val
  ld a, as_bank
  ldi b, bank_write_stub
  ldi c, as_after_low
  jmp do_call
as_after_low:
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, expr_acc+1
  st a, bank_val
  ld a, as_bank
  ldi b, bank_write_stub
  ldi c, as_after_high
  jmp do_call
as_after_high:
  jmp do_return
as_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_94
ad_bank db 0
ad_base db 0
ad_count db 0
ad_len db 0
; DIM: key_char — буква, expr_tmp — максимальный индекс (0..30).
array_dim:
  ld a, expr_tmp+1
  test a
  jnz ad_error
  ld a, expr_tmp
  ldi b, 31
  cmp a, b
  jc ad_have
  jmp ad_error
ad_have:
  ld a, expr_tmp
  inc a
  st a, ad_count
  ld a, key_char
  shr a
  ldi b, 112
  add a, b
  st a, ad_bank
  ld a, key_char
  ldi b, 1
  and a, b
  test a
  jz ad_base_zero
  ldi a, 64
  st a, ad_base
  jmp ad_clear
ad_base_zero:
  clr a
  st a, ad_base
ad_clear:
  ld a, ad_count
  shl a
  st a, ad_len
  ld a, ad_base
  ldi b, 0x80
  add a, b
  st a, bank_addr
ad_clear_loop:
  ld a, ad_len
  test a
  jz ad_write_count
  clr a
  st a, bank_val
  ld a, ad_bank
  ldi b, bank_write_stub
  ldi c, ad_clear_next
  jmp do_call
ad_clear_next:
  ld a, bank_addr
  inc a
  st a, bank_addr
  ld a, ad_len
  dec a
  st a, ad_len
  jmp ad_clear_loop
ad_write_count:
  ld a, ad_base
  ldi b, 62
  add a, b
  ldi b, 0x80
  add a, b
  st a, bank_addr
  ld a, ad_count
  st a, bank_val
  ld a, ad_bank
  ldi b, bank_write_stub
  ldi c, ad_done
  jmp do_call
ad_done:
  jmp do_return
ad_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_95
sasg_var db 0
; Присвоить строковое выражение переменной A$..Z$.
string_assignment:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  st a, sasg_var
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sasg_after_skip1
  jmp do_call
sasg_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sasg_have_eq
  jmp sasg_error
sasg_have_eq:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz sasg_eq_ok
  jmp sasg_error
sasg_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 53
  ldi b, parse_str_expr
  ldi c, sasg_after_expr
  jmp do_call
sasg_after_expr:
  ld a, error
  test a
  jnz sasg_done
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sasg_after_skip2
  jmp do_call
sasg_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc sasg_error
  ld a, sasg_var
  st a, key_char
  ldi a, 86
  ldi b, str_acc_to_var
  ldi c, sasg_done
  jmp do_call
sasg_error:
  ldi a, 1
  st a, error
sasg_done:
  ldi a, 1
  st a, op_char
  jmp do_return

.bank BASIC_BANK_96
sca_var db 0
sca_bank db 0
sca_addr db 0
sca_banks db 251,252,253,254
; Сбросить все строковые переменные и буферы (длины = 0).
str_clear_all:
  clr a
  st a, sca_var
sca_loop:
  ld a, sca_var
  ldi b, 32
  cmp a, b
  jc sca_have
  jmp do_return
sca_have:
  ld a, sca_var
  shr a
  shr a
  shr a
  ldi b, sca_banks
  add b, a
  ld a, b
  st a, sca_bank
  ld a, sca_var
  ldi b, 7
  and a, b
  shl a
  shl a
  shl a
  shl a
  ldi b, 0x80
  add a, b
  st a, sca_addr
  st a, bank_addr
  clr a
  st a, bank_val
  ld a, sca_bank
  ldi b, bank_write_stub
  ldi c, sca_after
  jmp do_call
sca_after:
  ld a, sca_var
  inc a
  st a, sca_var
  jmp sca_loop

; Префикс LEFT$: имя, '(', строковый аргумент.
left_prefix:
  ld a, parse_pos
  ldi b, 4
  add a, b
  ld b, line_len
  cmp a, b
  jnc lpf_error
  ld a, parse_pos
  ldi b, 4
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jnz lpf_error
  ld a, parse_pos
  ldi b, 5
  add a, b
  st a, parse_pos
  ldi a, "("
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lpf_after_open
  jmp do_call
lpf_after_open:
  ld a, error
  test a
  jnz lpf_done
  ldi a, 125
  ldi b, parse_str_term
  ldi c, lpf_done
  jmp do_call
lpf_error:
  ldi a, 1
  st a, error
lpf_done:
  jmp do_return


.bank BASIC_BANK_97
idv_var db 0
; Разобрать скалярную переменную или начало элемента массива.
parse_scalar_or_array:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc idv_var_ok
  jmp idv_error
idv_var_ok:
  st a, idv_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, idv_after_skip
  jmp do_call
idv_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc idv_maybe_index
  jmp idv_scalar
idv_maybe_index:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz idv_array
  jmp idv_scalar
idv_array:
  ld a, idv_var
  st a, key_char
  ldi a, 102
  ldi b, parse_array_read
  ldi c, idv_done
  jmp do_call
idv_scalar:
  ld a, idv_var
  st a, bank_addr
  ldi a, 10
  ldi b, get_var
  ldi c, idv_done
  jmp do_call
idv_error:
  ldi a, 1
  st a, error
idv_done:
  jmp do_return

.bank BASIC_BANK_98
al_var db 0
; Разобрать A(i)= после уже прочитанной буквы и '('.
parse_array_lvalue:
  ld a, key_char
  st a, al_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, al_after_reset
  jmp do_call
al_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, al_after_index
  jmp do_call
al_after_index:
  ld a, error
  test a
  jnz al_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc al_index_have
  jmp al_error
al_index_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz al_index_ok
  jmp al_error
al_index_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, al_after_index_skip2
  jmp do_call
al_after_index_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc al_eq_have
  jmp al_error
al_eq_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "="
  cmp a, b
  jz al_eq_ok
  jmp al_error
al_eq_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, al_var
  st a, key_char
  ldi a, 1
  st a, view_start
  ld a, expr_acc
  st a, cursor_pos
  ld a, expr_acc+1
  st a, bank_val
  ldi a, 88
  ldi b, eval_assignment_value
  ldi c, al_done
  jmp do_call
al_error:
  ldi a, 1
  st a, error
al_done:
  jmp do_return

.bank BASIC_BANK_99
; Завершить DIM: проверить ')' и вызвать array_dim.
dim_finish:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, df_after_skip1
  jmp do_call
df_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc df_have_close
  jmp df_error
df_have_close:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz df_close_ok
  jmp df_error
df_close_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, df_after_close
  jmp do_call
df_after_close:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc df_error
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 94
  ldi b, array_dim
  ldi c, df_done
  jmp do_call
df_error:
  ldi a, 1
  st a, error
df_done:
  jmp do_return

sec_char db 0
; Проверить ожидаемый символ (key_char), пропуская пробелы, и съесть его.
sf_expect_char:
  ld a, key_char
  st a, sec_char
  ldi a, 29
  ldi b, skip_spaces
  ldi c, sec_after_skip
  jmp do_call
sec_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc sec_error
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ld b, sec_char
  cmp a, b
  jnz sec_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
sec_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_100
fx_sp db 0
fx_stack db 0,0,0,0,0,0,0,0
; Разобрать аргумент функции и выбрать её реализацию.
func_exec:
  ld a, fx_sp
  ldi b, 8
  cmp a, b
  jc fx_push_ok
  jmp fx_error
fx_push_ok:
  ld a, op_char
  ld b, fx_sp
  ldi c, fx_stack
  add b, c
  st a, b
  ld a, fx_sp
  inc a
  st a, fx_sp
  ldi a, 104
  ldi b, func_argument
  ldi c, fx_after_arg
  jmp do_call
fx_after_arg:
  ld a, error
  test a
  jnz fx_done
  ld a, fx_sp
  dec a
  st a, fx_sp
  ld b, fx_sp
  ldi c, fx_stack
  add b, c
  ld a, b
  ldi b, 0
  cmp a, b
  jz fx_abs
  ldi b, 1
  cmp a, b
  jz fx_int
  ldi b, 2
  cmp a, b
  jz fx_sgn
  jmp fx_sqr
fx_abs:
  ldi a, 104
  ldi b, fn_abs
  ldi c, fx_done
  jmp do_call
fx_int:
  ldi a, 104
  ldi b, fn_int
  ldi c, fx_done
  jmp do_call
fx_sgn:
  ldi a, 104
  ldi b, fn_sgn
  ldi c, fx_done
  jmp do_call
fx_sqr:
  ldi a, 101
  ldi b, fn_sqr
  ldi c, fx_done
  jmp do_call
fx_error:
  ldi a, 1
  st a, error
fx_done:
  jmp do_return

.bank BASIC_BANK_101
sq_n db 0,0
sq_odd db 0,0
sq_res db 0
; Целая часть квадратного корня (для неотрицательных чисел).
fn_sqr:
  ld a, expr_acc+1
  test a
  jns sq_positive
  ldi a, 1
  st a, error
  jmp do_return
sq_positive:
  ld a, expr_acc
  st a, sq_n
  ld a, expr_acc+1
  st a, sq_n+1
  clr a
  st a, sq_res
  ldi a, 1
  st a, sq_odd
  clr a
  st a, sq_odd+1
sq_loop:
  ld a, sq_n+1
  ld b, sq_odd+1
  cmp a, b
  jc sq_done
  jnz sq_sub
  ld a, sq_n
  ld b, sq_odd
  cmp a, b
  jc sq_done
sq_sub:
  ld a, sq_n
  ld b, sq_odd
  sub a, b
  st a, sq_n
  ld a, sq_n+1
  ld b, sq_odd+1
  sbb a, b
  st a, sq_n+1
  ld a, sq_odd
  ldi b, 2
  add a, b
  st a, sq_odd
  ld a, sq_odd+1
  ldi b, 0
  adc a, b
  st a, sq_odd+1
  ld a, sq_res
  inc a
  st a, sq_res
  jmp sq_loop
sq_done:
  ld a, sq_res
  st a, expr_acc
  clr a
  st a, expr_acc+1
  jmp do_return

.bank BASIC_BANK_102
ar_var db 0
ar_sp db 0
ar_stack db 0,0,0,0,0,0,0,0
; Разобрать A(выражение) и прочитать элемент (для выражения).
parse_array_read:
  ld a, key_char
  st a, ar_var
  ld a, ar_sp
  ldi b, 8
  cmp a, b
  jc ar_push_ok
  jmp ar_error
ar_push_ok:
  ld a, ar_var
  ld b, ar_sp
  ldi c, ar_stack
  add b, c
  st a, b
  ld a, ar_sp
  inc a
  st a, ar_sp
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 28
  ldi b, parse_expr
  ldi c, ar_after_expr
  jmp do_call
ar_after_expr:
  ld a, error
  test a
  jnz ar_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc ar_have
  jmp ar_error
ar_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz ar_ok
  jmp ar_error
ar_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ld a, ar_sp
  dec a
  st a, ar_sp
  ld b, ar_sp
  ldi c, ar_stack
  add b, c
  ld a, b
  st a, key_char
  ld a, expr_acc
  st a, expr_tmp
  ld a, expr_acc+1
  st a, expr_tmp+1
  ldi a, 92
  ldi b, array_get
  ldi c, ar_done
  jmp do_call
ar_error:
  ldi a, 1
  st a, error
ar_done:
  jmp do_return

.bank BASIC_BANK_103
sa_len1 db 0
sa_len2 db 0
sa_src db 0
sa_dst db 0
; ACC = ACC + TERM; при переполнении — ошибка.
str_append_term_to_acc:
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_len1
  jmp do_call
sa_after_len1:
  ld a, bank_val
  st a, sa_len1
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_len2
  jmp do_call
sa_after_len2:
  ld a, bank_val
  st a, sa_len2
  ld a, sa_len1
  ld b, sa_len2
  add a, b
  ldi b, 16
  cmp a, b
  jnc sa_error
  st a, bank_val
  ldi a, STR_ACC_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, sa_after_wlen
  jmp do_call
sa_after_wlen:
  ld a, sa_len2
  test a
  jz sa_done
  ldi a, STR_TERM_ADDR+1
  st a, sa_src
  ld a, sa_len1
  ldi b, STR_ACC_ADDR+1
  add a, b
  st a, sa_dst
sa_loop:
  ld a, sa_src
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, sa_after_read
  jmp do_call
sa_after_read:
  ld a, sa_dst
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, sa_after_write
  jmp do_call
sa_after_write:
  ld a, sa_src
  inc a
  st a, sa_src
  ld a, sa_dst
  inc a
  st a, sa_dst
  ld a, sa_len2
  dec a
  st a, sa_len2
  jnz sa_loop
  jmp sa_done
sa_error:
  ldi a, 1
  st a, error
sa_done:
  jmp do_return

.bank BASIC_BANK_104
; Разобрать аргумент функции и закрывающую скобку.
func_argument:
  ldi a, 28
  ldi b, parse_expr
  ldi c, fa_after_expr
  jmp do_call
fa_after_expr:
  ld a, error
  test a
  jnz fa_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc fa_have
  jmp fa_error
fa_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jnz fa_error
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
fa_error:
  ldi a, 1
  st a, error
fa_done:
  jmp do_return

; Встроенные функции: ABS, INT, SGN.
fn_abs:
  ld a, expr_acc+1
  test a
  jns fn_abs_done
  ldi a, 20
  ldi b, math_neg
  ldi c, fn_abs_done
  jmp do_call
fn_abs_done:
  jmp do_return
fn_int:
  jmp do_return
fn_sgn:
  ld a, expr_acc+1
  test a
  jns fn_sgn_nonneg
  ldi a, 0xFF
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return
fn_sgn_nonneg:
  ld a, expr_acc
  ld b, expr_acc+1
  or a, b
  test a
  jz fn_sgn_zero
  ldi a, 1
  st a, expr_acc
  clr a
  st a, expr_acc+1
  jmp do_return
fn_sgn_zero:
  clr a
  st a, expr_acc
  st a, expr_acc+1
  jmp do_return

.bank BASIC_BANK_105
rta_var db 0
; Разобрать READ A(i) и передать цель в банк 109.
parse_read_array:
  ld a, key_char
  st a, rta_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 11
  ldi b, stack_reset
  ldi c, rta_after_reset
  jmp do_call
rta_after_reset:
  ldi a, 28
  ldi b, parse_expr
  ldi c, rta_after_index
  jmp do_call
rta_after_index:
  ld a, error
  test a
  jnz rta_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rta_index_have
  jmp rta_error
rta_index_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ")"
  cmp a, b
  jz rta_index_ok
  jmp rta_error
rta_index_ok:
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rta_after_target
  jmp do_call
rta_after_target:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rta_error
  ld a, rta_var
  st a, key_char
  ldi a, 1
  st a, view_start
  ld a, expr_acc
  st a, cursor_pos
  ld a, expr_acc+1
  st a, bank_val
  ldi a, 109
  ldi b, read_value_assign
  ldi c, rta_done
  jmp do_call
rta_error:
  ldi a, 1
  st a, error
rta_done:
  jmp do_return

.bank BASIC_BANK_106
rd_line db 0,0
rd_bank db 0
rd_pos db 0
; Сбросить указатель чтения DATA.
read_reset:
  clr a
  st a, rd_line
  st a, rd_line+1
  st a, rd_bank
  jmp do_return
; Прочитать очередное значение DATA в expr_acc.
read_next_value:
  ld a, rd_bank
  test a
  jnz rv_have_line
  ld a, rd_line
  st a, line_no
  ld a, rd_line+1
  st a, line_no+1
  ldi a, 107
  ldi b, find_next_data_line
  ldi c, rv_after_find
  jmp do_call
rv_after_find:
  ld a, line_bank
  test a
  jz rv_error
  st a, rd_bank
  ld a, line_no
  st a, rd_line
  ld a, line_no+1
  st a, rd_line+1
  ld a, parse_pos
  st a, rd_pos
  jmp rv_parse
rv_have_line:
  ld a, rd_bank
  st a, line_bank
  ldi a, 17
  ldi b, program_load_line
  ldi c, rv_after_load
  jmp do_call
rv_after_load:
  ld a, rd_pos
  st a, parse_pos
rv_parse:
  ldi a, 28
  ldi b, parse_expr
  ldi c, rv_after_expr
  jmp do_call
rv_after_expr:
  ld a, error
  test a
  jnz rv_done
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc rv_line_end
rv_maybe_comma:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, ","
  cmp a, b
  jz rv_comma
  jmp rv_error
rv_comma:
  ld a, parse_pos
  inc a
  st a, rd_pos
  jmp rv_done
rv_line_end:
  clr a
  st a, rd_bank
  jmp rv_done
rv_error:
  ldi a, 1
  st a, error
rv_done:
  jmp do_return

.bank BASIC_BANK_107
; Найти следующую строку DATA (line_no уже задан как порог).
find_next_data_line:
fnd_loop:
  ldi a, 19
  ldi b, find_next_line_cached
  ldi c, fnd_after_find
  jmp do_call
fnd_after_find:
  ld a, line_bank
  test a
  jz fnd_done
  ldi a, 17
  ldi b, program_load_line
  ldi c, fnd_after_load
  jmp do_call
fnd_after_load:
  ldi a, 46
  ldi b, program_line_prefix
  ldi c, fnd_after_prefix
  jmp do_call
fnd_after_prefix:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc fnd_have
  jmp fnd_loop
fnd_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "D"
  cmp a, b
  jnz fnd_loop
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc fnd_check_a
  jmp fnd_loop
fnd_check_a:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  cmp a, b
  jnz fnd_loop
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
fnd_done:
  jmp do_return

.bank BASIC_BANK_108
rt_var db 0
; READ <переменная> или READ <элемент массива>.
read_statement:
  ldi a, 11
  ldi b, stack_reset
  ldi c, rt_after_reset
  jmp do_call
rt_after_reset:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rt_after_skip1
  jmp do_call
rt_after_skip1:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc rt_have_var
  jmp rt_error
rt_have_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc rt_var_ok
  jmp rt_error
rt_var_ok:
  st a, rt_var
  ld a, parse_pos
  inc a
  st a, parse_pos
  ldi a, 29
  ldi b, skip_spaces
  ldi c, rt_after_skip2
  jmp do_call
rt_after_skip2:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jnc rt_scalar
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "("
  cmp a, b
  jz rt_array
  jmp rt_error
rt_scalar:
  ld a, rt_var
  st a, key_char
  clr a
  st a, view_start
  st a, cursor_pos
  st a, bank_val
  ldi a, 109
  ldi b, read_value_assign
  ldi c, rt_done
  jmp do_call
rt_array:
  ld a, rt_var
  st a, key_char
  ldi a, 105
  ldi b, parse_read_array
  ldi c, rt_done
  jmp do_call
rt_error:
  ldi a, 1
  st a, error
rt_done:
  jmp do_return

.bank BASIC_BANK_109
rva_type db 0
rva_var db 0
rva_sub db 0,0
rva_line db 0,0
rva_bank db 0
; Получить значение DATA и присвоить его цели READ.
read_value_assign:
  ld a, view_start
  st a, rva_type
  ld a, key_char
  st a, rva_var
  ld a, cursor_pos
  st a, rva_sub
  ld a, bank_val
  st a, rva_sub+1
  ld a, line_no
  st a, rva_line
  ld a, line_no+1
  st a, rva_line+1
  ld a, line_bank
  st a, rva_bank
  ldi a, 106
  ldi b, read_next_value
  ldi c, rva_after_fetch
  jmp do_call
rva_after_fetch:
  ld a, error
  test a
  jnz rva_restore
  ld a, rva_type
  test a
  jnz rva_array
  ld a, rva_var
  st a, bank_addr
  ldi a, 10
  ldi b, set_var
  ldi c, rva_restore
  jmp do_call
rva_array:
  ld a, rva_var
  st a, key_char
  ld a, rva_sub
  st a, expr_tmp
  ld a, rva_sub+1
  st a, expr_tmp+1
  ldi a, 93
  ldi b, array_set
  ldi c, rva_restore
  jmp do_call
rva_restore:
  ld a, rva_line
  st a, line_no
  ld a, rva_line+1
  st a, line_no+1
  ld a, rva_bank
  st a, line_bank
  jmp do_return

.bank BASIC_BANK_110
; Команды R E: REM, RETURN, READ, RESTORE.
dispatch_re:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ld b, line_len
  cmp a, b
  jc dre_have
  jmp dre_error
dre_have:
  ld a, parse_pos
  ldi b, 2
  add a, b
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "M"
  cmp a, b
  jz dre_rem
  ldi b, "T"
  cmp a, b
  jz dre_return
  ldi b, "A"
  cmp a, b
  jz dre_read
  ldi b, "S"
  cmp a, b
  jz dre_restore
  jmp dre_error
dre_rem:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  jmp dre_done
dre_return:
  ld a, parse_pos
  ldi b, 6
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jz dre_error
  ldi a, 54
  ldi b, gosub_pop
  ldi c, dre_done
  jmp do_call
dre_read:
  ld a, parse_pos
  ldi b, 4
  add a, b
  st a, parse_pos
  ldi a, 108
  ldi b, read_statement
  ldi c, dre_done
  jmp do_call
dre_restore:
  ld a, parse_pos
  ldi b, 7
  add a, b
  st a, parse_pos
  ldi a, 106
  ldi b, read_reset
  ldi c, dre_done
  jmp do_call
dre_error:
  ldi a, 1
  st a, error
dre_done:
  jmp do_return

.bank BASIC_BANK_111
; Команды на R: RUN и R E ...
dispatch_r2:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc dr_error
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "U"
  cmp a, b
  jz dr_run
  ldi b, "E"
  cmp a, b
  jz dr_re
  jmp dr_error
dr_re:
  ldi a, 110
  ldi b, dispatch_re
  ldi c, dr_done
  jmp do_call
dr_run:
  ld a, parse_pos
  ldi b, 3
  add a, b
  st a, parse_pos
  ld a, running
  test a
  jnz dr_error
  ldi a, 38
  ldi b, run_program
  ldi c, dr_done
  jmp do_call
dr_error:
  ldi a, 1
  st a, error
dr_done:
  jmp do_return

; Определить: переменная/массив (банк 97) или функция (банк 89).
parse_ident:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc idf_error
idf_first_ok:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jnc idf_variable
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jnc idf_variable
idf_function:
  ldi a, 89
  ldi b, parse_function
  ldi c, idf_done
  jmp do_call
idf_variable:
  ldi a, 97
  ldi b, parse_scalar_or_array
  ldi c, idf_done
  jmp do_call
idf_error:
  ldi a, 1
  st a, error
idf_done:
  jmp do_return

.bank BASIC_BANK_112
BASIC_DUMMY_112 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_113
BASIC_DUMMY_113 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_114
BASIC_DUMMY_114 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_115
BASIC_DUMMY_115 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_116
BASIC_DUMMY_116 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_117
BASIC_DUMMY_117 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_118
BASIC_DUMMY_118 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_119
BASIC_DUMMY_119 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_120
BASIC_DUMMY_120 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_121
BASIC_DUMMY_121 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_122
BASIC_DUMMY_122 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_123
BASIC_DUMMY_123 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_124
BASIC_DUMMY_124 db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.bank BASIC_BANK_125
; Разобрать один строковый терм в буфер TERM.
parse_str_term:
  ldi a, 29
  ldi b, skip_spaces
  ldi c, st_after_skip
  jmp do_call
st_after_skip:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc st_have
  jmp st_error
st_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz st_literal
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc st_letter
  jmp st_error
st_literal:
  ldi a, 126
  ldi b, parse_str_literal_term
  ldi c, st_done
  jmp do_call
st_letter:
  ld a, parse_pos
  inc a
  ld b, line_len
  cmp a, b
  jc st_have_next
  jmp st_error
st_have_next:
  ld a, parse_pos
  inc a
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "$"
  cmp a, b
  jz st_var
  ldi b, "A"
  sub a, b
  ldi b, 26
  cmp a, b
  jc st_function
  jmp st_error
st_var:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, "A"
  sub a, b
  st a, key_char
  ldi a, 86
  ldi b, str_var_to_term
  ldi c, st_after_var
  jmp do_call
st_after_var:
  ld a, parse_pos
  ldi b, 2
  add a, b
  st a, parse_pos
  jmp st_done
st_function:
  ldi a, 91
  ldi b, parse_string_function
  ldi c, st_done
  jmp do_call
st_error:
  ldi a, 1
  st a, error
st_done:
  jmp do_return

.bank BASIC_BANK_126
lit_len db 0
lit_dst db 0
; Строковый литерал в TERM; parse_pos указывает на кавычку.
parse_str_literal_term:
  ld a, parse_pos
  inc a
  st a, parse_pos
  clr a
  st a, lit_len
  ldi a, STR_TERM_ADDR+1
  st a, lit_dst
lit_loop:
  ld a, parse_pos
  ld b, line_len
  cmp a, b
  jc lit_have
  jmp lit_error
lit_have:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  ldi b, 34
  cmp a, b
  jz lit_close
  ld a, lit_len
  ldi b, 15
  cmp a, b
  jc lit_store
  jmp lit_error
lit_store:
  ld a, parse_pos
  ldi b, line_buf
  add b, a
  ld a, b
  st a, bank_val
  ld a, lit_dst
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lit_after_write
  jmp do_call
lit_after_write:
  ld a, lit_len
  inc a
  st a, lit_len
  ld a, lit_dst
  inc a
  st a, lit_dst
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp lit_loop
lit_close:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ld a, lit_len
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lit_after_len
  jmp do_call
lit_after_len:
  ld a, parse_pos
  inc a
  st a, parse_pos
  jmp do_return
lit_error:
  ldi a, 1
  st a, error
  jmp do_return

.bank BASIC_BANK_127
lf_len db 0
lf_count db 0
; LEFT$(s,n): префикс разбирается в банке 91, здесь — аргументы и результат.
parse_left:
  ldi a, 96
  ldi b, left_prefix
  ldi c, lf_after_prefix
  jmp do_call
lf_after_prefix:
  ld a, error
  test a
  jnz lf_done
  ldi a, ","
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lf_after_comma
  jmp do_call
lf_after_comma:
  ld a, error
  test a
  jnz lf_done
  ldi a, 51
  ldi b, sf_num_arg
  ldi c, lf_after_num
  jmp do_call
lf_after_num:
  ld a, error
  test a
  jnz lf_done
  ldi a, ")"
  st a, key_char
  ldi a, 99
  ldi b, sf_expect_char
  ldi c, lf_after_close
  jmp do_call
lf_after_close:
  ld a, error
  test a
  jnz lf_done
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ldi a, STR_BUF_BANK
  ldi b, bank_read_stub
  ldi c, lf_after_len
  jmp do_call
lf_after_len:
  ld a, bank_val
  st a, lf_len
  ld a, expr_acc+1
  test a
  jns lf_nonneg
  clr a
  st a, lf_count
  jmp lf_write_len
lf_nonneg:
  test a
  jnz lf_whole
  ld a, expr_acc
  ld b, lf_len
  cmp a, b
  jc lf_use_low
  jmp lf_whole
lf_use_low:
  st a, lf_count
  jmp lf_write_len
lf_whole:
  ld a, lf_len
  st a, lf_count
lf_write_len:
  ldi a, STR_TERM_ADDR
  st a, bank_addr
  ld a, lf_count
  st a, bank_val
  ldi a, STR_BUF_BANK
  ldi b, bank_write_stub
  ldi c, lf_done
  jmp do_call
lf_done:
  jmp do_return
