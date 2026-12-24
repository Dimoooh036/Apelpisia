/// @description Draw GUI End — кадр в fullscreen + переход между комнатами

// Полноэкранная Рамка
if (WIN_GET_FULL && !instance_exists(Obj_Palette_Controller)) {
    draw_clear_alpha(c_black, 1);            // чёрные поля

    var _x = floor(GUI_W / 2 - APP_W / 2);   // левый верхний угол кадра
    var _y = floor(GUI_H / 2 - APP_H / 2);
    draw_surface(APP_SURF, _x, _y);          // сама игра, 1:1

    // Рамка: контур в 1 пиксель СНАРУЖИ кадра
    draw_set_color(c_white);
    draw_set_alpha(1);
    draw_rectangle(_x - 1, _y - 1, _x + APP_W, _y + APP_H, true);
    draw_set_color(c_white);
}

// Плашка перехода: поверх всего, в ОБОИХ режимах
if (global.fade_alpha > 0) {
    draw_set_alpha(global.fade_alpha);
    draw_set_color(global.fade_col);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// Отладка: F2 вкл/выкл
if (global.fade_debug) {
    // Меню оставило Font_Main (без кириллицы) и своё выравнивание — нормализуем
    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_yellow);

    // state + dir свёрнуты в одно читаемое слово
    var _phase = "idle";
    if (global.fade_state == 1)
        _phase = (global.fade_dir == 1) ? "closing" : "opening";

    // комната: во время перехода показываем ещё и цель
    var _rname = room_get_name(room);
    if (global.fade_state == 1)
        _rname += "  ->  " + room_get_name(global.fade_room);

    var _full  = WIN_GET_FULL ? "1" : "0";
    var _scale = APP_W / BASE_W;

    draw_text(8,  8, "fade  " + _phase
        + "  alpha=" + string_format(global.fade_alpha, 4, 2));
    draw_text(8, 22, "room  " + _rname);
    draw_text(8, 36, "mode  full=" + _full
        + "  x" + string(_scale)
        + "  fps=" + string(fps));
    draw_text(8, 50, "size  GUI " + string(GUI_W) + "x" + string(GUI_H)
        + "  APP " + string(APP_W) + "x" + string(APP_H));
    draw_text(8, 64, "view  x=" + string(VIEW_X) + " y=" + string(VIEW_Y));
	
	    // Текущий спрайт и скорость Игрока
    if (instance_exists(Obj_Player)){
        draw_text(8, 78, "sprite  " + sprite_get_name(Obj_Player.sprite_index)
            + "  idx=" + string(Obj_Player.image_index));

        var _spd = point_distance(Obj_Player.xprevious, Obj_Player.yprevious,
                                  Obj_Player.x, Obj_Player.y);
        draw_text(8, 92, "speed  " + string_format(_spd, 4, 2) + " px/frame");
    }

    draw_set_color(c_white);
}
