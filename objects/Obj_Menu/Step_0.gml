var _n = array_length(items);

// --- клавиатура: вверх/вниз с зацикливанием ---
if (keyboard_check_pressed(vk_up))   sel = (sel - 1 + _n) mod _n;
if (keyboard_check_pressed(vk_down)) sel = (sel + 1) mod _n;

// --- мышь: наведение тоже выбирает пункт ---
var _hover = false;
for (var _i = 0; _i < _n; _i++) {
    var _x = btn_x0 + _i * btn_gap;
    if (point_in_rectangle(mouse_x, mouse_y, _x, btn_y, _x + btn_w, btn_y + btn_h)) {
        sel = _i;
        _hover = true;
    }
}

// --- активация: Enter / Пробел или ЛКМ по кнопке ---
var _go = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
if (_hover && mouse_check_button_pressed(mb_left)) _go = true;

if (_go) {
    switch (sel) {
        case 0:                          // Старт
            Scr_Fade_Go(Room_Start);
            break;
        case 1:                          // Настройки — сделаем позже
            break;
        case 2:                          // Выход
            game_end();
            break;
    }
}