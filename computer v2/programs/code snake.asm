KEY_RIGHT equ 0x13 ; Код клавиши "вправо".
KEY_UP equ 0x12 ; Код клавиши "вверх".
KEY_LEFT equ 0x11 ; Код клавиши "влево".
KEY_DOWN equ 0x14 ; Код клавиши "вниз".
ldi d, display_r ; Начало дисплея.
ldi b, clear_loop ; Сохраняем адрес цикла для ускорения работы.
; Регистр a пустой.
clear_loop: ; Цикл для очистки дисплея.
  st a, d ; Стираем байт на дисплее.
  inc d ; Переходим к следующему байту.
  jns b ; Если не вышли за пределы дисплея, продолжаем очистку.
ldi a, 0b00011100 ; Выводим змейку.
st a, 0x7a
ld a, head_pos ; Выводим голову змейки.
st a, 0x5a
jmp apple_random

set_bank:
  st c, bank
  jmp d
; После съедения яблока переходим к генерации нового.
other_bank:
  clr c
  st c, bank
  jmp apple_random
void db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0
next db 0 ; Переход после сохранения направления головы.
save db 0 ; Адрес для хранения важных значений.
last_cell_adress db snake ; Адрес клеток змейки.
last_cell_pos db 4 ; Число сдвигов для определения направления последней клетки змейки.
last_key db KEY_RIGHT ; Последнее направление движения змейки (изначально вправо).
lock_key db KEY_LEFT ; Клавиша, противоположная текущему направлению движения.
tail_adress db 0x7a ; Адрес хвоста на дисплее.
tail_pos db 0b00010000 ; Позиция хвоста внутри байта дисплея.
head_adress db 0x7a ; Адрес головы на дисплее.
head_pos db 0b00000100 ; Позиция головы внутри байта дисплея.
apple_adress db 0 ; Адрес яблока на дисплее.
apple_pos db 0 ; Позиция яблока внутри байта дисплея.
score db 2 ; Длина змейки (количество очков).
numX256 db 0
terminal db 0
terminal_art db 0
in_out db 0b00110101 ; Ввод-вывод (подключаем цветной дисплей,.
; Цифровой индикатор и терминал).
bank db 0
display_r   db  0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00001000, 0b00000000,
                0b00000000, 0b00000100,
                0b00100000, 0b00001000,
                0b11000000, 0b00011110,
                0b01000000, 0b00101111,
                0b00000000, 0b00111111,
                0b00000000, 0b00111111,
                0b00000000, 0b00011110,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000
display_b   db  0b00000000, 0b00000000,
                0b00000000, 0b00000000,
                0b00011100, 0b00000000,
                0b00111111, 0b00000000,
                0b00111111, 0b10000100,
                0b00111101, 0b10001000,
                0b11000001, 0b10000000,
                0b01001111, 0b10000000,
                0b00011111, 0b00000000,
                0b00110000, 0b00000000,
                0b00110000, 0b00000000,
                0b00111111, 0b10000000,
                0b00011111, 0b11000000,
                0b00000000, 0b11111000,
                0b00000000, 0b00000000,
                0b00000000, 0b00000000

.bank START
; БАНК 1 — START: чтение клавиатуры и первая генерация яблока.
apple_random:
  ld a, score ; Смотрим, не превысила ли длина 200.
  ldi b, 256 - 200
  add a, b
  jnc apple_random1 ; Если нет, генерируем яблоко первым способом.
; Если да, то вторым способом.
  ldi c, RANDOM_2
  ldi d, apple_random2
  jmp set_bank

apple_random1:
  rnd a ; Генерируем случайное число.
  ldi c, 7 ; Смотрим последние 3 бита (в регистре c будет число от 0 до 7).
  and c, a
  ldi b, 0b10000000 ; Сдвигаем положение на случайное число от 0 до 7.
; Это обеспечивает случайную позицию яблока в байте.
  loop:
    shr b
    dec c
    jns loop
  rcl b
; Сдвигаем a 3 раза.
  shr a
  shr a
  shr a
; Прибавляем адрес дисплея и получаем случайный адрес на дисплее для яблока.
  ldi c, 0x40
  add a, c
