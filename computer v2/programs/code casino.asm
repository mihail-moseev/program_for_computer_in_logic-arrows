ldi a, 100 ; Начальный баланс игрока — 100 рублей.
st a, balance
ask_start:
  ldi a, 9 ; Восстанавливаем число проверки.
  st a, num2_change
  ldi b, text_ask_loop
  ldi c, text_ask + text_size - 1
  ldi d, terminal ; Адрес вывода текста.
text_ask_loop:
  ld a, c
  st a, d
  dec c
  js b ; Если символы ещё остались, продолжаем выводить.
num1:
  ld a, in_out ; Читаем первую цифру.
  mov c, a
  ldi b, "\n" ; Если введён enter, повторяем предыдущую ставку (изначально 10 рублей).
  xor b, a
  jz repeat
  ldi b, "1"
  sub a, b
  jc num1
  inc a
  ldi b, 9
  sub b, a
  jc num1
  st c, d
  st c, d1
  jmp clr_c_d ; Переходим к подготовке регистров.

set_bank:
  st c, bank
  jmp d
i db d2
s1 db 0 ; Первый символ прокрутки.
s2 db 0 ; Второй символ прокрутки.
s3 db 0 ; Третий символ прокрутки.
save db 0 ; Сохранение важных значений.
d1 db "1" ; Первая цифра прошлой ставки.
d2 db "0" ; Вторая цифра прошлой ставки.
d3 db 0 ; Третья цифра прошлой ставки.
d4 db 0 ; Четвёртая цифра прошлой ставки.
d5 db 0 ; Пятая цифра прошлой ставки.
fill db 0 ; Остановка программы, если предыдущая ставка состоит из 5 цифр.
bid db 10 ; Младший байт ставки.
bid256 db 0 ; Старший байт ставки.
balance db 0 ; Младший байт баланса.
balance256 db 0 ; Старший байт баланса.
terminal db 0
terminal_art db 0
in_out db 0b00111101 ; Ввод-вывод (подключаем цветной дисплей для заставки,.
; Знаковый цифровой индикатор и терминал).
bank db 0
display_r db
0b00000000, 0b00000000,
0b00000000, 0b00000111,
0b00000000, 0b00000110,
0b11011011, 0b01101100,
0b11011011, 0b01101000,
0b00000000, 0b00000000,
0b11110011, 0b11001111,
0b00010000, 0b01000001,
0b00100000, 0b10000010,
0b01000001, 0b00000100,
0b01000001, 0b00000100,
0b00000000, 0b00000000,
0b01000000, 0b10000011,
0b00010100, 0b00010111,
0b01000001, 0b01000010,
0b00001000, 0b00001010
display_b db
0b11000011, 0b00000010,
0b10100010, 0b10000000,
0b10010010, 0b01000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b00000000, 0b00000000,
0b11110011, 0b11001111,
0b00010000, 0b01000001,
0b00100000, 0b10000010,
0b01000001, 0b00000100,
0b01000001, 0b00000100,
0b00000000, 0b00000000,
0b00001000, 0b00001011,
0b11000001, 0b01000011,
0b00010100, 0b00010110,
0b01000000, 0b10000010

.bank BID
; БАНК 1 — BID: ввод и обработка ставки игрока.
text_ask db "\n:акватС" ; Текст наоборот.
text_size equ $ - text_ask
clr_c_d: ; Подготовка регистров.
  mov c, a
  clr d
num2:
  ld a, in_out ; Читаем следующую цифру.
  st a, save
  ldi b, "\n" ; Если введён enter, то число уже введено.
  xor b, a
  jz end_ask
  ldi b, "0"
  sub a, b
  jc num2
  num2_change equ $ + 1
  ldi b, 9
  sub b, a
  jc num2
mul:
  ld b, save
  st b, terminal
  st a, save ; Сохраняем обработанную цифру.
  ld a, i ; Читаем адрес текущей цифры.
  st b, a
  inc a
  st a, i
  mov a, c ; Умножаем на 10 текущее число.
  mov b, d
  shl c
  rcl d
  shl c
  rcl d
  add c, a
  adc d, b
  shl c
  rcl d
  ld a, save
  clr b
  add c, a
  adc d, b
  ldi a, 204 ; 3276.
  ldi b, 12
  sub a, c
  sbb b, d
  jnz check_3276 ; Если сейчас число 3276, то перенастраиваем обработку.
  test a
  jz change_check_num2
