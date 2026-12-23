KEY_RIGHT equ 0x13 ;код клавиши "вправо"
KEY_UP equ 0x12 ;код клавиши "вверх"
KEY_LEFT equ 0x11 ;код клавиши "влево"
KEY_DOWN equ 0x14 ;код клавиши "вниз"
ldi d, display_r ;начало дисплея
ldi b, clear_loop ;сохраняем адрес цикла для ускорения работы
;регистр a пустой
clear_loop: ;цикл для очистки дисплея
  st a, d ;стираем байт на дисплее
  inc d ;переходим к следующему байту
  jns b ;если не вышли за пределы дисплея, продолжаем очистку
ldi a, 0b00011100 ;выводим змейку
st a, 0x7a
ld a, head_pos ;выводим голову змейки
st a, 0x5a
jmp apple_random
set_bank:
  st c, bank ;сохраняем банк
  jmp d ;переходим к следующему блоку
;после съедения яблока переходим к генерации нового
other_bank:
  clr c
  st c, bank
  jmp apple_random
void db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0
next db 0 ;переход после сохранения направления головы
save db 0 ;адрес для хранения важных значений
last_cell_adress db snake ;адрес клеток змейки
last_cell_pos db 4 ;количество итераций для выравнивания направления клетки змейки
last_key db KEY_RIGHT ;последнее направление змейки (изначально вправо)
lock_key db KEY_LEFT ;запретная клавиша (противоположна направлению змейки)
tail_adress db 0x7a ;адрес хвоста на дисплее
tail_pos db 0b00010000 ;положение в байте хвоста на дисплее
head_adress db 0x7a ;адрес головы на дисплее
head_pos db 0b00000100 ;положение в байте головы на дисплее
apple_adress db 0 ;адрес яблока на дисплее
apple_pos db 0 ;положение в байте яблока на дисплее
score db 2 ;длина (очки)
numX256 db 0
terminal db 0 ;вывод символов
terminal_art db 0 ;вывод графики
in_out db 0b00110101 ;ввод-вывод (подключаем цветной дисплей,
;цифровой индикатор и терминал)
bank db 0 ;банк
;заставка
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
;BANK 1: BANK START — отвечает за первую генерацию яблока и чтение клавиатуры
apple_random:
  ld a, score ;смотрим, не превысила ли длина 200
  ldi b, 256 - 200
  add a, b
  jnc apple_random1 ;если нет, генерируем яблоко первым способом
  ;если да, то вторым способом
  ldi c, RANDOM_2
  ldi d, apple_random2
  jmp set_bank
apple_random1:
  rnd a ;генерируем случайное число
  ldi c, 7 ;смотрим последние 3 бита (в регистре c будет число от 0 до 7)
  and c, a
  ldi b, 0b10000000 ;сдвигаем положение на случайное число от 0 до 7
  ;это обеспечивает случайную позицию яблока в байте
  loop:
    shr b
    dec c
    jns loop
  rcl b
  ;сдвигаем a 3 раза
  shr a
  shr a
  shr a
  ;прибавляем адрес дисплея и получаем случайный адрес на дисплее для яблока
  ldi c, 0x40
  add a, c
  ;проверка на попадание яблока на змейку
  mov d, a
  shr c ;0x20
  add d, c ;переключаемся на синий дисплей
  ld c, d ;читаем байт синего дисплея
  and c, b ;если попали на змейку, начинаем сначала
  jnz apple_random1
end_apple_random:
  st a, apple_adress ;сохраняем адрес яблока
  st b, apple_pos ;сохраняем позицию в байте яблока
  ;выводим яблоко на дисплей
  ld c, a
  or c, b
  st c, a
add_score:
  ;прибавляем длину
  ld a, score
  inc a
  st a, score
  ;если длина стала 255, переходим к победе
  not a
  jnz add_last_cell
  ldi c, END
  ldi d, win_start
  jmp set_bank
add_last_cell:
  ld a, last_cell_pos ;читаем позицию последней клетки
  dec a ;уменьшаем количество сдвигов на 2
  dec a
  jns save_last_cell ;если число неотрицательное, сохраняем позицию
  ldi a, 6 ;если отрицательное, обновляем количество сдвигов
  ld b, last_cell_adress ;увеличиваем на 1 адрес последней клетки
  inc b
  st b, last_cell_adress
save_last_cell:
  st a, last_cell_pos
key_read:
  ldi c, MOVE
  ;читаем клавишу
  ld a, in_out ;key_read + 2
  ld b, lock_key ;если она запретная, читаем заново
  xor b, a
  jz key_read + 2
  ;клавиша "вправо"
  ldi b, KEY_RIGHT ;key_read + 9
  xor b, a
  jz right
  ;клавиша "влево"
  ldi b, KEY_LEFT
  xor b, a
  jz left
  ;клавиша "вверх"
  ldi b, KEY_UP
  xor b, a
  jz up
  ;клавиша "вниз"
  ldi b, KEY_DOWN
  xor b, a
  jz down
  ;если введена не одна из доступных клавиш, проверяем последнюю
  ld a, last_key
  jmp key_read + 9