; Проверка на попадание яблока на змейку.
  mov d, a
  shr c ; 0x20.
  add d, c ; Переключаемся на синий дисплей.
  ld c, d ; Читаем байт синего дисплея.
  and c, b ; Если попали на змейку, начинаем сначала.
  jnz apple_random1
end_apple_random:
  st a, apple_adress ; Сохраняем адрес яблока.
  st b, apple_pos ; Сохраняем позицию в байте яблока.
; Выводим яблоко на дисплей.
  ld c, a
  or c, b
  st c, a
add_score:
; Прибавляем длину.
  ld a, score
  inc a
  st a, score
; Если длина стала 255, переходим к победе.
  not a
  jnz add_last_cell
  ldi c, END
  ldi d, win_start
  jmp set_bank

add_last_cell:
  ld a, last_cell_pos ; Читаем позицию последней клетки.
  dec a ; Уменьшаем количество сдвигов на 2.
  dec a
  jns save_last_cell ; Если число неотрицательно, сохраняем позицию.
  ldi a, 6 ; Если отрицательное, обновляем количество сдвигов.
  ld b, last_cell_adress ; Увеличиваем на 1 адрес последней клетки.
  inc b
  st b, last_cell_adress
save_last_cell:
  st a, last_cell_pos
key_read:
  ldi c, MOVE
  ld a, in_out ; Key_read + 2.
  ld b, lock_key ; Если она запретная, читаем заново.
  xor b, a
  jz key_read + 2
; Клавиша "вправо".
  ldi b, KEY_RIGHT ; Key_read + 9.
  xor b, a
  jz right
; Клавиша "влево".
  ldi b, KEY_LEFT
  xor b, a
  jz left
; Клавиша "вверх".
  ldi b, KEY_UP
  xor b, a
  jz up
; Клавиша "вниз".
  ldi b, KEY_DOWN
  xor b, a
  jz down
; Если введена не одна из доступных клавиш, проверяем последнюю.
  ld a, last_key
  jmp key_read + 9
; Регистр c уже содержит 2 (2-й банк).
right:
  ldi d, right_start ; Вправо.
  jmp set_bank

left:
  ldi d, left_start ; Влево.
  jmp set_bank

up:
  ldi d, up_start ; Вверх.
  jmp set_bank

down:
  ldi d, down_start ; Вниз.
  jmp set_bank

.bank MOVE
; БАНК 2 — MOVE: перемещение змейки и проверка завершения игры.
right_start:
  st a, last_key ; Сохраняем введённое направление.
  ldi a, KEY_LEFT ; Задаём новое запретное направление.
  st a, lock_key
  ld a, head_pos ; Читаем позицию головы в байте.
  ld b, head_adress ; Читаем адрес головы на дисплее.
  shr a ; Сдвигаем позицию вправо.
  jnc next_jmp ; Если граница байта не пересечена, сохраняем новую позицию.
  mov c, b ; Нечётный адрес означает, что голова достигла правого края.
; И завершаем игру.
  shr c
  jc game_over
; Задаём новую позицию и увеличиваем адрес.
  ldi a, 0b10000000
  inc b
  jmp next_jmp
; То же самое, что и для правой, но наоборот.
left_start:
  st a, last_key
  ldi a, KEY_RIGHT
  st a, lock_key
  ld a, head_pos
  ld b, head_adress
  shl a
  jnc next_jmp
  mov c, b
  shr c
  jnc game_over
  ldi a, 0b00000001
  dec b
  jmp next_jmp

up_start:
  st a, last_key
  ldi a, KEY_DOWN
  st a, lock_key
  ld a, head_pos ; Читаем позицию головы.
  ld b, head_adress ; Читаем адрес головы.
  ldi c, 0x60 ; Проверяем, не достигла ли голова верхней границы.
  xor c, b
  shr c
  jz game_over
  dec b ; Сдвигаем адрес вверх.
  dec b
  jmp next_jmp
