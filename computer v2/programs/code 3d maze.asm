start_coord equ 0xe3 ;Начальная координата игрока.
RED equ 1
BLUE equ 2
VIOLET equ 3
start:
  ldi c, RAYS1 ;Переходим к запуску лучей.
  ldi d, start_rays
set_bank: ;Переключаем банк и передаём управление по заданному адресу.
  st c, bank
  jmp d

to_move: ;Передаём управление обработчику перемещения координаты.
  st a, cos ;Сохраняем вычисленное значение косинуса.
  ldi c, MOVE ;Переходим к следующему этапу обработки.
  st c, bank
  jmp move

ray_wall: ;Обрабатываем попадание луча в стену.
  ld a, walls ;Уменьшаем число лучей, не достигших стены.
  dec a
  st a, walls
  ldi c, RAYS1 ;Переходим к следующему этапу обработки.
  st c, bank
  jmp check_end_ray

to_end_ray: ;Возвращаемся к обработке следующего луча.
  ldi c, RAYS1
  st c, bank
  jmp end_ray

read_color_step: ;Загружаем цвет стены и число шагов, пройденных лучом.
  ;В регистре D находится номер банка с данными.
  ;В регистре B находится адрес цвета стены.
  ;В регистре C находится адрес числа пройденных шагов.
  st d, bank ;Переключаемся на банк с данными луча.
  ld b, b ;Загружаем цвет стены из памяти.
  ld c, c ;Загружаем число пройденных шагов.
  inc d ;Переходим к банку DRAW.
  st d, bank ;Возвращаемся в исходный банк.
  jmp next_draw
void db 0
player_coord db start_coord ;Текущая координата игрока.
dir db 0 ;Направление игрока в 8-битном формате.
speed db 0 ;Знак скорости, используемый при вычислении синуса и косинуса.
speed_x db 0 ;Скорость перемещения по оси X: −1, 0 или 1.
speed_y db 0 ;Скорость перемещения по оси Y: −1, 0 или 1.
sin db 0 ;Текущее значение синуса.
cos db 0 ;Текущее значение косинуса.
save1 db 0 ;Временное хранение значений между банками.
save2 db 0
walls db 0 ;Число лучей, не достигших стены.
i db 0 ;Счётчик циклов.
;Параметры, передаваемые в основную функцию перемещения.
f_output_adress_wall db 0 ;Адрес обработчика столкновения со стеной.
f_bank_output_load db 0 ;Задаём банк, в котором находятся процедуры обработки игрока.
f_adress_output db 0 ;Адрес продолжения выполнения функции.
f_adress_load_sin db 0 ;Адрес процедуры загрузки синуса.
f_adress_load_cos db 0 ;Адрес процедуры загрузки косинуса.
f_coord db 0 ;Координата объекта, для которого выполняется перемещение.
f_dir db 0 ;Направление движения объекта.
terminal db 0, 0 ;Буфер терминала.
in_out db 0b00110001 ;Настройки устройств ввода-вывода: цветной дисплей и терминал.
bank db 0 ;Регистр выбора текущего банка памяти.
display_r db ;Данные заставки для красного канала дисплея.
0b00000000, 0b00100011,
0b00000000, 0b00101010,
0b00100010, 0b00101010,
0b00101010, 0b00101010,
0b00100000, 0b00101010,
0b00100000, 0b00101000,
0b00000000, 0b00101000,
0b00001010, 0b00101000,
0b00101010, 0b00101000,
0b00101010, 0b00101000,
0b00100010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00001000
display_b db
0b00000000, 0b00000001,
0b00000000, 0b00000000,
0b00011000, 0b00000000,
0b00000000, 0b00000000,
0b00001111, 0b11000000,
0b00000000, 0b00000000,
0b00001110, 0b00000011,
0b00000000, 0b00000000,
0b00000000, 0b00000110,
0b00000000, 0b00000000,
0b00000000, 0b00000011,
0b00111100, 0b00000000,
0b00000000, 0b11000110,
0b00000000, 0b00000000,
0b00000001, 0b10000011,
0b00000000, 0b00000000

