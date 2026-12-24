/*

// =====================================================================
//  obj_player — игрок (persistent, ставится в ПЕРВУЮ комнату)
//  События: Create, Step
//
//  ВАЖНО: объект должен иметь спрайт-маску для коллизий со стенами.
// =====================================================================

// ===== CREATE =====
if (instance_number(obj_player) > 1) { instance_destroy(); exit; }
persistent = true;

spd        = 2.6;      // пикселей за кадр
move_4dir  = false;    // true  — только 4 направления (как в старых фанатских)
                         // false — свободное движение по диагонали
walk_cycle = 12;       // пикселей пути на один кадр анимации
sprite_base = "spr_player";
face  = "down";
walk  = 0;
apply_facing(id, "down");

// ===== STEP =====
var _mx = 0;
var _my = 0;

// input_locked() — на время диалогов и переходов управление выключено
if (!input_locked()) {
    _mx = keyboard_check(vk_right) - keyboard_check(vk_left);
    _my = keyboard_check(vk_down)  - keyboard_check(vk_up);
    // WASD при желании: keyboard_check(ord("D")) - keyboard_check(ord("A")) и т.д.
}

if (_mx != 0 && _my != 0) {
    if (move_4dir) _my = 0;                     // приоритет горизонтали
    else { _mx *= 0.7071; _my *= 0.7071; }      // диагональ без ускорения
}

var _ox = x;
var _oy = y;

// коллизия по осям — по X и Y отдельно, чтобы скользить вдоль стен
x += _mx * spd;
if (place_meeting(x, y, obj_solid)) x = _ox;
y += _my * spd;
if (place_meeting(x, y, obj_solid)) y = _oy;

var _moved = point_distance(_ox, _oy, x, y);

// направление взгляда по движению
if (_mx != 0 || _my != 0) {
    if (abs(_mx) >= abs(_my)) apply_facing(id, (_mx > 0) ? "right" : "left");
    else                      apply_facing(id, (_my > 0) ? "down"  : "up");
}

animate_walk(id, _moved, walk_cycle);

// >>> записываем путь — по нему пойдут компаньоны («паровозик»)
if (_moved > 0) {
    var _g = instance_find(obj_game, 0);
    if (_g != noone) trail_push(_g.trail, x, y);
}

// сортировка по глубине: кто ниже на экране — тот ближе к зрителю
depth = -y;