;регистр c уже содержит 2 (2-й банк)
right:
  ldi d, right_start ;вправо
  jmp set_bank
left:
  ldi d, left_start ;влево
  jmp set_bank
up:
  ldi d, up_start ;вверх
  jmp set_bank
down:
  ldi d, down_start ;вниз
  jmp set_bank
.bank MOVE
;BANK 2: BANK MOVE — отвечает за движение змейки и проверку на конец игры
right_start:
  st a, last_key ;сохраняем введённое направление
  ldi a, KEY_LEFT ;задаём новое запретное направление
  st a, lock_key
  ld a, head_pos ;читаем позицию головы в байте
  ld b, head_adress ;читаем адрес головы на дисплее
  shr a ;сдвигаем позицию вправо
  jnc next_jmp ;если не вышли за рамки, переходим к сохранению
  mov c, b ;если адрес нечётный, значит мы упёрлись в правый край
  ;и завершаем игру
  shr c
  jc game_over
  ;задаём новую позицию и увеличиваем адрес
  ldi a, 0b10000000
  inc b
  jmp next_jmp
;то же самое, что и для правой, но наоборот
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
  ld a, head_pos ;читаем позицию головы
  ld b, head_adress ;читаем адрес головы
  ldi c, 0x60 ;проверяем столкновение с верхней стеной
  xor c, b
  shr c
  jz game_over
  dec b ;сдвигаем адрес вверх
  dec b
  jmp next_jmp
;то же самое, что и для верхней, но наоборот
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
  ;проверяем столкновение с хвостом
  ld c, b
  and c, a
  jnz game_over
  st b, save ;сохраняем регистр b
  ld c, head_pos ;читаем старую позицию
  ld d, head_adress ;читаем старый адрес
  ldi b, 0x20 ;переходим на красный дисплей
  sub d, b
  ld b, d ;убираем голову
  xor b, c
  st b, d
  ld b, save ;читаем b обратно
  st a, head_pos ;сохраняем новые координаты головы змейки
  st b, head_adress
  ld c, b ;выводим синюю часть головы на дисплей
  or c, a
  st c, b
  ldi c, COLLISION
  ldi d, next_jmp2
  jmp set_bank
;переход к концу игры
game_over:
  ldi c, END
  ldi d, game_over_start
  jmp set_bank
.bank COLLISION
;BANK 3: BANK TAIL, BANK COLLISION, BANK RANDOM 2 —
;отвечает за обработку коллизий с яблоком, перемещение хвоста
;и вторую генерацию яблока
;BANK COLLISION
next_jmp2:
  ldi c, 0x20 ;выводим красную часть головы на дисплей
  sub b, c
  ld c, b
  or c, a
  st c, b
check_collision_apple:
  ld b, apple_pos ;проверяем столкновение с яблоком
  xor a, b
  jnz jmp_bank_4
  ldi c, 0x20
  ld a, head_adress
  ld b, apple_adress
  add b, c
  xor a, b
  jnz jmp_bank_4
eating_apple:
  ;если есть столкновение, меняем адрес перехода
  ;после сохранения направления головы и переходим к ней
  ldi a, other_bank
  st a, next
  ldi c, SNAKE
  ldi d, save_head_cell
  jmp set_bank
jmp_bank_4:
  ;если столкновения нет, восстанавливаем адрес перехода
  ;и идём удалять хвост
  ldi a, loop3_start
  st a, next
  ldi c, SNAKE
  ldi d, delete_tail
  jmp set_bank
TAIL equ COLLISION
;BANK TAIL
new_tail2:
  ldi d, save_tail ;сохраняем адрес перехода, чтобы использовать меньше байт
  ld b, tail_adress ;заранее читаем адрес хвоста
  ld a, tail_pos ;заранее читаем позицию хвоста в байте
  ld c, save ;читаем сохранённое направление хвоста
  dec c
  js tail_down ;вниз
  dec c
  js tail_left ;влево
  dec c
  js tail_up ;вверх
  ;вправо
tail_right:
  shr a ;сдвигаем позицию вправо
  jnc d ;если перехода между байтами нет, переходим к сохранению
  ldi a, 0b10000000 ;если переход есть, перемещаем позицию в левый край
  inc b ;сдвигаем адрес вправо
  jmp d ;переходим к сохранению
tail_up:
  dec b ;сдвигаем позицию вверх
  dec b
  jmp d ;переходим к сохранению
