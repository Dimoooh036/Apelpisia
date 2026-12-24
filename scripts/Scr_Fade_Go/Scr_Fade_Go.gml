//  Переход между комнатами: state / dir / alpha / speed

/// Инициализация. Один раз — из Obj_Camera\Create.
function Scr_Fade_Init() {
    global.fade_state = 0;        // 0 = покой, 1 = идёт переход
    global.fade_dir   = 0;        // +1 закрываем, -1 открываем, 0 стоим
    global.fade_alpha = 0;        // непрозрачность плашки 0..1
    global.fade_speed = 0.08;     // шаг за кадр: 12-13 кадров на фазу ≈ 0.2 с при 60 fps
    global.fade_room  = room;     // куда едем (заполняет Scr_Fade_Go)
    global.fade_col   = make_color_rgb(13, 11, 20);  // #0D0B14
    global.fade_debug = true;     // F2: жёлтый текст (поменяй на false после проверки)
}

/// Запрос перехода в комнату _room.
function Scr_Fade_Go(_room) {
    if (global.fade_state != 0) return;   // переход уже идёт — повтор в сторону
    global.fade_room  = _room;
    global.fade_alpha = 0;
    global.fade_dir   = 1;                // начинаем закрывать экран
    global.fade_state = 1;
}

/// Каждый кадр — из Obj_Camera\Step.
function Scr_Fade_Step() {
    // F2 — вкл/выкл отладочный текст. Стоит ДО return,
    // иначе при state=0 мы выйдем из функции и кнопка не сработает.
    if (keyboard_check_pressed(vk_f2))
        global.fade_debug = !global.fade_debug;

    if (global.fade_state == 0) return;   // перехода нет - больше делать нечего

    global.fade_alpha += global.fade_speed * global.fade_dir;

    if (global.fade_dir == 1 && global.fade_alpha >= 1) {        // экран закрыт
        global.fade_alpha = 1;
        global.fade_dir   = -1;             // с этого момента открываем
        room_goto(global.fade_room);        // смена комнаты в конце этого шага
    }
    else if (global.fade_dir == -1 && global.fade_alpha <= 0) {  // экран открыт
        global.fade_alpha = 0;
        global.fade_dir   = 0;
        global.fade_state = 0;              // переход закончен
    }
}