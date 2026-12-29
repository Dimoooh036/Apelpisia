/// @description Post-Draw (Draw_77) — выводит application_surface на экран через шейдер Shd_Palette_Swap.
// Заменяет стандартный вывод, отключённый в Create_0 (application_surface_draw_enable(false)).

// --- 1. Обновление текстуры-палитры ---
// Пересобираем pal_surf, если поменяли state[] (dirty == true) ИЛИ система сбросила GPU-поверхность
// (например, при сворачивании окна / Alt+Tab / изменении режима экрана).
if (dirty || !surface_exists(pal_surf)) {
    rebuild_palette();
}

// --- 2. Реальный прямоугольник игрового кадра внутри окна ---
// application_get_position() возвращает [x1, y1, x2, y2] — сохраняет пропорции и чёрные полосы.
var _pos = application_get_position();
var _x = _pos[0];              // Левый край кадра
var _y = _pos[1];              // Верхний край кадра
var _w = _pos[2] - _pos[0];    // Ширина кадра (x2 - x1)
var _h = _pos[3] - _pos[1];    // Высота кадра (y2 - y1)

// --- 3. Отрисовка кадра через шейдер ---
draw_clear_alpha(c_black, 1);                      // Заливаем поля вокруг кадра непрозрачным чёрным

// Выключаем альфа-смешивание: кадр рисуется целиком поверх чёрного фона,
// блендинг не нужен и может исказить полупрозрачные пиксели на application_surface.
gpu_set_blendenable(false);

shader_set(Shd_Palette_Swap);                      // Активируем наш шейдер подмены палитры

// Передаём GPU-текстуру таблицы pal_surf в uniform-семплер u_pal шейдера
texture_set_stage(u_pal, surface_get_texture(pal_surf));

// КРИТИЧНО: выключаем линейное сглаживание (фильтрацию) для u_pal!
// Иначе видеокарта смешает соседние пиксели таблицы между собой, и цвета перестанут точно совпадать.
gpu_set_texfilter_ext(u_pal, false);

// Рисуем весь готовый кадр мира (application_surface) с применённым шейдером в область (_x, _y, _w, _h)
draw_surface_stretched(application_surface, _x, _y, _w, _h);

// Сразу возвращаем всё в стандартное состояние, чтобы шейдер и выключенный блендинг
// не затронули Obj_Debug (Post-Draw с depth -9999) и Draw GUI (диалоги, fade).
shader_reset();
gpu_set_blendenable(true);

// --- 4. Белая контурная рамка в полноэкранном режиме (на 1 px снаружи кадра) ---
// (Obj_Camera/Draw_75 пропускает свою рамку, когда этот объект есть в комнате.)
if (WIN_GET_FULL) {
    draw_set_color(c_white);
    draw_set_alpha(1);
    draw_rectangle(_x - 1, _y - 1, _x + _w, _y + _h, true);   // true = только контур
}
