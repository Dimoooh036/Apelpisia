/// @description Step — управление меню с клавиатуры/мыши и запуск выбранного пункта.

var _n = array_length(items);   // Количество пунктов меню (3)

// --- Клавиатура: переключение с зацикливанием ---
// [ЗАМЕТКА] Кнопки нарисованы ГОРИЗОНТАЛЬНО (слева направо), а клавиши слушают вверх/вниз!
// "+ _n" перед mod защищает от отрицательного числа при переходе 0 -> -1: (-1 + 3) mod 3 = 2.
if (keyboard_check_pressed(vk_up))   sel = (sel - 1 + _n) mod _n;   // Предыдущий пункт (0 -> 2)
if (keyboard_check_pressed(vk_down)) sel = (sel + 1) mod _n;        // Следующий пункт (2 -> 0)

// --- Мышь: наведение курсора на любую кнопку сразу делает её выбранной ---
var _hover = false;   // true, если курсор сейчас прямо над одной из кнопок
for (var _i = 0; _i < _n; _i++) {
    var _x = btn_x0 + _i * btn_gap;   // Левый X кнопки №_i
    // point_in_rectangle проверяет, попали ли координаты мыши (mouse_x, mouse_y) внутрь квадрата кнопки
    if (point_in_rectangle(mouse_x, mouse_y, _x, btn_y, _x + btn_w, btn_y + btn_h)) {
        sel = _i;
        _hover = true;
    }
}

// --- Подтверждение выбора: Enter / Пробел ИЛИ левый клик мыши (только если курсор НА кнопке) ---
var _go = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
if (_hover && mouse_check_button_pressed(mb_left)) _go = true;

if (_go) {
    switch (sel) {
        case 0:                          // "Старт": плавный переход с затемнением в Room_Start
            Scr_Fade_Go(Room_Start);
            break;
        case 1:                          // "Настройки": пока заглушка (ничего не делает)
            break;
        case 2:                          // "Выход": закрывает игру
            game_end();
            break;
    }
}
