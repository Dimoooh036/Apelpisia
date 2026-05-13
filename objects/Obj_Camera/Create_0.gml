/*
camWidth = 384;
camHeight = 288;

surface_resize (application_surface,camWidth+1,camHeight+1);
application_surface_draw_enable(false);

follow = instance_find(Obj_Player, 0);
xTo = x;
yTo = y;

room_goto(Room_Start)

//Add one to your base resolution and camera size
//Добавьте единицу к базовому разрешению и размеру камеры
//disable your application surface drawing
//отключите отрисовку поверхности в приложении
*/

_obj_camera_view_methods()       // Подключает методы/функции управления камерой (view)
_obj_camera_window_methods()     // Подключает методы/функции управления окном игры

// Вычисляет максимальный масштаб окна, чтобы игра корректно помещалась на экран
window_scale = calculate_max_window_scale();
init_window();       // Инициализирует окно игры (размер, масштаб и другие параметры)

// Создаёт объект системы тряски камеры (эффект удара/взрыва)
shake = new Shake();

zoom = {
    width: BASE_W,              // Текущая ширина области камеры (начальный масштаб)
    height: BASE_H,             // Текущая высота области камеры
    spd: .1,                    // Скорость плавного изменения зума (интерполяция)
    inc: 100,                   // Шаг изменения зума при прокрутке колеса мыши
    min_width: BASE_W / 6,      // Минимально возможный зум (максимальное приближение)
    max_width: BASE_W * 10,     // Максимально возможный зум (максимальное отдаление)
    set: function(_width) {
		// Ограничивает ширину камеры в допустимых пределах
        width = clamp(_width, min_width, max_width);
		// Пересчитывает высоту камеры, сохраняя пропорции экрана
        height = width / BASE_ASPECT;
    },
    change: function(){
		// Определяет направление прокрутки колеса мыши
        var _zoom = mouse_wheel_down() - mouse_wheel_up();
        set(width + _zoom * inc);	// Изменяет ширину камеры (зум)
    },
    apply: function(){
        var _center_x = VIEW_CENTER_X; // X координата центра камеры
        var _center_y = VIEW_CENTER_Y; // Y координата центра камеры
		//Плавно изменяет размер области просмотра камеры. round() значит надо добавить...
        camera_set_view_size(VIEW, lerp(VIEW_W, width, spd), lerp(VIEW_H, height, spd));
		// Устанавливает позицию камеры так, чтобы центр оставался в нужной точке
        camera_set_view_pos(VIEW, _center_x - VIEW_W / 2, _center_y - VIEW_H / 2);
    }
}

room_goto(Room_Start) // Переходит в указанную комнату игры

current_target = Obj_Player; // Объект, за которым будет следить камера
