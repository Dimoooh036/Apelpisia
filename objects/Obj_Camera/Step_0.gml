/// @description Step — горячие клавиши окна, быстрый выход в меню и шаг затемнения.

// Метод из _obj_camera_window_methods.gml:
// по F4 переключает fullscreen, ресайзит application_surface, обновляет порт и размер GUI.
check_toggle_fullscreen();

// Метод из _obj_camera_window_methods.gml:
// по F3 (только в оконном режиме) меняет масштаб окна по кругу 1x..max и пересчитывает порт.
check_cycle_window_size();

// F5 — быстрый сброс в главное меню НАПРЯМУЮ (мгновенно, в обход плавного затемнения Scr_Fade_Go).
if (keyboard_check_pressed(vk_f5)) {
    room_goto(Room_Menu);
}

// Функция из Scr_Fade_Go.gml: каждый кадр двигает global.fade_alpha,
// на максимуме (1.0) переключает комнату через room_goto, потом плавно открывает экран обратно.
Scr_Fade_Step();
