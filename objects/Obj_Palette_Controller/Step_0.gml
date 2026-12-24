// Сколько всего рядов по 8 цветов (для 64 цветов получится 8 рядов: 0..7)
var _max_rows = ceil(array_length(palette) / 8);

// --- Клавиша "ё" (`): Переключаем Ряд ---
// Код 192 — это физическая клавиша "` / ~ / ё" на Windows
// (работает одинаково и на английской, и на русской раскладке).
// Через ord("`") в GameMaker НЕ сработает, потому что ord возвращает 96, а не 192.
if (keyboard_check_pressed(192)) {
    // Прибавляем 1 и через mod зацикливаем: 0 -> 1 -> ... -> 7 -> снова 0
    test_row = (test_row + 1) mod _max_rows;

    // Выводим в окно Output (внизу GameMaker), какой ряд и какие ID сейчас активны
    var _start = test_row * 8;
    var _end   = min(_start + 7, array_length(palette) - 1);
    show_debug_message("Ряд " + string(test_row) + " (ID " + string(_start) + " - " + string(_end) + ")");
}

// --- Клавиши 1..8: Переключают Цвета Текущего Ряда ---
for (var i = 0; i < 8; i++) {
    // Вычисляем реальный индекс цвета:
    // ряд 0 -> 0..7, ряд 1 -> 8..15, ряд 2 -> 16..23 и т. д.
    var _id = test_row * 8 + i;

    // Защита на случай, если в palette меньше 64 цветов (чтобы не выйти за границы массива)
    if (_id >= array_length(palette)) break;

    if (keyboard_check_pressed(ord(string(i + 1)))) {
        state[_id] = (state[_id] > 0.5) ? 0.0 : 1.0;
        dirty = true;
        show_debug_message("Цвет ID " + string(_id) + " = " + string(state[_id]));
    }
}

// Клавиша 0: Сделать Всё Чёрно-Белым
if (keyboard_check_pressed(ord("0"))) {
    for (var i = 0; i < array_length(palette); i++) {
        state[i] = 0.0;
    }
    dirty = true;
}

// Клавиша 9: Включить Все Цвета Из Палитры
if (keyboard_check_pressed(ord("9"))) {
    for (var i = 0; i < array_length(palette); i++) {
        state[i] = 1.0;
    }
    dirty = true;
}