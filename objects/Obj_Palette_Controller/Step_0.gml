/// @description Step — тестовое управление цветами палитры с клавиатуры (` / ё, 1..8, 9, 0).

// Сколько всего рядов по 8 цветов (ceil округляет вверх: для 64 цветов = 8 рядов: 0..7)
var _max_rows = ceil(array_length(palette) / 8);

// --- Клавиша ё / ` / ~ (код 192 — физическая клавиша VK_OEM_3 на Windows) ---
// Работает одинаково на русской и английской раскладке (ord("`") дал бы 96 и не сработал бы).
if (keyboard_check_pressed(192)) {
    // mod зацикливает номер ряда: 0 -> 1 -> ... -> 7 -> 0
    test_row = (test_row + 1) mod _max_rows;

    // Печатаем в консоль Output (внизу GameMaker) активный ряд и диапазон ID цветов
    var _start = test_row * 8;
    var _end   = min(_start + 7, array_length(palette) - 1);
    show_debug_message("Ряд " + string(test_row) + " (ID " + string(_start) + " - " + string(_end) + ")");
}

// --- Клавиши 1..8: включают/выключают соответствующий цвет в активном ряду ---
for (var i = 0; i < 8; i++) {
    // Переводим номер кнопки (0..7) в реальный индекс цвета в массиве palette (0..63)
    var _id = test_row * 8 + i;

    // Страховка на случай, если цветов станет меньше 64
    if (_id >= array_length(palette)) break;

    // ord(string(i + 1)) даёт коды символов "1".."8"
    if (keyboard_check_pressed(ord(string(i + 1)))) {
        state[_id] = (state[_id] > 0.5) ? 0.0 : 1.0;   // Переключаем 0.0 <-> 1.0
        dirty = true;                                  // Помечаем таблицу на пересборку
        show_debug_message("Цвет ID " + string(_id) + " = " + string(state[_id]));
    }
}

// --- Клавиша 0: сделать всю палитру чёрно-белой ---
if (keyboard_check_pressed(ord("0"))) {
    for (var i = 0; i < array_length(palette); i++) {
        state[i] = 0.0;
    }
    dirty = true;
}

// --- Клавиша 9: включить все 64 цвета палитры ---
if (keyboard_check_pressed(ord("9"))) {
    for (var i = 0; i < array_length(palette); i++) {
        state[i] = 1.0;
    }
    dirty = true;
}
