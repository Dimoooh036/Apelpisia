/// Ввод, прыжок по Z, движение в 8 сторон, коллизии и выбор спрайта.

// Пока открыт любой диалог - полностью замораживаем игрока
if (instance_exists(Obj_Dialog)) exit;

// [ТЕСТ] Нажатие E в ЛЮБОМ месте комнаты открывает эту реплику
// (пересекается по клавише E с Obj_NPC_Parent — срабатывает тот, кто успеет создать Obj_Dialog первым).
if (keyboard_check_pressed(ord("E")))
{
	create_dialog([
	{
		name: "Дмитрий",
		msg: "Где Мой Голос?! Верни МОЙ ГОЛОС!!!"
	}
	])
}

// Запоминаем координаты ДО движения, чтобы потом понять: сдвинулись мы реально или упёрлись в стену
var _prev_x = x;
var _prev_y = y;

// Физика фейкового прыжка по оси Z
	z_speed -= z_gravity;	// Гравитация каждый кадр уменьшает вертикальную скорость
	z += z_speed;			// Прибавляем скорость к высоте z
	
	if (z < 0)              // Если провалились ниже пола - ставим ровно на пол и гасим скорость
	{ z = 0; z_speed = 0; }

	var _jump = keyboard_check_pressed(vk_space);    // Проверяем нажатие Пробела
	if (_jump and z=0) { z_speed = 1.5; }            // Прыгаем только с земли ([ЗАМЕТКА] лучше писать z == 0)
	if (z > 0) { image_index = 1; }                  // В воздухе жёстко фиксируем кадр анимации 1

// --- Чтение ввода со стрелок (результат всегда -1, 0 или +1) ---
// Если одновременно зажать влево и вправо, они дадут 1 - 1 = 0 (честно гасят друг друга).
hInput = keyboard_check(vk_right) - keyboard_check(vk_left);	// Горизонталь: -1 влево, 0 стоим, +1 вправо
vInput = keyboard_check(vk_down) - keyboard_check(vk_up);		// Вертикаль:   -1 вверх, 0 стоим, +1 вниз

if(hInput != 0 or vInput != 0){
	// point_direction даёт угол (0, 45, 90, 135, 180, 225, 270, 315).
	// lengthdir_x/y раскладывают move_speed по углу, чтобы по диагонали НЕ было ускорения на 41%!
	dir = point_direction(0,0, hInput, vInput);
	moveX = lengthdir_x(move_speed, dir);
	moveY = lengthdir_y(move_speed, dir);
	// Бег при зажатом левом Ctrl: удваиваем скорость
	if keyboard_check(vk_lcontrol){
		moveX *= 2;
		moveY *= 2;
		state = states.run;
	}

// Столкновения (коллизии) раздельно по X и Y
	// Получаем ID тайлмапа на слое "Collision" текущей комнаты (вернётся -1, если слоя нет).
	var _tilemap = layer_tilemap_get_id("Collision");

	// Проверяет массив препятствий
	// Раздельная проверка X и Y позволяет скользить вдоль стены при движении наискось, а не залипать в ней!
	if(!place_meeting(x + moveX, y, [_tilemap, Obj_Block])) x += moveX;
	if(!place_meeting(x, y + moveY, [_tilemap, Obj_Block])) y += moveY;
	
// Обновление состояния для анимации
	if(x == _prev_x and y == _prev_y){
		state = states.stand;				// Ввод был, но упёрлись в стену — стоим
	} else { state = states.walk; }			// [БАГ] Это ВСЕГДА перетирает states.run выше на walk!
	
	
} else { 
	state = states.stand;					// Клавиши не нажаты - стоим
	x = round(x);	// Округляем координаты до целых пикселей
	y = round(y);
}

// Выбор спрайта по текущему состоянию и углу dir
switch(state){
	case states.stand:
		switch(dir){
			case 0:   sprite_index = Spr_P_R_S;	break;		// Стоит вправо
			case 45:  sprite_index = Spr_P_UR_S;break;		// Стоит вверх-вправо
			case 90:  sprite_index = Spr_P_U_S;	break;		// Стоит вверх
			case 135: sprite_index = Spr_P_UL_S;break;		// Стоит вверх-влево
			case 180: sprite_index = Spr_P_L_S;	break;		// Стоит влево
			case 225: sprite_index = Spr_P_DL_S;break;		// Стоит вниз-влево
			case 270: sprite_index = Spr_P_D_S;	break;		// Стоит вниз
			case 315: sprite_index = Spr_P_DR_S;break;		// Стоит вниз-вправо
			}
		break;

	case states.walk:
		switch(dir){
			case 0:   sprite_index = Spr_P_R_W;	break;		// Идёт вправо
			case 45:  sprite_index = Spr_P_UR_W;break;		// Идёт вверх-вправо
			case 90:  sprite_index = Spr_P_U_W;	break;		// Идёт вверх
			case 135: sprite_index = Spr_P_UL_W;break;		// Идёт вверх-влево
			case 180: sprite_index = Spr_P_L_W;	break;		// Идёт влево
			case 225: sprite_index = Spr_P_DL_W;break;		// Идёт вниз-влево
			case 270: sprite_index = Spr_P_D_W;	break;		// Идёт вниз
			case 315: sprite_index = Spr_P_DR_W;break;		// Идёт вниз-вправо
			}
		break;

	case states.run:                                        // [НЕДОСТИЖИМО из-за бага выше] сейчас спрайты те же, что в walk
		switch(dir){
			case 0:   sprite_index = Spr_P_R_W;	break;		// Бежит вправо
			case 45:  sprite_index = Spr_P_UR_W;break;		// Бежит вверх-вправо
			case 90:  sprite_index = Spr_P_U_W;	break;		// Бежит вверх
			case 135: sprite_index = Spr_P_UL_W;break;		// Бежит вверх-влево
			case 180: sprite_index = Spr_P_L_W;	break;		// Бежит влево
			case 225: sprite_index = Spr_P_DL_W;break;		// Бежит вниз-влево
			case 270: sprite_index = Spr_P_D_W;	break;		// Бежит вниз
			case 315: sprite_index = Spr_P_DR_W;break;		// Бежит вниз-вправо
			}
		break;

}