check_3276:
  jnc num2 ; Если число меньше 3276, спрашиваем следующую цифру.
end_ask:
  ldi a, "Р" ; Дополняем ставку символом рубля.
  st a, terminal
  ld a, balance ; Из баланса вычитаем ставку.
  ld b, balance256
  sub a, c
  sbb b, d
  jno save_bid ; Если вычитание вызвало переполнение, корректируем ставку.
  clr a ; На балансе -32768.
  ldi b, 0 - 128
  ld c, balance ; Читаем баланс.
  ld d, balance256
; Вычитаем из баланса -32768 и получаем новую ставку.
; Sub c, a - ничего не меняет, потому что в a значение 0.
  sub d, b ; Sbb d, b - пишем sub, потому что после sub c, a флаг C точно сбросится.
save_bid:
  st a, balance
  st b, balance256
  st c, bid ; Сохраняем ставку.
  st d, bid256
  ldi c, SPIN ; Переходим к сохранению баланса.
  ldi d, clear_digit
  jmp set_bank

change_check_num2:
  ldi a, 7 ; Меняем диапазон с 0...9 на 0...7.
  st a, num2_change
  jmp num2 ; Читаем 5 цифру.

repeat: ; Повторяем ставку, если изначально введён enter.
  ldi c, d1 ; Первая цифра прошлой ставки.
repeat_loop:
  ld a, c
  test a ; Если получили 0, значит все цифры уже выведены.
  jz end_repeat_loop
  st a, d
  inc c ; Следующая цифра.
  jmp repeat_loop ; Повторяем.

end_repeat_loop:
  st c, i ; Сохраняем адрес первого 0, чтобы не потерять цифры в ставке при их стирании.
  ld c, bid ; Читаем ставку.
  ld d, bid256
  jmp end_ask ; Переходим к её обработке.

.bank SPIN
; БАНК 2 — SPIN: запуск и обработка вращения игрового автомата.
clear_digit:
  clr a ; Стираем неиспользовавшиеся цифры ставки.
  ldi b, clear_digit_loop
  ld d, i ; Адрес цифры, которая не используется.
clear_digit_loop:
  ldi c, d5 + 1 ; Проверка на последнюю цифру.
  xor c, d
  jz spin
  st a, d ; Стираем цифру.
  inc d ; Следующая цифра.
  jmp b ; Повторяем.

spin:
  ld a, in_out
  st a, save
  ldi a, "\n" ; Новая строка.
  st a, terminal
  ldi a, s1 ; Обновляем счётчик.
  st a, i
choose_symbol:
  rnd a ; Генерируем случайное число.
  clr b
  ldi c, 27 ; Шанс выпадения семёрки составляет 27/255.
  sub a, c
  jc draw_symbol
  inc b
  ldi c, 52 ; Шанс выпадения перца составляет 52/255.
  sub a, c
  jc draw_symbol
  inc b
  ldi c, 77 ; Шанс выпадения вишни составляет 77/255.
  sub a, c
  jc draw_symbol
; Вероятность выпадения клубники — 99/255.
  inc b
draw_symbol:
  ld a, i ; Читаем адрес текущего символа.
  st b, a
  inc a
  st a, i
  mov a, b ; Умножаем на 5.
  shl b
  shl b
  add b, a
  ldi a, symbols ; И добавляем адрес символов.
  add b, a
  ldi c, 5
  ldi d, terminal_art ; Вывод графики в терминал.
draw_symbol_loop:
  ld a, b ; Читаем фрагмент символа.
  st a, d
  inc b
  dec c ; Если фрагменты не закончились, продолжаем сохранять.
  jnz draw_symbol_loop
st c, d ; На каждый символ отводится 6 байт: 5 байт изображения и 1 пустой.
check_current_symbol:
  ld a, i ; Если символы ещё остались, генерируем следующий.
  ldi b, s3 + 1
  xor a, b
  jnz choose_symbol
check_spin:
  ld a, save ; Если пользователь дал реакцию, сравниваем символы между собой.
  test a
  jz spin
ldi c, CALC ; Переходим к сравнению символов.
ldi d, cmp_symbols
jmp set_bank

