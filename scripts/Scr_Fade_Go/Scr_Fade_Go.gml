// ===== ПЕРЕХОД МЕЖДУ КОМНАТАМИ (ЗАТЕМНЕНИЕ / ОСВЕТЛЕНИЕ) =====
// Работает как маленький автомат с 3 переменными:
//   fade_state (идёт ли переход) + fade_dir (закрываем/открываем) + fade_alpha (прозрачность 0..1).
// Саму плашку рисует Obj_Camera в событии Draw GUI End (Draw_75), чтобы перекрыть даже диалоги.

/// @description Инициализация глобальных переменных перехода. Вызывается ОДИН раз в Obj_Camera / Create.
function Scr_Fade_Init() {
    global.fade_state = 0;        // 0 = покоимся (перехода нет), 1 = переход активен
    global.fade_dir   = 0;        // +1 = закрываем экран (альфа растёт), -1 = открываем (альфа падает), 0 = стоим
    global.fade_alpha = 0;        // Непрозрачность плашки: 0.0 (прозрачно) .. 1.0 (полностью закрыто)
    global.fade_speed = 0.08;     // Изменение альфы за 1 кадр: 1 / 0.08 = 12.5 кадров ≈ 0.21 с на фазу при 60 FPS
    global.fade_room  = room;     // В какую комнату нужно прыгнуть (задаётся в Scr_Fade_Go)
    global.fade_col   = make_color_rgb(13, 11, 20);  // Цвет заливки #0D0B14 (тёмно-сине-фиолетовый)
    global.fade_debug = true;     // [НЕ ИСПОЛЬЗУЕТСЯ] Старый отладочный флаг — нигде не читается
}

/// @description Запускает плавный переход в указанную комнату _room.
function Scr_Fade_Go(_room) {
    if (global.fade_state != 0) return;   // Если переход уже идёт — игнорируем повторный вызов
    global.fade_room  = _room;            // Запоминаем целевую комнату
    global.fade_alpha = 0;                // Начинаем с полностью прозрачного экрана
    global.fade_dir   = 1;                // Включаем фазу закрытия (затемнения)
    global.fade_state = 1;                // Переводим автомат в активное состояние
}

/// @description Обновляет прозрачность и меняет комнату в середине перехода. Вызывается каждый кадр из Obj_Camera / Step.
function Scr_Fade_Step() {
    // [ЗАМЕТКА] global.fade_debug нигде не выводится, но F2 делит одну клавишу с Obj_Debug (debug_on).
    // Если этот флаг больше не нужен, блок ниже можно удалить.
    if (keyboard_check_pressed(vk_f2))
        global.fade_debug = !global.fade_debug;

    if (global.fade_state == 0) return;   // Переход не запущен — делать нечего

    // Сдвигаем прозрачность вверх (при dir = +1) или вниз (при dir = -1)
    global.fade_alpha += global.fade_speed * global.fade_dir;

    // Фаза 1 завершилась: экран полностью закрыт
    if (global.fade_dir == 1 && global.fade_alpha >= 1) {
        global.fade_alpha = 1;            // Жёстко зажимаем на 1, чтобы не уйти в 1.04
        global.fade_dir   = -1;           // Разворачиваем направление: теперь экран будет открываться
        room_goto(global.fade_room);      // Ставим смену комнаты в конец текущего кадра
    }
    // Фаза 2 завершилась: экран в новой комнате полностью открыт
    else if (global.fade_dir == -1 && global.fade_alpha <= 0) {
        global.fade_alpha = 0;            // Жёстко зажимаем на 0
        global.fade_dir   = 0;            // Останавливаем движение
        global.fade_state = 0;            // Возвращаем автомат в режим покоя
    }
}
