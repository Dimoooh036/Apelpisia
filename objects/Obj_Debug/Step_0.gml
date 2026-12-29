/// Переключение отладочных оверлеев и запись FPS в историю графика.

// F1 - встроенный системный отладчик GameMaker (график нагрузки, память, текстуры, батчи).
if (keyboard_check_pressed(vk_f1)) {
    show_debug_overlay(!is_debug_overlay_open());
}

// F2 — показать или скрыть МОЙ отладочный оверлей
// [ЗАМЕТКА] На vk_f2 также реагирует неиспользуемый global.fade_debug в Scr_Fade_Step().
if (keyboard_check_pressed(vk_f2)) {
    debug_on = !debug_on;
}

fps_hist[graph_idx] = fps;	// Записываем текущий FPS в текущую ячейку кольцевого буфера
// Сдвигаем указатель на +1; когда дойдём до graph_len (120), mod вернёт его обратно в 0
graph_idx = (graph_idx + 1) mod graph_len;
