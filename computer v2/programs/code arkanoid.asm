NOT_A equ 0x80 ; Код команды not a.
TRUE equ 0xff ; TRUE — все биты установлены.
FALSE equ 0x00 ; FALSE — все биты сброшены.
ldi c, TITLE ; Переходим к выводу названия игры в терминал.
ldi d, start
set_bank: ; Переключение банка памяти.
  st c, bank
  jmp d

add_score: ; Начисление очков.
  ld a, score ; Читаем текущее количество очков.
  inc a
  st a, score
  ldi b, 118 ; Если набрано 118 очков, значит, все блоки уничтожены.
  sub b, a
  jnz d ; Если условие не выполнено, продолжаем выполнение.
; Регистр B содержит 0.
  st b, bank
  jmp win ; Переходим к экрану победы.

coord_to_pos: ; Преобразование координат в адрес и позицию на дисплее.
  ldi c, 7 ; Выделяем номер позиции внутри байта.
  and c, a
  shr a ; Вычисляем адрес строки.
  shr a
  shr a
  shl b
  add b, a
  ldi a, 0b10000000 ; Формируем маску позиции.
  shr_loop:
    shr a
    dec c
    jns shr_loop
  rcl a
  jmp d ; Переходим к следующему этапу.

key_read_jmp: ; Переход к обработке движения ракетки.
  clr c
  st c, bank
  jmp key_read
void db 0, 0, 0, 0, 0, 0, 0
bat_x db 6 ; Центральная позиция ракетки.
; Параметры мяча.
collision db 0 ; Показывает, произошло ли столкновение по одной из осей.
end_timer_x db 2 ; Предельное значение таймера по оси X.
end_timer_y db 2 ; Предельное значение таймера по оси Y.
timer_x db 1 ; Таймер движения по оси X.
timer_y db 1 ; Таймер движения по оси Y.
speed_x db 1 ; Направление движения по оси X: 1 или −1.
speed_y db 0 - 1 ; Направление движения по оси Y: 1 или −1.
x db 0x06
y db 0x0e
score db 0, 0 ; Счёт игрока.
terminal db 0, 0
in_out db 0b00110101 ; Ввод-вывод: цветной дисплей, цифровой индикатор и терминал.
bank db 0
display_r db
0b00000000, 0b00000000,
0b00000000, 0b01110000,
0b00000000, 0b11111100,
0b00000001, 0b11111110,
0b00000011, 0b11111111,
0b00000111, 0b11111111,
0b00000111, 0b11111111,
0b00000111, 0b11111110,
0b00000011, 0b11111110,
0b00000001, 0b11111100,
0b00000100, 0b11111000,
0b00000010, 0b01110000,
0b00000110, 0b00000000,
0b00001100, 0b00000000,
0b00011000, 0b00000000,
0b00110000, 0b00000000
display_b db
0b00110000, 0b00000000,
0b01011000, 0b01110000,
0b01111000, 0b00001100,
0b00110000, 0b00000010,
0b00000000, 0b00000001,
0b00000000, 0b00000001,
0b00000000, 0b00000001,
0b00000000, 0b00000010,
0b00000100, 0b00000010,
0b00000110, 0b00000100,
0b00000111, 0b00001000,
0b00001111, 0b10010000,
0b00011110, 0b00000000,
0b00111100, 0b00000000,
0b01111000, 0b00000000,
0b00110000, 0b00000000

.bank KEY
; БАНК 1 — KEY: обработка ввода с клавиатуры и перемещения ракетки.
key_read: ; Обработка движения ракетки.
; Регистр C содержит 0.
  st c, collision ; Сбрасываем признак предыдущего столкновения.
  ldi d, check_game_over_jmp ; Заранее загружаем адрес перехода, чтобы сократить размер программы.
  ld c, bat_x ; Заранее загружаем координату ракетки.
  ld a, in_out ; Читаем состояние клавиатуры.
  ldi b, 0x11 ; Код клавиши влево.
  sub a, b
  jz bat_left
  dec a ; Код клавиши вправо (на 2 больше кода клавиши влево).
  dec a
  jnz d
