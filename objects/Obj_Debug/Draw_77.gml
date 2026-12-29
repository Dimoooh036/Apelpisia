/// Рисует отладочную панель (график FPS + текст) поверх кадра.

if (!debug_on) exit;

// --- Настройки шрифта и точки отсчёта текста ---
draw_set_font(-1);	// Выбирает встроенный стандартный шрифт GameMaker (пока нет своего Font_Debug)
draw_set_halign(fa_left);	// Выравнивание по горизонтали на ЛЕВЫЙ край текста
draw_set_valign(fa_top);	// Выравнивание по вертикали на ВЕРХНИЙ край текста

// --- Отступы панели ---
var _x = 12;   // Отступ всей панели от левого края экрана
var _y = 12;   // Отступ всей панели от верхнего края экрана
var _pad = 8;  // Внутренний отступ (padding) от границ тёмной подложки до графика и текста

// --- Собираем значения заранее, чтобы до рисования посчитать ширину и высоту подложки ---
var _target_fps = game_get_speed(gamespeed_fps);   // Целевой FPS из настроек проекта (обычно 60)
// delta_time — сколько микросекунд длился прошлый кадр; делим на 1000, чтобы получить миллисекунды (~16.7 ms для 60 FPS)
var _frame_ms   = delta_time / 1000.0;
// Короткая подпись режима окна: "full" — полный экран, "win" — оконный режим
var _full       = WIN_GET_FULL ? "full" : "win";
// Во сколько раз application_surface больше базового разрешения (например, 360*3 / 360 = 3)
var _scale      = APP_W / BASE_W;

// Определяем текстовую фазу перехода между комнатами (из Scr_Fade_Go.gml):
// "idle" — перехода нет, "closing" — экран затемняется, "opening" — экран открывается
var _phase = "idle";
if (global.fade_state == 1) {
    _phase = (global.fade_dir == 1) ? "closing" : "opening";
}

// Массив строк, которые будут выведены друг под другом (потом в цикле через draw_text).
// string(...) переводит число в текст; string_format(val, total, dec) — формат с total символами и dec знаками после точки.
var _lines = [
    // 1. Текущий FPS / целевой FPS, (fps_real — максимум без ограничения), время кадра в мс (4 знака всего, 1 после точки)
    "FPS   " + string(fps) + " / " + string(_target_fps)
        + "  (real: " + string(fps_real) + ")  "
        + string_format(_frame_ms, 4, 1) + " ms",
    // 2. Имя текущей комнаты, общее число активных экземпляров объектов в ней и фаза перехода
    "ROOM  " + room_get_name(room)
        + "  inst=" + string(instance_count)
        + "  fade=" + _phase,
    // 3. Режим окна, множитель масштаба и размеры: WIN (окно), APP (application_surface), GUI (слой интерфейса)
    "MODE  " + _full + "  x" + string(_scale)
        + "  WIN " + string(WIN_W) + "x" + string(WIN_H)
        + "  APP " + string(APP_W) + "x" + string(APP_H)
        + "  GUI " + string(GUI_W) + "x" + string(GUI_H),
    // 4. Округлённые мировые координаты левого верхнего угла камеры (макросы VIEW_X / VIEW_Y)
    "VIEW  x=" + string(round(VIEW_X)) + " y=" + string(round(VIEW_Y))
];

// --- Дополнительная строка: информация об игроке (если он есть в комнате) ---
if (instance_exists(Obj_Player)) {
    // Реально пройденное расстояние за прошлый кадр: дистанция между (xprevious, yprevious) и текущими (x, y)
    var _spd = point_distance(Obj_Player.xprevious, Obj_Player.yprevious,
                              Obj_Player.x, Obj_Player.y);
    // array_push добавляет строку в конец массива _lines:
    // координаты игрока, скорость (3 знака, 2 после точки), имя спрайта и номер целого кадра [floor(...)]
    array_push(_lines,
        "PLAY  (" + string(round(Obj_Player.x)) + ", " + string(round(Obj_Player.y)) + ")"
        + "  spd=" + string_format(_spd, 3, 2)
        + "  " + sprite_get_name(Obj_Player.sprite_index)
        + " [" + string(floor(Obj_Player.image_index)) + "]"
    );
}