; То же самое, что и для верхней, но наоборот.
down_start:
  st a, last_key
  ldi a, KEY_UP
  st a, lock_key
  ld a, head_pos
  ld b, head_adress
  ldi c, 0x7e
  xor c, b
  shr c
  jz game_over
  inc b
  inc b
next_jmp:
; Проверяем столкновение с хвостом.
  ld c, b
  and c, a
  jnz game_over
  st b, save
  ld c, head_pos ; Читаем старую позицию.
  ld d, head_adress ; Читаем старый адрес.
  ldi b, 0x20 ; Переходим на красный дисплей.
  sub d, b
  ld b, d ; Убираем голову.
  xor b, c
  st b, d
  ld b, save ; Читаем b обратно.
  st a, head_pos ; Сохраняем новые координаты головы змейки.
  st b, head_adress
  ld c, b ; Выводим синюю часть головы на дисплей.
  or c, a
  st c, b
  ldi c, COLLISION
  ldi d, next_jmp2
  jmp set_bank
; Переход к концу игры.
game_over:
  ldi c, END
  ldi d, game_over_start
  jmp set_bank

.bank COLLISION
; БАНК 3 — COLLISION: обработка столкновений, перемещение хвоста и генерация яблок.
; Отвечает за обработку коллизий с яблоком, перемещение хвоста.
; И вторую генерацию яблока.
; Подраздел — COLLISION.
next_jmp2:
  ldi c, 0x20 ; Выводим красную часть головы на дисплей.
  sub b, c
  ld c, b
  or c, a
  st c, b
check_collision_apple:
  ld b, apple_pos ; Проверяем столкновение с яблоком.
  xor a, b
  jnz jmp_bank_4
  ldi c, 0x20
  ld a, head_adress
  ld b, apple_adress
  add b, c
  xor a, b
  jnz jmp_bank_4
eating_apple:
; Если есть столкновение, меняем адрес перехода.
; После сохранения направления головы и переходим к ней.
  ldi a, other_bank
  st a, next
  ldi c, SNAKE
  ldi d, save_head_cell
  jmp set_bank

jmp_bank_4:
; Если столкновения нет, восстанавливаем адрес перехода.
; И идём удалять хвост.
  ldi a, loop3_start
  st a, next
  ldi c, SNAKE
  ldi d, delete_tail
  jmp set_bank
TAIL equ COLLISION
; Подраздел — TAIL: обработка хвоста змейки.
new_tail2:
  ldi d, save_tail ; Сохраняем адрес перехода, чтобы использовать меньше байт.
  ld b, tail_adress ; Заранее читаем адрес хвоста.
  ld a, tail_pos ; Заранее читаем позицию хвоста в байте.
  ld c, save ; Читаем сохранённое направление хвоста.
  dec c
  js tail_down ; Вниз.
  dec c
  js tail_left ; Влево.
  dec c
  js tail_up ; Вверх.
; Вправо.
tail_right:
  shr a ; Сдвигаем позицию вправо.
  jnc d ; Если перехода между байтами нет, переходим к сохранению.
  ldi a, 0b10000000 ; Если переход есть, перемещаем позицию в левый край.
  inc b ; Сдвигаем адрес вправо.
  jmp d ; Переходим к сохранению.

tail_up:
  dec b ; Сдвигаем позицию вверх.
  dec b
  jmp d ; Переходим к сохранению.

tail_left:
; То же самое, что и для правой, но наоборот.
  shl a
  jnc d
  ldi a, 0b00000001
  dec b
  jmp d

tail_down:
; То же самое, что и для верхней, но наоборот.
  inc b
  inc b
save_tail:
  st a, tail_pos ; Сохраняем новые координаты хвоста.
  st b, tail_adress
end:
  clr c ; Переходим на чтение клавиши.
  ldi d, key_read
  jmp set_bank
RANDOM_2 equ COLLISION
; Подраздел — RANDOM 2: дополнительная генерация яблока.
apple_random2:
  ld c, score ; Читаем счёт.
  inc c ; Прибавляем 1 (змейка уже длиннее на 1, чем указано в счёте).
  neg c ; C = 256 - c.
  rnd d ; Генерируем случайное число.
  ldi b, mod_d_c ; Сохраняем адрес цикла для его ускорения.