bat_right: ; Перемещение ракетки вправо.
  ldi b, 0x5f ; Правый байт изображения ракетки.
  ld a, b
  shr a ; Если есть перенос, ракетка находится у правого края и сдвиг невозможен.
  jc d
  dec b ; Левый байт изображения ракетки.
  ld a, b
  shr a
  st a, b ; Обновляем изображение на дисплее.
  st a, 0x7e
  inc b ; Правый байт изображения ракетки.
  ld a, b
  rcr a ; Сдвигаем, учитывая перенос.
  st a, b
  st a, 0x7f
  inc c ; Обновляем координату ракетки после сдвига вправо.
  jmp d

bat_left: ; Аналогичная обработка перемещения ракетки влево.
  ldi b, 0x5e
  ld a, b
  shl a
  jc d
  inc b
  ld a, b
  shl a
  st a, b
  st a, 0x7f
  dec b
  ld a, b
  rcl a
  st a, b
  st a, 0x7e
  dec c
check_game_over_jmp:
  st c, bat_x ; Сохраняем обновлённую координату ракетки.
  ldi c, X_Y ; Переходим к проверке окончания игры.
  ldi d, check_game_over
  jmp set_bank
DRAW_BALL equ KEY
; Подраздел — DRAW BALL: отрисовка мяча.
draw_ball: ; Отрисовка мяча.
  ldi c, display_b
  add c, b
  ld d, c
  or d, a
  st d, c
  ldi c, display_r
  add c, b
  ld d, c
  or d, a
  st d, c
  jmp key_read ; Переходим к обработке движения ракетки.
WIN equ KEY
; Подраздел — WIN: вывод экрана победы.
win:
  ldi a, 0b00010000 ; Включаем монохромный дисплей.
  st a, in_out
  ldi b, win_loop
  ldi c, win_image
  ldi d, display_r
win_loop:
  ld a, c
  st a, d
  inc d
  inc c
  jnz b
hlt
void2 db 0, 0, 0, 0, 0
win_image db ; Изображение победы.
0b00000000, 0b00000000,
0b10001000, 0b00000000,
0b10001001, 0b10010010,
0b01010010, 0b01010010,
0b00100010, 0b01010010,
0b00100010, 0b01010010,
0b00100001, 0b10001110,
0b00000000, 0b00000000,
0b00000001, 0b00000001,
0b10001000, 0b00111001,
0b10001011, 0b00100101,
0b10101001, 0b00100101,
0b10101001, 0b00100100,
0b01010011, 0b10100101,
0b00000000, 0b00000000,
0b00000000, 0b00000000

.bank X_Y
; БАНК 2 — X_Y: перемещение мяча по осям X и Y.
check_game_over: ; Проверка условия окончания игры.
  ld b, y ; Читаем координату Y мяча.
  ldi d, 15 ; Если Y = 15 (нижний ряд), значит, мяч не был отбит и игрок проиграл.
  cmp d, b
  jz game_over_jmp
test_x: ; Проверка столкновения с левой или правой границей.
  ld a, x ; Читаем координату X мяча.
  ld c, speed_x ; Читаем направление движения по оси X.
  add a, c ; Смещаем координату по направлению движения.
  js collision_x ; Если координата стала отрицательной, мяч столкнулся с левой границей.
; Регистр D содержит значение 15.
  cmp d, a ; Если координата превысила 15, мяч столкнулся с правой границей.
  jc collision_x
; Регистр B уже содержит координату Y.
  ldi d, check_blue_x ; Преобразуем координаты в адрес и маску позиции.
  jmp coord_to_pos

check_blue_x: ; Проверка столкновения с синим блоком.
  ldi c, display_b
  add c, b
  ld d, c ; Если мяч столкнулся с блоком, переходим к его удалению.
  and d, a
  jnz collision_block_x
