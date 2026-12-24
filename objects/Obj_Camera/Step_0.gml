check_toggle_fullscreen();   // F4
check_cycle_window_size();   // F3

// F5 Выйти в Главное Меню
if (keyboard_check_pressed(vk_f5)) {
    room_goto(Room_Menu);
}

// Переход между комнатами + F2 (отладочный текст)
Scr_Fade_Step();
