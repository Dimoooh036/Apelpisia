if (instance_exists(Obj_Dialog)) exit;

if (keyboard_check_pressed(ord("E")))
{
	create_dialog([
	{
		name: "Дмитрий",
		msg: "Где Мой Голос?! Верни МОЙ ГОЛОС!!!"
	}
	])
}

// Видимость Маскок Столкновений (вкл/выкл)
if (keyboard_check_pressed(vk_f2)) { draw_rect = !draw_rect; }

var _prev_x = x;	// позиция до попытки движения
var _prev_y = y;

	z_speed -= z_gravity;	// Применяем «гравитацию» к скорости падения
	z += z_speed;			// Увеличиваем значение z на величину скорости
	
	if (z < 0) // Проверяем, достигнут ли «пол»
	{ z = 0; z_speed = 0; }

	var _jump = keyboard_check_pressed(vk_space);
	if (_jump and z=0) { z_speed = 1.5; }
	if (z > 0) { image_index = 1; }

//Movement - Движение
hInput = keyboard_check(vk_right) - keyboard_check(vk_left);	// Получает ввод по горизонтали (-1, 0 или 1)
vInput = keyboard_check(vk_down) - keyboard_check(vk_up);		// Получает ввод по вертикали (-1, 0 или 1)

if(hInput != 0 or vInput != 0){
	dir = point_direction(0,0, hInput, vInput);	// Определяет угол направления движения
	moveX = lengthdir_x(move_speed, dir);
	moveY = lengthdir_y(move_speed, dir);
	if keyboard_check(vk_lcontrol){
		moveX *= 2;
		moveY *= 2;
		state = states.run;
	}

//Collision - Столкновение
	var _tilemap = layer_tilemap_get_id("Collision");

	if(!place_meeting(x + moveX, y, [_tilemap, Obj_Block])) x += moveX;
	if(!place_meeting(x, y + moveY, [_tilemap, Obj_Block])) y += moveY;
	
//Анимация
	if(x == _prev_x and y == _prev_y){
		state = states.stand;						// Упёрлись - стоим
	} else { state = states.walk; }	
	// Идём
	
	
} else { 
	state = states.stand;	// Нет ввода - стоим
	x = round(x);	// Округляет координату X до целого пикселя
	y = round(y);	// Округляет координату Y до целого пикселя
}

//...

switch(state){
	case states.stand:
//Set Sprite - Установка Спрайта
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
//Set Sprite - Установка Спрайта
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

	case states.run:
//Set Sprite - Установка Спрайта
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