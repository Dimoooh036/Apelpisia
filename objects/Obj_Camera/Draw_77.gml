/*
gpu_set_blendenable(false);
var _scale = window_get_width()/camWidth;
draw_surface_ext
(
	application_surface,
	0 - (frac(x)*_scale),
	0 - (frac(y)*_scale),
	_scale,
	_scale,
	0,
	c_white,
	1.0
);
gpu_set_blendenable(true);


//Draw app surface manually.
//Scale by target game resolution.
//subtract one pixel of size from x/y.
//subtract decimal component of cam x/y,
//to give "true" camera position
*/

// Проверяем, находится ли окно в полноэкранном режиме
if (!WIN_GET_FULL) exit; // Если нет — выходим из текущей функции/скрипта
// Отключаем смешивание цветов (alpha blending) для корректного отрисовывания поверхности
gpu_set_blendenable(false);
// Рисуем игровую поверхность (например, весь рендер приложения) по центру окна
// APP_SURF — поверхность с готовым кадром игры
// WIN_W / 2 - APP_W / 2, WIN_H / 2 - APP_H / 2 — центрируем поверхность на экране
draw_surface(APP_SURF, WIN_W / 2 - APP_W / 2, WIN_H / 2 - APP_H / 2);
// Включаем смешивание цветов обратно, чтобы дальнейшая отрисовка с прозрачностью работала нормально
gpu_set_blendenable(true);