symbols:
  seven db
  0b00000011,
  0b11110011,
  0b11111011,
  0b00011111,
  0b00001111
  pepper db
  0b11000000,
  0b01110000,
  0b01111100,
  0b00111111,
  0b00011101
  cherry db
  0b11111111,
  0b11000001,
  0b00000010,
  0b01111100,
  0b01100000
  strawberry db
  0b00011101,
  0b01110110,
  0b11101111,
  0b01110110,
  0b00011101

.bank CALC
; БАНК 3 — CALC: расчёт результата игры и изменение баланса.
cmp_symbols: ; Сравнение символов.
  ld a, s1
  ld b, s2
  xor a, b ; Сравниваем первый и второй.
  jnz check_Lose
  ld a, s3
  xor b, a ; Сравниваем второй и третий.
  jnz check_Lose
  ld b, s1
  xor a, b
  jnz check_Lose ; Сравниваем третий и первый.
; Если все три символа совпали, выбираем множитель выигрыша.
; Регистр b уже содержит символ.
  ldi a, 10 ; Если выпало 3 семёрки, множитель 10.
  dec b
  js mul_bid
  ldi a, 7 ; Если выпало 3 перца, множитель 7.
  dec b
  js mul_bid
  ldi a, 4 ; Если выпало 3 вишни, множитель 4.
  dec b
  js mul_bid
  ldi a, 2 ; Если выпало 3 клубники, множитель 2.
mul_bid: ; Умножаем ставку на множитель.
  clr b
  clr c
  clr d
mul_bid_loop:
  st a, i
  ld a, bid
  add b, a
  ld a, bid256
  adc c, a
  clr a
  adc d, a
  ld a, i
  dec a
  jnz mul_bid_loop
add_balance:
  ld a, balance ; Добавляем баланс.
  add b, a
  ld a, balance256
  adc c, a
  test a
  clr a
  jns check_Win
  dec a
check_Win:
  adc d, a
  js win ; Если баланс всё ещё отрицательный, пишем о попадании.
  jnz Win ; Если баланс больше 32767, пишем о победе.
  test c
  js Win
win: ; Попадание.
  st b, balance ; Сохраняем и выводим баланс.
  st c, balance256
  ldi a, text_win ; Текст попадания.
  ldi b, ask_jmp ; Адрес перехода после вывода текста.
  jmp text_start_jmp ; Переходим на прыжок к выводу текста.

Win:
  ldi a, 255 ; Выводим максимальное число на баланс (32767).
  st a, balance
  shr a
  st a, balance256
  ldi a, text_Win ; Текст победы.
  ldi b, end ; Адрес перехода после вывода текста.
  jmp text_start_jmp ; Переходим на прыжок к выводу текста.

check_Lose: ; Промах, проверяем на окончательное поражение.
  ld a, balance ; Читаем баланс и проверяем на -32768.
  test a
  jnz lose
  ld b, balance256
  neg b
  jno lose
Lose: ; Поражение, баланс после ставки -32768.
  ldi a, text_Lose ; Текст поражения.
  ldi b, end ; Адрес перехода после вывода текста.
  jmp text_start_jmp ; Переходим на прыжок к выводу текста.

lose:
  ldi a, text_lose ; Текст промаха.
  ldi b, ask_jmp ; Адрес перехода после вывода текста.
text_start_jmp: ; Прыжок к выводу текста.
  ldi c, TEXT
  ldi d, text_start
  jmp set_bank

.bank TEXT
; БАНК 4 — TEXT: вывод сообщений.
text_start: ; Выводим текст с новой строки.
  ldi d, terminal
  ldi c, "\n"
  st c, d
text_loop:
  ld c, a
  test c ; Если прочли 0, значит символы закончились.
  jz b
  st c, d
  inc a
  jmp text_loop ; Продолжаем выводить.

ask_jmp:
  ldi d, d2 ; Обновляем счётчик цифр.
  st d, i
  ldi d, ask_start ; Повторяем.
  jmp set_bank

end:
  hlt
text_Lose db "Коллектор:\n", "\"ОТКРЫВАЙ!\"\n", "*звуки боли*", 0 ; Текст поражения.
text_lose db "Промах!\n", 0 ; Текст промаха.
text_win db "Попадание!\n", 0 ; Текст попадания.
text_Win db "Поздравляю! ", "Ты заработал", "на казике!!!", 0 ; Текст победы.



;дискета:
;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