check_red_x: ; Проверка столкновения с красным блоком.
  ldi c, display_r
  add c, b
  ld d, c ; Если мяч столкнулся с блоком, меняем его цвет.
  and d, a
  jz test_y
  ld d, c ; Удаляем красный блок.
  xor d, a
  st d, c
  ldi c, display_b
  add c, b
collision_block_x: ; Если столкновение произошло с синим блоком, удаляем его.
; Если столкновение произошло с красным блоком, вместо него появляется синий.
  ld d, c
  xor d, a
  st d, c
  ldi d, collision_x ; Начисляем очки.
  jmp add_score

collision_x:
  ld d, speed_x ; Меняем направление движения по оси Y.
  neg d
  st d, speed_x
  ldi d, TRUE ; Устанавливаем столкновение.
  st d, collision
test_y: ; Проверка столкновения с верхней или нижней границей.
  ld b, y ; Читаем координату Y мяча.
  ld c, speed_y ; Смещаем координату по направлению движения.
  add b, c
  js collision_y_jmp ; Если координата стала отрицательной, мяч столкнулся с верхней границей.
  ld a, x ; Преобразуем координату в адрес и маску позиции.
  ldi d, check_blue_y
  jmp coord_to_pos

check_blue_y: ; Проверка столкновения с синим блоком.
  ldi c, display_b
  add c, b
  ld d, c
  and d, a
  jnz collision_block_y
check_red_y: ; Проверка столкновения с красным блоком.
  ldi c, display_r
  add c, b
  ld d, c
  and d, a
  jz test_xy_jmp
  ld d, c
  xor d, a
  st d, c
  ldi c, display_b
  add c, b
collision_block_y:
  ldi d, 31 ; Если мяч находится в нижнем ряду, значит, он коснулся ракетки.
; В этом случае не нужно удалять часть ракетки и начислять очки.
  sub d, b
  shr d
  jz collision_y_jmp
  ld d, c
  xor d, a
  st d, c
  ldi d, collision_y_jmp
  jmp add_score

collision_y_jmp: ; Продолжение обработки столкновения в банке 3.
  ldi c, COLLISION_Y
  ldi d, collision_y
  jmp set_bank

test_xy_jmp: ; Если столкновения не было, переходим к проверке диагонального перемещения мяча.
  ldi c, XY
  ldi d, test_xy
  jmp set_bank

game_over_jmp: ; Переход к экрану поражения.
  ldi c, GAME_OVER
  ldi d, game_over
  jmp set_bank

.bank COLLISION_Y
; БАНК 3 — COLLISION_Y: проверка столкновений мяча с объектами по оси Y.
collision_y:
  ld d, speed_y ; Меняем направление движения по оси Y.
  neg d
  st d, speed_y
  ldi d, TRUE ; Устанавливаем столкновение.
  st d, collision
check_collision_bat:
  ld b, y ; Если мяч находится в предпоследнем ряду, значит, он коснулся ракетки.
  ldi d, 14
  cmp d, b
  jnz test_xy
  ldi d, update_timer ; Заранее загружаем адрес перехода, чтобы сократить размер программы.
  ldi c, 6 ; Заранее записываем значение 6, чтобы сократить размер программы.
  ld a, x ; Если мяч коснулся центра ракетки, уменьшаем горизонтальную составляющую скорости.
  ld b, bat_x
  cmp b, a
  jz bat_center
bat_edge: ; Увеличиваем горизонтальную составляющую скорости.
  ld a, end_timer_x ; Читаем таймер движения по оси X.
  dec a ; Уменьшаем значение, чтобы мяч чаще перемещался по оси X.
  dec a
  jz bat_edge2 ; Значение таймера должно оставаться больше нуля.
  st a, end_timer_x ; Сохраняем обновлённое значение таймера.
  jmp d

