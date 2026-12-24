// --- Проверка Актуальности Таблицы ---
// Пересобираем таблицу, если изменился state (dirty) ИЛИ если система удалила surface
// (такое бывает при сворачивании окна / Alt+Tab / изменении разрешения).
if (dirty || !surface_exists(pal_surf)) {
    rebuild_palette();
}

// --- Позиция и Размер Экрана Игры ---
// Получаем реальные координаты области игры внутри окна
// (сохраняет правильные пропорции и чёрные полосы, если они есть)
var _pos = application_get_position();
var _x = _pos[0];
var _y = _pos[1];
var _w = _pos[2] - _pos[0];
var _h = _pos[3] - _pos[1];

// --- Отрисовка Экрана Через Шейдер ---
// Заливаем фон чёрным (нужно для чёрных полей в полноэкранном режиме)
draw_clear_alpha(c_black, 1);

// Выключаем смешивание (blending), чтобы полупрозрачность не портила фон кадра
gpu_set_blendenable(false);

// Включаем наш шейдер
shader_set(Shd_Palette_Swap);

// Передаём текстуру нашей таблицы в слот u_pal шейдера
texture_set_stage(u_pal, surface_get_texture(pal_surf));

// Обязательно выключаем сглаживание (фильтрацию) для u_pal,
// иначе видеокарта перемешает соседние пиксели таблицы между собой!
gpu_set_texfilter_ext(u_pal, false);

// Рисуем весь накопленный кадр игры (application_surface) с применённым шейдером
draw_surface_stretched(application_surface, _x, _y, _w, _h);

// Возвращаем всё в обычное состояние, чтобы не повлиять на интерфейс (Draw GUI)
shader_reset();
gpu_set_blendenable(true);

// --- Рамка В Полноэкранном Режиме ---
if (WIN_GET_FULL) {
    draw_set_color(c_white);
    draw_set_alpha(1);
    draw_rectangle(_x - 1, _y - 1, _x + _w, _y + _h, true);
}
