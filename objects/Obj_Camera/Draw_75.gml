/// @description Draw GUI End (Draw_75) — самый последний слой отрисовки (поверх мира и диалогов).
// Рисует: 1) рамку в fullscreen (если в комнате нет Obj_Palette_Controller), 2) плашку перехода комнат.

// --- 1. Полноэкранный вывод с белой рамкой ---
// Если в комнате есть Obj_Palette_Controller, он сам рисует application_surface и рамку в Draw_77 (с шейдером).
// Проверка !instance_exists(...) нужна, чтобы мы не нарисовали кадр второй раз поверх шейдера.
if (WIN_GET_FULL && !instance_exists(Obj_Palette_Controller)) {
    draw_clear_alpha(c_black, 1);            // Заливаем экран непрозрачным чёрным (фон для полос по краям)

    var _x = floor(GUI_W / 2 - APP_W / 2);   // Левый край кадра (если GUI = APP, то будет 0)
    var _y = floor(GUI_H / 2 - APP_H / 2);   // Верхний край кадра
    draw_surface(APP_SURF, _x, _y);          // Рисуем готовую картинку игры (application_surface) 1:1

    // Белая контурная рамка толщиной 1 пиксель СНАРУЖИ игрового кадра
    draw_set_color(c_white);                 // Ставим белый цвет рисования
    draw_set_alpha(1);                       // Ставим полную непрозрачность
    // Последний аргумент true = только контур (outline), false = залитый прямоугольник
    draw_rectangle(_x - 1, _y - 1, _x + APP_W, _y + APP_H, true);
    draw_set_color(c_white);                 // (Избыточно — цвет и так белый)
}

// --- 2. Плашка перехода между комнатами (работает и в окне, и в fullscreen) ---
// Рисуется в Draw GUI End, поэтому плавно накрывает и мир, и Obj_Dialog, и всё остальное.
if (global.fade_alpha > 0) {
    draw_set_alpha(global.fade_alpha);       // Текущая непрозрачность заливки (0..1)
    draw_set_color(global.fade_col);         // Цвет заливки (#0D0B14 из Scr_Fade_Init)
    draw_rectangle(0, 0, GUI_W, GUI_H, false); // Сплошной прямоугольник на весь GUI-экран

    // ОБЯЗАТЕЛЬНО сбрасываем цвет и альфу обратно — иначе следующее событие нарисуется полупрозрачным!
    draw_set_alpha(1);
    draw_set_color(c_white);
}
