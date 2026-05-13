/// @description Insert description here
// You can write your code in this editor

// Скорость передвижения игрока
move_speed = 1;
//move_speed = 1.41;

// Начальный кадр анимации спрайта.
// image_index — это номер текущего кадра.
// .6 означает, что анимация начнётся НЕ с первого кадра,
// а с промежуточной позиции (между кадрами).
image_index = .6;
dir = point_direction;

// Перечисление (enum) состояний игрока.
// Используется как удобный способ хранения состояний FSM (state machine).
enum states {
	stand,	//стоит
	walk	//ходит
	//run   //бежит
}

/*
enum dir {
    right,
    up_right,
    up,
    up_left,
    left,
    down_left,
    down,
    down_right
}

state_ = states.stand;
direction_facing_ = dir.down;

sprite_[states.stand, dir.right] = Spr_P_R_S;
sprite_[states.stand, dir.up_right] = Spr_P_UR_S;
sprite_[states.stand, dir.up] = Spr_P_U_S;
sprite_[states.stand, dir.up_left] = Spr_P_UL_S;
sprite_[states.stand, dir.left] = Spr_P_L_S;
sprite_[states.stand, dir.down_left] = Spr_P_DL_S;
sprite_[states.stand, dir.down] = Spr_P_D_S;
sprite_[states.stand, dir.down_right] = Spr_P_DR_S;

sprite_[states.walk, dir.right] = Spr_P_R_W;
sprite_[states.walk, dir.up_right] = Spr_P_UR_W;
sprite_[states.walk, dir.up] = Spr_P_U_W;
sprite_[states.walk, dir.up_left] = Spr_P_UL_W;
sprite_[states.walk, dir.left] = Spr_P_L_W;
sprite_[states.walk, dir.down_left] = Spr_P_DL_W;
sprite_[states.walk, dir.down] = Spr_P_D_W;
sprite_[states.walk, dir.down_right] = Spr_P_DR_W;

hitbox_is_created_ = false;


//Draw
/* Рисует спрайт с расширенными параметрами отображения
draw_sprite(
    sprite_index,   // Индекс спрайта, который будет нарисован (текущий sprite объекта)
    image_index,    // Номер кадра анимации спрайта
    round(x),       // X-координата рисования (округление убирает субпиксельное смещение)
    round(y)        // Y-координата рисования (фиксирует изображение по пиксельной сетке)
);
/*
// Рисует спрайт с расширенными параметрами отображения
draw_sprite_ext(
    sprite_index,   // Индекс спрайта, который будет нарисован (текущий sprite объекта)
    image_index,    // Номер кадра анимации спрайта
    round(x),       // X-координата рисования (округление убирает субпиксельное смещение)
    round(y),       // Y-координата рисования (фиксирует изображение по пиксельной сетке)
    image_xscale,   // Масштаб по горизонтали (1 = нормальный размер, -1 = отражение)
    image_yscale,   // Масштаб по вертикали
    image_angle,    // Угол поворота спрайта в градусах
    image_blend,    // Цветовое смешивание (окрашивание спрайта)
    image_alpha     // Прозрачность (1 = полностью видно, 0 = невидимо)
);