.bank SIN_COS
;БАНК 1 — SIN_COS: вычисление синуса и косинуса, определение направления движения.
raycast: ;Основная функция расчёта перемещения по заданному направлению.
start_sin:
  ld a, f_dir ;Загружаем направление движения.
  clr c ;Обнуляем скорости по обеим осям.
  st c, speed_x
  st c, speed_y
  ld d, f_adress_load_sin ;Загружаем адрес процедуры чтения синуса.
  ldi b, 1 ;Задаём положительное направление скорости.
  jmp get_sin ;Переходим к вычислению синуса.

add_cos: ;Добавляем новое значение косинуса к накопленному.
  ;В регистре A находится вычисленный косинус.
  ;В регистре B находится предыдущее значение косинуса.
  add a, b ;Добавляем значение к накопленному результату.
  jns to_move ;При переходе через единицу фиксируем перемещение по оси Y.
  ld c, speed ;Загружаем знак скорости.
  st c, speed_y ;Сохраняем скорость перемещения по оси Y.
  shl a ;Оставляем младшие семь бит результата.
  shr a
  jmp to_move ;Передаём управление следующему обработчику.

add_sin: ;Добавляем новое значение синуса к накопленному.
  ;В регистре A находится вычисленный синус.
  ;В регистре B находится предыдущее значение синуса.
  add a, b ;Добавляем значение к накопленному результату.
  jns start_cos ;При переходе через единицу фиксируем перемещение по оси X.
  ld c, speed ;Загружаем знак скорости.
  st c, speed_x ;Сохраняем скорость перемещения по оси X.
  shl a ;Оставляем младшие семь бит результата.
  shr a
start_cos:
  st a, sin ;Сохраняем вычисленный синус.
  ld a, f_dir ;Загружаем направление движения.
  ld d, f_adress_load_cos ;Загружаем адрес процедуры чтения косинуса.
  ldi b, 0 - 1 ;Задаём отрицательное направление скорости.
get_cos: ;Вычисляем косинус через таблицу синусов.
  ldi c, 45 ;Используем тригонометрическое тождество cos(a) = sin(45° − a).
  sub c, a
  mov a, c
  jnc get_sin ;Если результат неотрицательный, продолжаем вычисление синуса.
  ldi c, 180 ;Корректируем угол, приводя его к положительному диапазону.
  add a, c
get_sin:
  ldi c, 90 ;Проверяем, находится ли направление в противоположной половине диапазона.
  sub c, a
  jc neg_sin
pos_sin: ;Направление находится в диапазоне движения вправо.
  st b, speed ;Сохраняем знак скорости для выбранного направления.
  jmp read_sin

neg_sin:
  neg b ;Меняем знак скорости для противоположного направления.
  st b, speed
  ldi c, 90 ;Приводим угол к диапазону от 0 до 90 градусов.
  sub a, c
read_sin:
  ldi c, 45 ;Проверяем, можно ли использовать угол напрямую.
  sub c, a
  jnc read
  ldi c, 90 ;Отражаем угол относительно 90 градусов, получая значение от 0 до 45.
  sub c, a
  mov a, c
read:
  ldi c, table_sin ;Получаем адрес таблицы синусов.
  add a, c
  ld a, a
  ld c, f_bank_output_load ;Загружаем банк, в котором находится обработчик столкновения.
  jmp set_bank ;Переходим к чтению вычисленного значения.
;Таблица содержит значения синуса для углов от 0 до 45 градусов.
table_sin db 0b00000000, 0b00000100, 0b00001000, 0b00001101, 0b00010001,
0b00010110, 0b00011010, 0b00011110, 0b00100011, 0b00100111,
0b00101011, 0b00101111, 0b00110011, 0b00110111, 0b00111011,
0b01000000, 0b01000100, 0b01000111, 0b01001011, 0b01001110,
0b01010010, 0b01010101, 0b01011001, 0b01011100, 0b01011111,
0b01100010, 0b01100101, 0b01100111, 0b01101010, 0b01101100,
0b01101110, 0b01110001, 0b01110011, 0b01110101, 0b01110111,
0b01111000, 0b01111001, 0b01111010, 0b01111011, 0b01111100,
0b01111101, 0b01111110, 0b01111110, 0b01111111, 0b01111111,
0b10000000

