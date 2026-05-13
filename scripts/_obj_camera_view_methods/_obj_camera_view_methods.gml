function _obj_camera_view_methods(){
	// Sets the object that the camera will track
	// Устанавливает объект, за которым будет следить камера
    set_target = function(_target){
        current_target = _target;
    }
    
	// Checks whether the current camera target exists
	// Проверяет, существует ли текущая цель камеры
    target_is_valid = function(){
        return (!is_struct(current_target) && instance_exists(current_target)) || is_struct(current_target)
    }
    
	// Instantly centers the camera on the current target
	// Мгновенно центрирует камеру на текущей цели
    snap_to_target = function(){
        if(!target_is_valid()) exit;
            
        var _tar_x = current_target.x - VIEW_W / 2;
        var _tar_y = current_target.y - VIEW_H / 2;
        
        camera_set_view_pos_clamped(_tar_x, _tar_y);
    }
    
	// Initialize the camera area and view settings
	// Инициализация области камеры и настроек вида
    init_view = function(){
        view_enabled = true;
        view_visible[0] = true;
        camera_set_view_size(VIEW, BASE_W, BASE_H);
        camera_set_view_target(VIEW, noone);
		
		// Center the camera on the current target
		// Центрируем камеру на текущей цели
        snap_to_target();
        
		// Configuring the display (ports) for the first view
        // Настройка экрана (портов) для первого вида
        view_set_wport(0, 1152)  // Ширина порта камеры на экране
        view_set_hport(0, 864)   // Высота порта камеры на экране
        view_set_xport(0, 0)     // Начальная X позиция порта на экране
        view_set_yport(0, 0)     // Начальная Y позиция порта на экране
    }
    
	// Tracks the target, smoothly centering the camera on it
	// Следит за целью, плавно центрируя камеру на ней
    follow_target = function(){
        if(!target_is_valid()) exit;

        var _tar_x = current_target.x - VIEW_W / 2;
        var _tar_y = current_target.y - VIEW_H / 2;
        
		// Smooth camera movement (LERP)
		// Плавное сглаживание движения камеры (LERP)
        // Если убрать, камера будет "телепортироваться" к цели мгновенно
        //А надо ли мне такое Гладкое Сглаживае Передвижения Камеры?
        _tar_x = lerp(VIEW_X, _tar_x, 0.1);
        _tar_y = lerp(VIEW_Y, _tar_y, 0.1);
        
		// Apply the position, taking into account the room boundaries and shaking
		// Применяем позицию с учётом границ комнаты и тряски
        camera_set_view_pos_clamped(_tar_x, _tar_y);
    }
    
	// Restricts the camera's position to the room's boundaries and adds a shaking effect
	// Ограничивает позицию камеры границами комнаты и добавляет эффект тряски
    camera_set_view_pos_clamped = function(_tar_x, _tar_y){
		// Limit the camera to the dimensions of the room
		// Ограничиваем камеру размерами комнаты
        _tar_x = clamp(_tar_x, 0, room_width - VIEW_W)
        _tar_y = clamp(_tar_y, 0, room_height - VIEW_H)
        // If the camera is larger than the room, center it within the room
		// Если камера больше размера комнаты, центрируем её на комнате
        if(VIEW_W > room_width)
            _tar_x = room_width / 2 - VIEW_W / 2;
        
        if(VIEW_H > room_height)
            _tar_y = room_height / 2 - VIEW_H / 2;
        // Add camera shake offset
		// Добавляем смещение от тряски камеры
        _tar_x += shake.x;
        _tar_y += shake.y;
		// Set the final camera position
        // Применяем финальную позицию камеры
        camera_set_view_pos(VIEW, _tar_x, _tar_y);
    }
}