if (!instance_exists(target)) exit;   // игрока может не быть (меню) — просто ждём

// 1. Куда камера ХОТЕЛА бы быть: цель должна быть по центру вида
	var _tx = target.x - BASE_W / 2;
	var _ty = target.y - BASE_H / 2;

// 2. Плавно едем туда (lerp — ядро из видео Sara Spalding)
	x = lerp(x, _tx, follow_speed);
	y = lerp(y, _ty, follow_speed);

// 3. Не выходим за границы комнаты.
//    max(0, ...) — если комната МЕНЬШЕ вида, граница просто 0
if (instance_exists(target)) {
	var _max_x = max(0, room_width  - BASE_W);
	var _max_y = max(0, room_height - BASE_H);
	x = clamp(x, 0, _max_x);
	y = clamp(y, 0, _max_y);

	camera_set_view_pos(VIEW, x, y);        // применяем     // Устанавливает ширину, высоту и позицию камеры с учетом плавного изменения и ограничений

} else {
    // Цели нет (меню): встаём в угол комнаты на целые,
    // чтобы не утащить с собой позицию из прошлой комнаты
    x = 0;
    y = 0;
    camera_set_view_pos(VIEW, x, y);
}