.bank MOVE
;БАНК 2 — MOVE: перемещение игрока, проверка границ карты и настройка параметров движения.
move:
  ld a, f_coord ;Загружаем текущую координату игрока.
  mov b, a ;Копируем координату для выделения отдельных компонент.
  ldi d, 0x0f ;В младшей части координаты находится X.
  and a, d
  shr b ;В старшей части координаты находится Y.
  shr b
  shr b
  shr b
move_x:
  ld c, speed_x ;Загружаем скорость перемещения по оси X.
  add a, c ;Добавляем значение к накопленному результату.
  test c
  jz move_y ;Если скорость равна нулю, проверка границы не требуется.
  js move_left ;Для отрицательной скорости используем отдельную проверку.
move_right: ;Проверяем выход за правую границу карты.
  and a, d ;Маска позволяет обнаружить переход через значение 15.
  jz wall_edge ;При переходе через границу обрабатываем столкновение с краем карты.
  jmp move_y ;Если граница не достигнута, проверяем перемещение по оси Y.

move_left: ;Проверяем выход за левую границу карты.
  test a ;Отрицательный результат указывает на переход через левую границу.
  js wall_edge ;При выходе за границу обрабатываем столкновение с краем карты.
move_y: ;Проверяем перемещение по оси Y по той же схеме, что и по оси X.
  ld c, speed_y
  add b, c
  test c
  jz move_end
  js move_up
move_down:
  and b, d
  jnz move_end
wall_edge: ;Обрабатываем выход за границы карты.
  ldi a, BLUE ;Для границы карты используем синий цвет.
  ld c, f_bank_output_load ;Загружаем банк, в котором находится обработчик столкновения.
  ld d, f_output_adress_wall ;Загружаем адрес обработчика столкновения со стеной.
  jmp set_bank ;Переходим к следующему этапу обработки.

move_up:
  test b
  js wall_edge
move_end:
  st a, save1 ;Сохраняем рассчитанные координаты.
  st b, save2
  ldi c, 7 ;Преобразуем координаты в позицию и маску бита.
  and c, a
  shr a
  shr a
  shr a
  shl b
  add b, a
  ldi a, 0b10000000
  shr_loop:
    shr a
    dec c
    jns shr_loop
  rcl a
  ldi c, MAP ;Переходим к проверке столкновения с элементами карты.
  ldi d, check_wall
  jmp set_bank
SETTINGS equ MOVE
;Параметры, используемые при настройке перемещения игрока.
set_settings_player:
  ldi a, PLAYER ;Задаём банк, в котором находится обработчик игрока.
  st a, f_bank_output_load
  ldi a, check_game_over ;При столкновении проверяем, не достигнут ли финиш.
  st a, f_output_adress_wall
  ldi a, save_coord_player ;После перемещения сохраняем новую координату игрока.
  st a, f_adress_output
  ldi a, player_load_sin ;Загружаем сохранённый синус игрока.
  st a, f_adress_load_sin
  ldi a, player_load_cos ;Загружаем сохранённый косинус игрока.
  st a, f_adress_load_cos
  ld a, player_coord ;Текущая координата игрока.
  st a, f_coord
  ld a, dir ;Направление игрока в 8-битном формате.
  st a, f_dir
  clr c ;Подготавливаем переход к началу расчёта перемещения.
  ldi d, raycast
  jmp set_bank

.bank MAP
;БАНК 3 — MAP: хранение карты, проверка столкновений со стенами и определение финиша.
check_wall:
  ldi d, ver ;Получаем адрес строки вертикальных границ карты.
  add d, b ;Находим ячейку карты по координате.
  ld c, d ;Загружаем данные соответствующей ячейки карты.
  and c, a ;Проверяем, пересекается ли позиция с вертикальной стеной.
  jz check_hor
  ldi a, RED
  jmp wall_jmp