bat_edge2:
  ld b, end_timer_y ; Читаем таймер движения по оси Y.
  inc b ; Увеличиваем значение, чтобы мяч реже перемещался по оси Y.
  inc b
  cmp c, b ; Если превышен предел (6), оставляем прежнее значение.
  jc d
  st b, end_timer_y ; Сохраняем обновлённое значение таймера.
  jmp d

bat_center: ; Уменьшаем горизонтальную составляющую скорости.
; Аналогично обработке столкновения с краем ракетки, но мяч чаще движется по оси Y и реже — по оси X.
  ld b, end_timer_y
  dec b
  dec b
  jz bat_center2
  st b, end_timer_y
  jmp d

bat_center2:
  ld a, end_timer_x
  inc a
  inc a
  cmp c, a
  jc d
  st a, end_timer_x
update_timer: ; Обновляем таймеры, чтобы после столкновения с ракеткой мяч сразу начал движение в обратном направлении.
  ld c, end_timer_x
  ld d, end_timer_y
  dec c
  dec d
  st c, timer_x
  st d, timer_y
XY equ COLLISION_Y
; Подраздел — XY: проверка столкновений при диагональном перемещении мяча.
test_xy:
  ld c, collision ; Если произошло столкновение с одной из границ мяча,.
; Пропускаем проверку диагонального столкновения и переходим к управлению ракеткой.
  test c
  jnz key_read_jmp
  ld a, x ; Читаем координаты мяча.
  ld b, y
  ld c, speed_x ; Смещаем координаты в соответствии с направлением движения.
  ld d, speed_y
  add a, c
  add b, d
  ldi d, check_blue_xy ; Преобразуем координаты в адрес и маску позиции.
  jmp coord_to_pos

check_blue_xy: ; Проверка столкновения с синим блоком.
  ldi c, display_b
  add c, b
  ld d, c
  and d, a
  jnz collision_block_xy_jmp
check_red_xy: ; Проверка столкновения с красным блоком.
  ldi c, display_r
  add c, b
  ld d, c
  and d, a
  jz move_jmp
  ld d, c
  xor d, a
  st d, c
collision_block_xy_jmp: ; Продолжение обработки столкновения в банке 4.
  ldi c, COLLISION_XY
  ldi d, collision_block_xy
  jmp set_bank

move_jmp: ; Переход к перемещению мяча.
  ldi c, MOVE
  ldi d, move
  jmp set_bank

.bank TITLE
; БАНК 4 — TITLE: вывод названия игры и обработка диагональных столкновений мяча.
title db "\n\n\nDIONAKRA  " ; Название игры в обратном порядке.
start:
  ldi b, title_loop
  ldi c, start - 1
  ldi d, terminal
title_loop:
  ld a, c
  st a, d
  dec c
  js b
ldi c, INIT ; Переходим к очистке дисплея.
ldi d, clear_display
jmp set_bank
COLLISION_XY equ TITLE
; Подраздел — COLLISION XY: обработка диагональных столкновений мяча.
collision_block_xy:
  ldi d, 31 ; Аналогично обработке столкновения по оси Y.
  sub d, b
  shr d
  jz collision_xy
  ldi c, display_b
  add c, b
  ld d, c
  xor d, a
  st d, c
  ldi d, collision_xy
  jmp add_score

collision_xy:
  ld c, speed_x ; Меняем направление движения по обеим осям.
  ld d, speed_y
  neg c
  neg d
  st c, speed_x
  st d, speed_y
  jmp key_read_jmp ; Переходим к обработке движения ракетки.
MOVE equ TITLE
; Подраздел — MOVE: перемещение мяча.
move:
  ld a, x ; Читаем текущие координаты мяча.
  ld b, y
  ldi d, delete_ball
  jmp coord_to_pos

delete_ball: ; Стираем изображение мяча с дисплея.
  ldi c, display_b
  add c, b
  ld d, c
  xor d, a
  st d, c
  ldi c, display_r
  add c, b
  ld d, c
  xor d, a
  st d, c