// --- Дополнительная строка: информация о контроллере палитры (если он есть в комнате) ---
if (instance_exists(Obj_Palette_Controller)) {
    var _pc = Obj_Palette_Controller;    // Короткая ссылка на экземпляр контроллера
    var _active = 0;                     // Счётчик включённых (цветных) слотов палитры
    for (var i = 0; i < array_length(_pc.palette); i++) {
        // Если состояние больше 0.5 — считаем цвет «включённым»
        if (_pc.state[i] > 0.5) _active++;
    }
    var _r0 = _pc.test_row * 8;                                   // Первый ID цвета в текущем ряду (0, 8, 16, ...)
    var _r1 = min(_r0 + 7, array_length(_pc.palette) - 1);        // Последний ID цвета в текущем ряду (не выше конца массива)
    // Показываем номер ряда и диапазон ID, сколько цветов включено из общего числа, и жива ли GPU-поверхность pal_surf
    array_push(_lines,
        "PAL   row=" + string(_pc.test_row) + " (" + string(_r0) + "-" + string(_r1) + ")"
        + "  on=" + string(_active) + "/" + string(array_length(_pc.palette))
        + "  surf=" + (surface_exists(_pc.pal_surf) ? "OK" : "LOST")
    );
}

// --- Авторасчёт размеров тёмной подложки (график + подписи + все строки) ---
var _graph_h = 40;               // Высота графика FPS в пикселях
var _max_w   = graph_len + 120;  // Минимальная ширина под график (120px) + место под текст справа от него
// Проходим по всем строкам и берём ширину самой длинной (string_width возвращает ширину текста в пикселях)
for (var i = 0; i < array_length(_lines); i++) {
    _max_w = max(_max_w, string_width(_lines[i]));
}
var _box_w = _max_w + _pad * 2;                                            // Итоговая ширина (текст + поля слева/справа)
var _box_h = _pad * 2 + array_length(_lines) * line_h + _graph_h + 10;     // Итоговая высота (поля + график + зазор 10px + строки)

// --- Тёмная полупрозрачная подложка ---
draw_set_alpha(0.65);                                                      // 65% непрозрачности
draw_set_color(c_black);                                                   // Чёрный цвет
draw_rectangle(_x, _y, _x + _box_w, _y + _box_h, false);                   // false = залитый прямоугольник
draw_set_alpha(1);                                                         // Сразу возвращаем полную непрозрачность

// --- График FPS (вверху панели) ---
var _gx = _x + _pad;     // Левый X области графика
var _gy = _y + _pad;     // Верхний Y области графика
var _gw = graph_len;     // Ширина графика (по 1 пикселю на каждый из 120 сохранённых кадров)

// Тёмно-серая рамка графика (true = только контур) и средняя линия (половина FPS, например 30)
draw_set_color(c_dkgray);
draw_rectangle(_gx, _gy, _gx + _gw, _gy + _graph_h, true);
draw_line(_gx, _gy + _graph_h * 0.5, _gx + _gw, _gy + _graph_h * 0.5);

// Столбики графика: слева самые старые кадры, справа самый свежий
for (var i = 0; i < graph_len; i++) {
    // graph_idx указывает на САМУЮ старую ячейку (которая будет перезаписана следующей) — с неё и начинаем
    var _k   = (graph_idx + i) mod graph_len;
    var _val = clamp(fps_hist[_k], 0, _target_fps);                        // Зажимаем FPS между 0 и целевым (60)
    var _bh  = round((_val / _target_fps) * _graph_h);                     // Высота столбика в пикселях

    // Цвет столбика: >=90% нормы — лаймовый, >=50% — жёлтый, ниже 50% — красный
    if (_val >= _target_fps * 0.9)      draw_set_color(c_lime);
    else if (_val >= _target_fps * 0.5) draw_set_color(c_yellow);
    else                                draw_set_color(c_red);

    // Рисуем вертикальную линию от дна графика вверх на высоту _bh
    draw_line(_gx + i, _gy + _graph_h, _gx + i, _gy + _graph_h - _bh);
}

// --- Подписи справа от графика (текущий FPS и время кадра в мс) ---
draw_set_color(c_white);
draw_text(_gx + _gw + 12, _gy + 4, "FPS: " + string(fps));
draw_text(_gx + _gw + 12, _gy + 22, "ms:  " + string_format(_frame_ms, 4, 1));

// --- Вывод всех строк из массива _lines ниже графика ---
var _ty = _gy + _graph_h + 10;   // Стартовый Y первой строки (под графиком + 10px отступа)
draw_set_color(c_yellow);        // Жёлтый цвет текста
for (var i = 0; i < array_length(_lines); i++) {
    draw_text(_gx, _ty + i * line_h, _lines[i]);
}

// Сбрасываем цвет обратно в белый, чтобы не перекрасить дальнейшую отрисовку (GUI и т.д.)
draw_set_color(c_white);