tail_left:
  ;то же самое, что и для правой, но наоборот
  shl a
  jnc d
  ldi a, 0b00000001
  dec b
  jmp d
tail_down:
  ;то же самое, что и для верхней, но наоборот
  inc b
  inc b
save_tail:
  st a, tail_pos ;сохраняем новые координаты хвоста
  st b, tail_adress
end:
  clr c ;переходим на чтение клавиши
  ldi d, key_read
  jmp set_bank
RANDOM_2 equ COLLISION
;BANK RANDOM 2
apple_random2:
  ld c, score ;читаем счёт
  inc c ;прибавляем 1 (змейка уже длиннее на 1, чем указано в счёте)
  neg c ;c = 256 - c
  rnd d ;генерируем случайное число
  ldi b, mod_d_c ;сохраняем адрес цикла для его ускорения
mod_d_c:
  sub d, c ;вычитаем, пока число не станет ниже нуля
  jnc b
add d, c ;складываем обратно и получаем остаток от деления d на c
ldi a, 0x5f ;адрес яблока (для удобства на синем дисплее)
random_loop1:
  inc a ;прибавляем 1
  ldi b, 0b10000000 ;перемещаем позицию яблока в начало
  random_loop2:
    ld c, a ;читаем байт по адресу на дисплее
    and c, b ;если попали на хвост змейки, переходим в конец
    jnz end_random2
    dec d ;если нет, убавляем счётчик
    js end_random ;если счётчик ниже нуля, выходим из цикла
  end_random2:
    shr b ;сдвигаем позицию вправо
    jnc random_loop2 ;если не сдвинули за край байта, начинаем сначала
  jmp random_loop1 ;если сдвинули, смещаем адрес
end_random:
  ldi c, 0x20 ;переходим на красный дисплей
  sub a, c
  clr c ;переходим на сохранение яблока на дисплей
  ldi d, end_apple_random
  jmp set_bank
.bank SNAKE
;BANK 4: BANK SNAKE — здесь хранятся направления хвоста змейки и их обработка
delete_tail:
  ;удаляем хвост
  ld a, tail_pos
  ld b, tail_adress
  ld c, b
  xor c, a
  st c, b
new_tail:
  ;сохраняем следующее направление хвоста
  ld a, snake
  clr b
  shl a
  rcl b
  shl a
  rcl b
  st b, save
save_head_cell:
  ;сохраняем направление головы
  ld a, last_cell_pos
  ld b, last_cell_adress
  ld c, last_key ;направление головы можно узнать по
  ;двум последним битам нажатой клавиши
  ldi d, 3
  and c, d
loop2:
  shl c ;сдвигаем направление на нужную позицию
  dec a
  jns loop2
rcr c
;сохраняем направление
ld d, b
or d, c
st d, b
ld a, next ;читаем адрес перехода
jmp a ;переходим по адресу
loop3_start:
  ldi c, snake ;вычисляем количество итераций цикла
  sub b, c
loop3:
  ld d, c ;читаем текущие направления
  inc c
  ld a, c ;читаем следующие направления
  ;сдвигаем
  shl a
  rcl d
  shl a
  rcl d
  ;сохраняем
  dec c
  st d, c
  inc c
  ;если направления ещё остались, повторяем итерацию
  dec b
  jns loop3
;переходим к определению нового хвоста
ldi c, TAIL
ldi d, new_tail2
jmp set_bank
;все направления для максимально длинной змейки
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
fill db 0b00000000 ;если змейка достигнет почти максимальной длины,
;пустые направления берутся отсюда
.bank END
;BANK 5: BANK END — содержит вывод о победе и поражении игрока
;развёрнутый текст конца игры
game_over_text db "!niaga yrT \n!gniyalp  \nrof sknahT \n!revo emaG "
game_over_start:
  ldi b, game_over_start - 1 ;адрес чтения
  ldi c, terminal ;адрес вывода символа
  ldi d, game_over_loop_text ;адрес цикла
game_over_loop_text:
  ld a, b ;читаем символ
  st a, c ;выводим в терминал
  dec b ;если символы ещё остались, продолжаем
  js d
hlt ;конец
win_start:
  ;аналогично с проигрышем выводим победный текст
  ldi b, win_text
  ldi c, terminal
  ldi d, win_loop_text
win_loop_text:
  ld a, b
  st a, c
  inc b
  jnz d
inc c ;адрес 0x3d для произвольной графики
ldi a, 0b00111000 ;левая половина онигири
ldi b, 0b01000100
ldi d, 0b01110010
;сохраняем левую половину онигири
st a, c
st b, c
st d, c
;правая половина онигири зеркально симметрична левой
st d, c
st b, c
st a, c
hlt ;конец
void6 db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0
;победный текст
win_text db "  You win!\n\nTake an\nonigiri — "

;дискета:
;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
