/*

// =====================================================================
//  obj_room_exit — дверь / триггер перехода в другую комнату
//  События: Create, Step
//
//  Разместить в комнате. Значения заполняются в Instance Creation Code:
//
//      target_room = rm_hallway;
//      spawn_name  = "from_office";   // имя obj_spawn в целевой комнате
//      need_press  = false;           // true = переход только по Z у двери
// =====================================================================

// ===== CREATE =====
target_room = -1;     // индекс комнаты (задаётся в Creation Code!)
spawn_name  = "";     // точка входа в целевой комнате
need_press  = false;  // false — переход по касанию, true — нужно нажать Z
armed       = true;   // сработает только после того, как игрок ОТОШЁЛ от двери
                      // (иначе можно зациклиться, появившись на самой двери)

// ===== STEP =====
if (target_room == -1 || !room_exists(target_room)) exit;  // не настроено

var _touch = instance_exists(obj_player) && place_meeting(x, y, obj_player);

if (!_touch) {
    armed = true;
    exit;
}

if (armed && !input_locked()) {
    var _go = true;
    if (need_press) {
        _go = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("Z"));
    }
    if (_go) {
        armed = false;
        request_room_change(target_room, spawn_name);
    }
}
