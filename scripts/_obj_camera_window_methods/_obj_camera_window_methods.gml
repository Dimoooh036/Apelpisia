/// @description Создаёт внутри вызывающего объекта (Obj_Camera) 4 метода для управления окном,
/// масштабом, полноэкранным режимом и размером application_surface / GUI.
function Scr_obj_camera_window_methods(){

    // --- F4: переключение полноэкранного режима ---
    check_toggle_fullscreen = function(){
        // keyboard_check_pressed срабатывает ОДИН раз в кадр нажатия (не пока клавиша зажата)
        if (keyboard_check_pressed(vk_f4)){
            // Инвертируем режим: если было окно -> fullscreen, если был fullscreen -> окно
            window_set_fullscreen(!WIN_GET_FULL);

            // В старой версии тут включали/выключали автовывод application_surface:
            // теперь этим заведует Obj_Palette_Controller (чтобы применять шейдер).
            // application_surface_draw_enable(!WIN_GET_FULL);

            // В fullscreen берём максимальный целый масштаб под монитор, в окне — текущий window_scale
            var _scale = WIN_GET_FULL ? calculate_max_window_scale() : window_scale;
            // Подгоняем размер главной поверхности игры под выбранный масштаб (чтобы пиксели были чёткими)
            surface_resize(APP_SURF, BASE_W * _scale, BASE_H * _scale);
            // Пересчитываем порт камеры под новый размер поверхности
            Scr_Apply_View();

            // Подгоняем GUI-слой:
            // - в fullscreen ставим его равным поверхности (пиксель в пиксель)
            // - в оконном режиме возвращаем виртуальные 360x270 (BASE_W x BASE_H)
            // [ЗАМЕТКА] В Obj_Dialog размеры gui_w/gui_h кешируются один раз в Create,
            // поэтому если нажать F4 во время открытого диалога, окно диалога не перестроится.
            if (WIN_GET_FULL) {
                display_set_gui_size(BASE_W * _scale, BASE_H * _scale);
            } else {
                display_set_gui_size(BASE_W, BASE_H);
            }
        }
    }

    // --- F3: циклическая смена масштаба окна (1x -> 2x -> ... -> max -> 1x) ---
    check_cycle_window_size = function(){
        if(keyboard_check_pressed(vk_f3)){
            // В полноэкранном режиме менять размер окна нельзя — просто выходим
            if(WIN_GET_FULL) exit;

            // mod — остаток от деления: когда масштаб доходит до max, следующее значение станет 0
            var _new_scale = (window_scale + 1) mod (calculate_max_window_scale() + 1);
            // max(..., 1) не даёт масштабу стать 0: после max сразу перепрыгиваем на 1
            window_scale = max(_new_scale, 1);

            window_set_size(BASE_W * window_scale, BASE_H * window_scale);    // Меняем размер окна
            window_center();                                                   // Ставим окно по центру монитора
            surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale); // Подгоняем поверхность
            Scr_Apply_View();                                                  // Пересчитываем порт камеры
       }
    }

    // --- Максимальный ЦЕЛОЧИСЛЕННЫЙ масштаб под текущий монитор ---
    // min() выбирает более «тесную» сторону (ширину или высоту),
    // floor() округляет вниз до целого числа, чтобы пиксель-арт не искажался (каждый пиксель = N×N).
    calculate_max_window_scale = function(){
        return floor(min(DISP_H / BASE_H, DISP_W / BASE_W));
    }

    // --- Первичная настройка окна при запуске игры (из Obj_Camera / Create) ---
    init_window = function(){
        window_set_size(BASE_W * window_scale, BASE_H * window_scale);        // Стартовый размер окна
        window_center();                                                       // Центрируем окно на экране
        surface_resize(APP_SURF, BASE_W * window_scale, BASE_H * window_scale); // Стартовый размер application_surface
        display_set_gui_size(BASE_W, BASE_H);                                  // GUI = базовые 360x270
    }
}
