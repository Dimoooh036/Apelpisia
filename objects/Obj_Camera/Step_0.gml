/*
if (instance_exists(follow))
{
	xTo = follow.x;
	yTo = follow.y;
}

x += (xTo - x)/25;
y += (yTo - y)/25;

camera_set_view_pos(
	view_camera[0],
	floor(x-(camWidth*0.5)),
	floor(y-(camHeight*0.5))
);


floor() your final camera view position tomake it an integer.
BUT the x/y of the camera objectstill tracks its "full" position

Используйте floor() для преобразования конечной позиции камеры в целое число.
НО координаты x/y объекта камеры по-прежнему отслеживают его "полное" положение.
*/

// Обновление эффектов тряски камеры
shake.update();     // Применяет текущие смещения камеры, вызванные shake (тряской)

// Обработка изменения зума камеры
zoom.change();      // Проверяет прокрутку мыши и изменяет масштаб камеры соответственно

// Управление окном и экраном
check_toggle_fullscreen();    // Проверяет, нужно ли переключить полноэкранный режим
check_cycle_window_size();    // Проверяет, нужно ли изменить размер окна (например, через горячие клавиши)