check_hor: ;Проверяем горизонтальные стены по той же схеме.
  ldi d, hor
  add d, b
  ld c, d
  and c, a
  jz check_win
  ldi a, BLUE ;Горизонтальным стенам соответствует синий цвет.
  jmp wall_jmp

check_win:
  shr a ;Проверяем бит, обозначающий позицию финиша.
  jnc save_jmp
check_win_adress:
  dec b ;Проверяем адрес ячейки финиша.
  jnz save_jmp
  ldi a, VIOLET ;Финишу соответствует фиолетовый цвет.
wall_jmp: ;Передаём управление обработчику столкновения.
  ld c, f_bank_output_load
  ld d, f_output_adress_wall
  jmp set_bank

save_jmp:
  ld a, save1 ;Восстанавливаем сохранённые координаты.
  ld b, save2
  shl b ;Объединяем координаты X и Y в один байт.
  shl b
  shl b
  shl b
  or a, b
  ld c, f_bank_output_load ;Загружаем банк, в котором находится обработчик столкновения.
  ld d, f_adress_output ;Загружаем адрес продолжения выполнения функции.
  jmp set_bank ;Переходим к следующему этапу обработки.
hor db ;Битовая карта горизонтальных стен.
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00011000, 0b00000000,
0b00000000, 0b00000000,
0b00001111, 0b11000000,
0b00000000, 0b00000000,
0b00001110, 0b00000011,
0b00000000, 0b00000000,
0b00000000, 0b00000110,
0b00000000, 0b00000000,
0b00000000, 0b00000011,
0b00111100, 0b00000000,
0b00000000, 0b11000110,
0b00000000, 0b00000000,
0b00000001, 0b10000011,
0b00000000, 0b00000000
ver db ;Получаем адрес строки вертикальных границ карты.
0b00000000, 0b00100010,
0b00000000, 0b00101010,
0b00100010, 0b00101010,
0b00101010, 0b00101010,
0b00100000, 0b00101010,
0b00100000, 0b00101000,
0b00000000, 0b00101000,
0b00001010, 0b00101000,
0b00101010, 0b00101000,
0b00101010, 0b00101000,
0b00100010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00101000,
0b00000010, 0b00001000

.bank RAYS1
;БАНК 4 — RAYS1: запуск лучей, расчёт их направлений и обновление координат.
start_rays:
  ldi b, 16 ;Изначально все 16 лучей считаются не достигшими стены.
  st b, walls
  dec b ;Начинаем обработку с последнего луча.
start_ray:
  st b, i ;Сохраняем индекс текущего луча.
set_settings:
  ldi a, RAYS2 ;Задаём банк, в котором находятся процедуры обработки лучей.
  st a, f_bank_output_load
  ldi a, save_color ;Указываем обработчик попадания луча в стену.
  st a, f_output_adress_wall
  ldi a, next_step ;Указываем процедуру продолжения обработки луча.
  st a, f_adress_output
  ldi a, ray_load_sin ;Указываем процедуру загрузки синуса для луча.
  st a, f_adress_load_sin
  ldi a, ray_load_cos ;Указываем процедуру загрузки косинуса для луча.
  st a, f_adress_load_cos
  ldi c, coord_rays ;Находим адрес координаты текущего луча.
  add c, b ;Добавляем индекс луча к базовому адресу массива координат.
  ld a, c ;Загружаем значение из памяти.
  st a, f_coord ;Сохраняем направление, используемое при расчёте лучей.
  shl b ;Удваиваем индекс, чтобы получить угловое смещение.
  ldi a, 165 ;Формируем начальное угловое смещение луча в диапазоне от −15 до 15 градусов.
  add a, b
  clr b ;Обнуляем старший байт двухбайтового направления.
  ld c, dir ;Загружаем направление движения.
  add a, c ;Добавляем значение к накопленному результату.
  jnc dir_mod
  inc b ;Учитываем перенос в старший байт при переполнении.
dir_mod: ;Приводим направление к диапазону от 0 до 179 градусов.
  ldi c, 179
  clr d
  sub c, a
  sbb d, b
  jnc set_dir
  ldi c, 180
  clr d
  sub a, c
  sbb b, d
  jmp dir_mod

