/*

// =====================================================================
//  obj_game — главный контроллер (persistent, ставится в ПЕРВУЮ комнату)
//  События: Create, Step, Draw GUI
// =====================================================================

// ===== CREATE =====
if (instance_number(obj_game) > 1) { instance_destroy(); exit; }
persistent = true;
depth = -10000;                     // Draw GUI поверх всего остального

if (!variable_global_exists("world_flags")) global.world_flags = {};
if (!variable_global_exists("input_locks"))  global.input_locks = 0;

global.transition_style = "fade";    // "fade" | "wipe" | "flash"

// display_set_gui_size(640, 360);   // раскомментируй для пиксель-арта

follow_spacing = 34;                 // дистанция между участниками «паровозика»
party_def = [                        // КТО идёт в компаньонах (имена спрайтов)
    "spr_companion_1",
    "spr_companion_2",
];
party = [];                          // id созданных экземпляров — заполняется сам

trail = trail_create(1200, 3);       // путь игрока: макс.длина, шаг записи

last_room = -1;                      // -1 => on_room_enter() сработает на 1-м кадре
pending_room = -1;                   // куда переключаемся (-1 = не ждём)
pending_spawn = "";                  // имя точки входа в целевой комнате

fade = 0;                            // 0 = комнату видно, 1 = закрыто
fade_dir = 0;                        // 0 = покой, 1 = закрываемся, -1 = открываемся
fade_speed = 2.2;                    // ~0.45 с на каждую фазу

// ---------------------------------------------------------------------
//  Перенос игрока и компаньонов в новую комнату.
//  Вызывается из Step, когда GameMaker сменил room.
// ---------------------------------------------------------------------
on_room_enter = function() {
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone) return;

    // 1) Точка входа (если подходящего spawn нет — остаёмся где стоим)
    var _sp = find_spawn(pending_spawn);
    var _px = (_sp != noone) ? _sp.x : _pl.x;
    var _py = (_sp != noone) ? _sp.y : _pl.y;

    _pl.x = _px;
    _pl.y = _py;
    _pl.walk = 0;
    apply_facing(_pl, "down");

    // 2) Новый след начинается у порога — компаньоны будут входить вдоль него
    trail_reset(trail, _px, _py);

    // 3) Компаньоны: снимаем лишних (если party_def уменьшили)...
    var _need = array_length(party_def);
    var _i = array_length(party) - 1;
    while (_i >= _need) {
        if (instance_exists(party[_i])) instance_destroy(party[_i]);
        array_delete(party, _i, 1);
        _i--;
    }

    // 4) ...и расставляем нужных у двери: невидимы, пока игрок не пройдёт
    for (var _j = 0; _j < _need; _j++) {
        var _c = (_j < array_length(party)) ? party[_j] : noone;
        if (_c == noone || !instance_exists(_c)) {
            _c = instance_create_layer(_px, _py, layer, obj_companion);
            _c.sprite_base = party_def[_j];
            party[_j] = _c;
        }
        _c.x = _px;
        _c.y = _py;
        _c.follow_dist = (_j + 1) * follow_spacing;  // отстаёт ровно на столько
        _c.appear_at   = 10 + _j * 20;               // виден после N пройденных px
        _c.vis_alpha   = 0;
        _c.visible     = false;
        _c.walk        = 0;
        apply_facing(_c, "down");
    }

    pending_spawn = "";
};

// ===== STEP =====
var _dt = delta_time / 1000000;

// новая комната? — запускаем сценарий входа
if (room != last_room) {
    last_room = room;
    on_room_enter();
}

// затемнение / открытие
if (fade_dir == 1) {
    fade = min(1, fade + fade_speed * _dt);
    if (fade >= 1) {
        if (pending_room != -1) {
            var _r = pending_room;
            pending_room = -1;
            room_goto(_r);          // комната сменится в конце текущего кадра
        }
        fade_dir = -1;
    }
} else if (fade_dir == -1) {
    fade = max(0, fade - fade_speed * _dt);
    if (fade <= 0) {
        fade_dir = 0;
        input_unlock();             // управление возвращается
    }
}

// ===== DRAW GUI =====
// (GUI-слой не зависит от камеры — оверлей всегда покрывает экран целиком)
if (fade <= 0) exit;
var _w = display_get_gui_width();
var _h = display_get_gui_height();
draw_set_alpha(1);

switch (global.transition_style) {
    case "wipe":   // полоса от центра к краям и обратно
        draw_set_color(c_black);
        draw_rectangle((_w - _w * fade) * 0.5, 0, (_w + _w * fade) * 0.5, _h, false);
        break;

    case "flash":  // вспышка белым
        draw_set_alpha(fade);
        draw_set_color(c_white);
        draw_rectangle(0, 0, _w, _h, false);
        break;

    default:       // классическое затухание в чёрное
        draw_set_alpha(fade);
        draw_set_color(c_black);
        draw_rectangle(0, 0, _w, _h, false);
        break;
}

draw_set_alpha(1);
draw_set_color(c_white);