mod_d_c:
  sub d, c ; Вычитаем, пока число не станет ниже нуля.
  jnc b
add d, c ; Складываем обратно и получаем остаток от деления d на c.
ldi a, 0x5f ; Адрес яблока (для удобства на синем дисплее).
random_loop1:
  inc a ; Прибавляем 1.
  ldi b, 0b10000000 ; Перемещаем позицию яблока в начало.
  random_loop2:
    ld c, a ; Читаем байт по адресу на дисплее.
    and c, b ; Если попали на хвост змейки, переходим в конец.
    jnz end_random2
    dec d ; Если нет, убавляем счётчик.
    js end_random ; Если счётчик ниже нуля, выходим из цикла.
  end_random2:
    shr b ; Сдвигаем позицию вправо.
    jnc random_loop2 ; Если не сдвинули за край байта, начинаем сначала.
  jmp random_loop1 ; Если сдвинули, смещаем адрес.

end_random:
  ldi c, 0x20 ; Переходим на красный дисплей.
  sub a, c
  clr c ; Переходим на сохранение яблока на дисплей.
  ldi d, end_apple_random
  jmp set_bank

.bank SNAKE
; БАНК 4 — SNAKE: хранение и обработка направлений движения хвоста змейки.
delete_tail:
; Удаляем хвост.
  ld a, tail_pos
  ld b, tail_adress
  ld c, b
  xor c, a
  st c, b
new_tail:
; Сохраняем следующее направление хвоста.
  ld a, snake
  clr b
  shl a
  rcl b
  shl a
  rcl b
  st b, save
save_head_cell:
; Сохраняем направление головы.
  ld a, last_cell_pos
  ld b, last_cell_adress
  ld c, last_key ; Направление головы можно узнать по.
; Двум последним битам нажатой клавиши.
  ldi d, 3
  and c, d
loop2:
  shl c ; Сдвигаем направление на нужную позицию.
  dec a
  jns loop2
rcr c
ld d, b
or d, c
st d, b
ld a, next ; Читаем адрес перехода.
jmp a ; Переходим по адресу.

loop3_start:
  ldi c, snake ; Вычисляем количество итераций цикла.
  sub b, c
loop3:
  ld d, c ; Читаем текущие направления.
  inc c
  ld a, c ; Читаем следующие направления.
; Сдвигаем.
  shl a
  rcl d
  shl a
  rcl d
  dec c
  st d, c
  inc c
; Если направления ещё остались, повторяем итерацию.
  dec b
  jns loop3
; Переходим к определению нового хвоста.
ldi c, TAIL
ldi d, new_tail2
jmp set_bank
; Все направления для максимально длинной змейки.
snake db 0b11110000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000
fill db 0b00000000 ; Если змейка достигнет почти максимальной длины,.
; Пустые направления берутся отсюда.

.bank END
; БАНК 5 — END: вывод сообщений о победе и поражении.
; Развёрнутый текст конца игры.
game_over_text db "!niaga yrT \n!gniyalp  \nrof sknahT \n!revo emaG "
game_over_start:
  ldi b, game_over_start - 1
  ldi c, terminal ; Адрес вывода символа.
  ldi d, game_over_loop_text
game_over_loop_text:
  ld a, b
  st a, c ; Выводим в терминал.
  dec b ; Если символы ещё остались, продолжаем.
  js d
hlt

win_start:
; Аналогично с проигрышем выводим победный текст.
  ldi b, win_text
  ldi c, terminal
  ldi d, win_loop_text
win_loop_text:
  ld a, b
  st a, c
  inc b
  jnz d
inc c ; Адрес 0x3d для произвольной графики.
ldi a, 0b00111000 ; Левая половина онигири.
ldi b, 0b01000100
ldi d, 0b01110010
; Сохраняем левую половину онигири.
st a, c
st b, c
st d, c
; Правая половина онигири зеркально симметрична левой.
st d, c
st b, c
st a, c
hlt
void6 db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0
; Победный текст.
win_text db "  You win!\n\nTake an\nonigiri — "


;дискета:
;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