set_dir:
  st a, f_dir ;Сохраняем рассчитанное направление луча.
  clr c ;Переходим к вычислению перемещения луча.
  ldi d, raycast
  jmp set_bank

end_ray:
  ldi c, coord_rays ;Находим адрес координаты текущего луча.
  add c, b
  st a, c
check_end_ray:
  dec b ;Переходим к следующему лучу.
  jns start_ray ;Если остались необработанные лучи, продолжаем цикл.
  ld a, walls ;Проверяем, сколько лучей ещё не достигли стены.
  test a ;Если остались свободные лучи, продолжаем их перемещение.
  jnz start_rays ;Когда все лучи достигли стен, переходим к отрисовке.
  ldi c, 6 ;Когда все лучи достигли стен, переходим к отрисовке.
  ldi d, clear_display
  jmp set_bank

clear_coord_rays: ;Сбрасываем координаты всех лучей к исходной позиции.
  ;В регистре A находится начальная координата лучей.
  ldi b, clear_coord_rays_loop ;Задаём адрес цикла очистки координат.
  ldi d, coord_rays ;Указываем начало массива координат лучей.
clear_coord_rays_loop:
  st a, d ;Записываем исходную координату в текущую ячейку.
  inc d ;Переходим к следующей координате.
  jnz b ;Повторяем вывод, пока строка не закончится.
clr a ;Обнуляем регистр перед очисткой остальных параметров.
ldi c, RAYS2 ;Переходим к сбросу параметров лучей.
ldi d, clear
jmp set_bank
;Начальные координаты всех 16 лучей.
coord_rays db start_coord, start_coord, start_coord, start_coord,
start_coord, start_coord, start_coord, start_coord,
start_coord, start_coord, start_coord, start_coord,
start_coord, start_coord, start_coord, start_coord

.bank RAYS2
;БАНК 5 — RAYS2: хранение параметров лучей, обработка попаданий и сброс данных.
ray_load_sin: ;Загружаем синус для текущего луча.
  ld b, i ;Получаем индекс текущего луча.
  ldi c, sin_rays ;Находим адрес значения синуса в массиве.
  add c, b
  ld b, c ;Загружаем значение синуса.
  clr c ;Переходим к добавлению синуса в расчёт движения.
  ldi d, add_sin
  jmp set_bank

ray_load_cos: ;Загружаем косинус для текущего луча.
  ;Процедура аналогична загрузке синуса, но использует массив косинусов.
  ld b, i
  ldi c, cos_rays
  add c, b
  ld b, c
  clr c
  ldi d, add_cos
  jmp set_bank

save_color: ;Сохраняем цвет стены, в которую попал луч.
  ld b, i ;Восстанавливаем индекс текущего луча.
  ldi d, rays_color ;Находим ячейку для хранения цвета.
  add d, b
  st a, d ;Сохраняем цвет стены.
  jmp ray_wall ;Передаём управление следующему обработчику.

next_step: ;Сохраняем параметры луча после очередного шага.
  ld b, i ;Восстанавливаем индекс текущего луча.
  ldi d, sin_rays ;Находим адрес значения синуса в массиве.
  add d, b
  ld c, sin ;Загружаем значение синуса.
  st c, d ;Сохраняем направление, используемое при расчёте лучей.
  ldi d, cos_rays
  add d, b
  ld c, cos ;Читаем косинус.
  st c, d ;Сохраняем направление, используемое при расчёте лучей.
  ldi d, rays_steps ;Находим счётчик пройденных шагов.
  add d, b
  ld c, d ;Загружаем значение из памяти.
  inc c ;Увеличиваем счётчик пройденных шагов.
  st c, d ;Сохраняем направление, используемое при расчёте лучей.
  jmp to_end_ray ;Передаём управление следующему обработчику.

clear: ;Очищаем накопленные параметры лучей перед новым запуском.
  ;Регистр A содержит нулевое значение для очистки.
  ldi b, clear_loop ;Задаём адрес цикла вывода сообщения.
  ldi d, rays_steps ;Указываем начало массива параметров лучей.
