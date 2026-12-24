/// @description Insert description here
// You can write your code in this editor

// Z Глубина
z = 0;
z_speed = 0;
z_gravity = .1;

move_speed = 0.8;		// Скорость передвижения объекта

image_index = .6;		// Начальный кадр анимации
dir = point_direction;	// Переменная для хранения направления движения

draw_rect = true;		// Видимая Маска Столкновений

// Перечисление (enum) состояний игрока.
// Используется как удобный способ хранения состояний FSM (state machine).
enum states {
	stand,	//стоит
	walk,	//ходит
	run     //бежит
}
