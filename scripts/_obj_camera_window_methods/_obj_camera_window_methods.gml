function Scr_obj_camera_window_methods(){

    // Проверяет нажатие F4 — переключение полноэкранного режима
    check_toggle_fullscreen = function(){
        if (keyboard_check_pressed(vk_f4)){
            window_set_fullscreen(!WIN_GET_FULL);

            // application_surface_draw_enable(!WIN_GET_FULL);
            var _scale = WIN_GET_FULL ? calculate_max_window_scale() : window_scale;
            surface_resize(APP_SURF, BASE_W * _scale, BASE_H * _scale);
            Scr_Apply_View();

            // GUI = размер окна, чтобы Draw_77 (считает в пикселях окна)
            // рисовал точно. При выходе — обратно виртуальное разрешение.
            if (WIN_GET_FULL) {
                display_set_gui_size(BASE_W * _scale, BASE_H * _scale);  // GUI = размер поверхности
            } else {
                display_set_gui_size(BASE_W, BASE_H);
            }
        }
    }

    // Проверяет нажатие F3 — циклическая смена масштаба окна (1..max)
    check_cycle_window_size = function(){
        if(keyboard_check_pressed(vk_f3)){
            if(WIN_GET_FULL) exit;

            var _new_scale = (window_scale + 1) mod (calculate_max_window_scale() + 1);
            window_scale = max(_new_scale, 1);
            window_set_size(BASE_W * window_scale, BASE_H * window_scale);
            window_center();
            surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale);
            Scr_Apply_View();   // ← НОВОЕ: порт пересчитывается под размер окна
       }
    }

    // Максимальный ЦЕЛОЧИСЛЕННЫЙ масштаб, чтобы картинка влезла в экран
    calculate_max_window_scale = function(){
        return floor(min(DISP_H / BASE_H, DISP_W / BASE_W));
    }

    // Инициализация окна при старте игры
    init_window = function(){
        window_set_size(BASE_W * window_scale, BASE_H * window_scale);
        window_center();
        surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale);
        display_set_gui_size(BASE_W, BASE_H);
    }
}