// ОКНО
Scr_obj_camera_window_methods();				// функции для F3/F4
window_scale = calculate_max_window_scale();
init_window();								// задаёт размер окна И application_surface

// ВИД
Scr_Apply_View();							// включает вид: 384x288, порт = окно

target = Obj_Player;						// за кем следим (одна переменная вместо set_target)
follow_speed = 1;							// плавность 0..1: меньше = мягче

x = 0;										// стартовая позиция — любая,
y = 0;										// правильную выставит Room Start

// ===== ПЕРЕХОД МЕЖДУ КОМНАТАМИ =====
Scr_Fade_Init();							// global: state/dir/alpha/speed/room/col/debug

room_goto(Room_Menu);						// загрузочный прыжок — оставляем
