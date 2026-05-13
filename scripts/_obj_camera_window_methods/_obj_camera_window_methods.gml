function _obj_camera_window_methods(){
	// Проверяет, нажата ли клавиша F4 для переключения полноэкранного режима
    check_toggle_fullscreen = function(){
        
        if (keyboard_check_pressed(vk_f4)){
            window_set_fullscreen(!WIN_GET_FULL);	// Переключаем полноэкранный режим
            
			// Включаем/выключаем отрисовку на основной поверхности приложения в зависимости от режима
            application_surface_draw_enable(!WIN_GET_FULL)
            // Выбираем масштаб окна: если полноэкран, максимальный, иначе сохранённый
            var _scale = WIN_GET_FULL ? calculate_max_window_scale() : window_scale;
            // Изменяем размер поверхности приложения, чтобы она соответствовала новому масштабу
            surface_resize(APP_SURF, BASE_W * _scale, BASE_H * _scale);
        }
    }
    
	// Проверяет, нажата ли клавиша F3 для циклического изменения масштаба окна
    check_cycle_window_size = function(){
        if(keyboard_check_pressed(vk_f3)){
           if(WIN_GET_FULL) exit;	// Не изменяем масштаб, если полноэкранный режим включен
               
           // Циклически увеличиваем масштаб на 1 и сбрасываем, если достигнут максимум
            var _new_scale = (window_scale + 1) mod (calculate_max_window_scale() + 1);
            window_scale = max(_new_scale, 1); // Минимальный масштаб = 1
            // Применяем новый размер окна
            window_set_size(BASE_W * window_scale, BASE_H * window_scale);
            window_center(); // Центрируем окно на экране
            // Изменяем размер поверхности приложения под новый масштаб
            surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale);
       }
    }
    
    // Вычисляет максимально возможный масштаб окна, чтобы оно помещалось на экран
    calculate_max_window_scale = function(){
        var _max_h_scale = DISP_H / BASE_H; // Максимальное количество вертикальных "кратностей"
        var _max_w_scale = DISP_W / BASE_W; // Максимальное количество горизонтальных "кратностей"
        
        // Если масштаб точно делится на высоту, уменьшаем на 1, чтобы избежать выхода за границы
        if(frac(_max_h_scale) == 0) {
            _max_h_scale--;
        }
        
        return floor(min(_max_h_scale, _max_w_scale)); // Возвращаем наименьший масштаб по ширине или высоте
    }

    // Инициализация окна игры
    init_window = function(){
       // Устанавливаем размер окна с учётом текущего масштаба
       window_set_size(BASE_W * window_scale, BASE_H * window_scale);
       window_center(); // Центрируем окно на экране
       // Устанавливаем размер основной поверхности приложения под текущий масштаб
       surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale);
       // Устанавливаем размер GUI независимо от масштаба (для корректного отображения интерфейса)
       display_set_gui_size(BASE_W, BASE_H);
    }
    
}