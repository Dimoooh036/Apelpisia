//Movement - Движение
hInput = keyboard_check(vk_right) - keyboard_check(vk_left);
vInput = keyboard_check(vk_down) - keyboard_check(vk_up);

x = round(x);
y = round(y);

//Collision - Столкновение
//if (place_meeting(x + hInput, y, Obj_Block)){
	//hInput = 0;
//}

if(hInput != 0 or vInput != 0){
	dir = point_direction (0,0, hInput, vInput);	// Определяет угол направления движения
	moveX = lengthdir_x(move_speed, dir);
	moveY = lengthdir_y(move_speed, dir);

//Collision - Столкновение
	move_and_collide(moveX, moveY, Obj_Block);

	state = states.walk;

	} else {
	state = states.stand;
	}

//Это для Практики
if(keyboard_check_pressed(vk_space)){
	Obj_Camera.set_target({x: random(room_width), y: random(room_height)});
	}

//Это для Практики
if(keyboard_check_released(vk_space)){
	Obj_Camera.set_target(id);
	Obj_Camera.snap_to_target();
	}

//Это для Практики
if(keyboard_check_pressed(ord("S"))){
	Obj_Camera.shake.start(270, 10, .25, .1);
	}

switch(state){
	case states.stand:
//Set Sprite - Установка Спрайта
		switch(dir){
			case 0: sprite_index = Spr_P_R_S; break;
			case 45: sprite_index = Spr_P_UR_S; break;
			case 90: sprite_index = Spr_P_U_S; break;
			case 135: sprite_index = Spr_P_UL_S; break;
			case 180: sprite_index = Spr_P_L_S; break;
			case 225: sprite_index = Spr_P_DL_S; break;
			case 270: sprite_index = Spr_P_D_S; break;
			case 315: sprite_index = Spr_P_DR_S; break;
			}
		break;

	case states.walk:
//Set Sprite - Установка Спрайта
		switch(dir){
			case 0: sprite_index = Spr_P_R_W; break;
			case 45: sprite_index = Spr_P_UR_W; break;
			case 90: sprite_index = Spr_P_U_W; break;
			case 135: sprite_index = Spr_P_UL_W; break;
			case 180: sprite_index = Spr_P_L_W; break;
			case 225: sprite_index = Spr_P_DL_W; break;
			case 270: sprite_index = Spr_P_D_W; break;
			case 315: sprite_index = Spr_P_DR_W; break;
			}
		break;

	}