clear_loop:
  st a, d ;Обнуляем текущий параметр.
  inc d ;Переходим к следующему параметру.
  jnz b ;Повторяем вывод, пока строка не закончится.
jmp start ;После очистки возвращаемся к запуску программы.
;Цвета стен, достигнутых лучами.
rays_color db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0
;Количество шагов, пройденных каждым лучом.
rays_steps db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0
;Значения синуса для каждого луча.
sin_rays db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0
;Значения косинуса для каждого луча.
cos_rays db 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0

.bank DRAW
;БАНК 6 — DRAW: очистка дисплея и отрисовка стен по данным, полученным от лучей.
clear_display:
  clr a ;Обнуляем регистр перед очисткой остальных параметров.
  ldi b, clear_display_loop ;Задаём адрес цикла вывода сообщения.
  ldi d, display_r ;Указываем начало области памяти дисплея.
clear_display_loop:
  st a, d ;Очищаем текущий байт дисплея.
  inc d ;Следующий байт.
  jns b ;Повторяем вывод, пока строка не закончится.
draw:
  st a, i ;Сохраняем индекс текущего луча.
  ldi b, rays_color ;Находим адрес сохранённого цвета луча.
  add b, a
  ldi c, rays_steps ;Находим адрес счётчика пройденных шагов.
  add c, a
  ldi d, RAYS2 ;Переходим в банк, где хранятся параметры лучей.
  jmp read_color_step ;Загружаем цвет стены и число пройденных шагов.

  next_draw:
    st b, color ;Сохраняем цвет стены.
    ldi d, 15 ;Ограничиваем число шагов значением 15.
    sub d, c
    jnc i_to_pos
    ldi c, 15
  i_to_pos:
    ldi d, 7 ;Определяем позицию пикселя внутри байта дисплея.
    and d, a
    ldi b, 0b10000000
    draw_shr_loop:
      shr b
      dec d
      jns draw_shr_loop
    rcl b
  ldi d, 16 ;Чем меньше шагов прошёл луч, тем ближе находится стена; вычисляем высоту её отображения.
  sub d, c
  mov c, d
  st c, iter ;Сохраняем направление, используемое при расчёте лучей.
check_red:
  ld d, color ;Проверяем наличие красного компонента в цвете стены.
  shr d ;Если красный компонент отсутствует, проверяем синий.
  jnc check_blue
  ldi d, check_blue ;Сохраняем адрес продолжения после отрисовки красного компонента.
  st d, next
  ldi d, display_r + 16 ;Выбираем область памяти красного канала дисплея.
  jmp draw_wall

check_blue: ;Проверяем наличие синего компонента в цвете стены.
  ld d, color
  shr d
  shr d
  jnc draw_end
  ldi d, draw_end
  st d, next
  ldi d, display_b + 16
  jmp draw_wall

draw_end:
  inc a ;Переходим к следующему лучу.
  ldi b, 16 ;Повторяем вывод, пока строка не закончится.
  xor b, a
  jnz draw
ldi c, PLAYER ;После отрисовки переходим к обработке нажатой клавиши.
ldi d, key_read
jmp set_bank

draw_wall:
  shr c ;Выравниваем высоту стены по границе байта.
  shl c
  sub d, c ;Смещаем адрес относительно центра дисплея.
  shr a ;Для лучей правой половины дисплея смещаем адрес на соответствующую область.
  shr a
  shr a
  add d, a
  ld c, iter ;Загружаем число итераций отрисовки стены.
draw_wall_loop:
  ld a, d ;Читаем текущий байт дисплея.
  or a, b ;Устанавливаем пиксель стены в текущем байте.
  st a, d ;Выводим символ в терминал.
  inc d ;Переходим к следующему байту ниже.
  inc d
  dec c ;Повторяем отрисовку до завершения всех итераций.
  jnz draw_wall_loop