test_move_x:
  ld a, timer_x ; Читаем текущее значение таймера.
  ld b, end_timer_x ; Если таймер достиг предельного значения, перемещаем мяч.
  inc a
  cmp b, a
  jnz save_timer_x
move_x:
  clr a
  ld b, x
  ld c, speed_x
  add b, c
  st b, x
save_timer_x:
  st a, timer_x ; Обновляем значение таймера.
test_move_y: ; Аналогично таймеру X, но для оси Y.
  ld a, timer_y
  ld b, end_timer_y
  inc a
  cmp b, a
  jnz save_timer_y
move_y:
  clr a
  ld b, y
  ld c, speed_y
  add b, c
  st b, y
save_timer_y:
  st a, timer_y
move_ball:
  ld a, x ; Читаем обновлённые координаты мяча.
  ld b, y
  ldi d, draw_ball_jmp
  jmp coord_to_pos

draw_ball_jmp: ; Переходим к отрисовке мяча.
  clr c
  ldi d, draw_ball
  jmp set_bank

.bank INIT
; БАНК 5 — INIT: инициализация игрового поля и обработка завершения игры.
clear_display: ; Очищаем область заставки на дисплее.
  clr a
  ldi b, clear_display_loop
  ldi d, display_r
clear_display_loop:
  st a, d
  inc d
  jns b
show_score:
; Регистр A уже содержит 0.
  st a, score ; Выводим 0 на цифровой индикатор.
red_blocks: ; Отрисовываем красные блоки.
  ldi d, display_r + 4
blocks_start:
  ldi b, blocks_size
  ldi c, blocks
blocks_loop:
  ld a, c
func: nop ; Команда, которая будет заменена при настройке цвета блоков.
  st a, d
  inc c
  inc d
  dec b
  jnz blocks_loop
blocks_loop_jmp:
  jmp blue_blocks ; Адрес перехода, который будет изменён при настройке отрисовки блоков.

blue_blocks:
  ldi a, NOT_A ; Заменяем команду: синие блоки формируются инверсией красных.
  st a, func
  ldi a, set_bat_ball ; Изменяем адрес перехода для следующего этапа.
  st a, blocks_loop_jmp + 1
  ldi d, display_b + 4
  jmp blocks_start ; Повторяем вывод для синих блоков.

set_bat_ball: ; Отрисовываем мяч и ракетку.
  ldi a, 0b00000111
  st a, display_r + 30
  st a, display_b + 30
  ldi a, 0b00000010
  st a, display_r + 28
  st a, display_b + 28
  clr c ; Переходим к обработке движения ракетки.
  ldi d, key_read
  jmp set_bank
blocks db ; Шаблон расположения блоков.
0b00000000, 0b00000000,
0b00010100, 0b00101000,
0b00111110, 0b01111100,
0b00011100, 0b00111000,
0b00001000, 0b00010000,
0b00000000, 0b00000000
blocks_size equ $ - blocks
GAME_OVER equ INIT
; Подраздел — GAME OVER: вывод экрана поражения.
game_over: ; Экран поражения.
  ldi a, 0b00010000 ; Включаем монохромный дисплей.
  st a, in_out
  ldi b, game_over_loop
  ldi c, game_over_image
  ldi d, display_r
game_over_loop: ; Выводим изображение Game Over.
  ld a, c
  st a, d
  inc d
  inc c
  jnz b
hlt
void6 db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
game_over_image db ; Изображение экрана поражения.
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b01100000, 0b00000000,
0b10001001, 0b10100010,
0b10100101, 0b01010101,
0b10101101, 0b01010110,
0b01101101, 0b01010011,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b01100000, 0b00000000,
0b10010101, 0b00100111,
0b10010101, 0b01010100,
0b10010101, 0b01100100,
0b01100010, 0b00110100,
0b00000000, 0b00000000,
0b00000000, 0b00000000




;дискета:
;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