ld a, i ;Восстанавливаем индекс текущего луча.
ld c, iter ;Загружаем число итераций отрисовки стены.
ld d, next ;Получаем адрес следующего обработчика.
jmp d ;Передаём управление по сохранённому адресу.
next db 0 ;Адрес продолжения после отрисовки цветового компонента стены.
iter db 0 ;Число итераций отрисовки стены.
color db 0 ;Цвет стены, в которую попал луч.

.bank PLAYER
;БАНК 7 — PLAYER: обработка ввода, управление игроком и проверка завершения игры.
key_read:
  ld a, in_out ;Считываем состояние устройства ввода.
  ldi b, 0x11 ;Сопоставляем значение с клавишей движения влево.
  sub a, b
  jz left
  dec a ;Проверяем клавишу движения вперёд.
  jz move_player
  dec a ;Проверяем клавишу движения вправо.
  jnz key_read
right:
  ld a, player_dir + 1 ;Загружаем младший байт текущего направления игрока.
  ld b, player_dir ;Загружаем старший байт текущего направления игрока.
  ldi c, 15 ;Увеличиваем направление на 15 градусов.
  clr d
  add a, c
  adc b, d
  ldi c, 359 - 256 ;Если направление превысило 359 градусов, возвращаем его к нулю.
  inc d
  sub c, a
  sbb d, b
  jnc save_dir
  clr a
  clr b
  jmp save_dir

left:
  ld a, player_dir + 1 ;Загружаем младший байт текущего направления игрока.
  ld b, player_dir ;Загружаем старший байт текущего направления игрока.
  ldi c, 15 ;Уменьшаем направление на 15 градусов.
  clr d
  sub a, c
  sbb b, d
  jnc save_dir ;При переходе ниже нуля устанавливаем направление 345 градусов.
  ldi a, 360 - 15 - 256
  ldi b, 1
save_dir:
  st a, player_dir + 1 ;Сохраняем младший байт нового 16-битного направления.
  st b, player_dir
  shr b ;Преобразуем 16-битное направление в 8-битное.
  rcr a
  st a, dir ;Сохраняем направление, используемое при расчёте лучей.
jmp_clear:
  ld a, player_coord ;Загружаем текущую координату игрока.
  ldi c, RAYS1 ;Переходим к обновлению координат лучей.
  ldi d, clear_coord_rays
  jmp set_bank

move_player: ;Обрабатываем перемещение игрока.
  ldi c, SETTINGS ;Переходим к настройке параметров функции перемещения.
  ldi d, set_settings_player
  jmp set_bank

player_load_sin:
  ld b, sin_player ;Загружаем сохранённый синус игрока.
  clr c
  ldi d, add_sin
  jmp set_bank

player_load_cos:
  ld b, cos_player ;Загружаем сохранённый косинус игрока.
  clr c
  ldi d, add_cos
  jmp set_bank

check_game_over:
  dec a ;Проверяем цвет столкновения: значение 3 соответствует финишу.
  dec a
  dec a
  jz game_over ;При достижении финиша выводим сообщение о победе.
  jmp jmp_clear

save_coord_player:
  st a, player_coord ;Сохраняем новую координату игрока.
  ld a, sin ;Сохраняем обновлённый синус игрока.
  st a, sin_player
  ld a, cos ;Сохраняем обновлённый косинус игрока.
  st a, cos_player
  jmp jmp_clear ;Переходим к обновлению координат лучей.

game_over:
  ldi b, game_over_loop ;Задаём адрес цикла вывода сообщения.
  ldi c, text_game_over ;Указываем адрес текста сообщения о победе.
  ldi d, terminal ;Указываем адрес терминала для вывода.
game_over_loop:
  ld a, c ;Загружаем очередной символ сообщения.
  st a, d ;Выводим символ в терминал.
  inc c ;Переходим к следующему символу сообщения.
  jnz b ;Повторяем вывод, пока строка не закончится.
hlt ;Конец программы.
player_dir db 0, 0 ;Направление игрока в 16-битном формате.
sin_player db 0 ;Сохранённое значение синуса игрока.
cos_player db 0 ;Сохранённое значение косинуса игрока.
text_game_over db "  You win!" ;Текст, выводимый после достижения финиша.



;дискета:
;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
