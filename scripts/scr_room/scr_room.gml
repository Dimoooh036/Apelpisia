/*

// =====================================================================
//  ПЕРЕХОДЫ МЕЖДУ КОМНАТАМИ
//
//  request_room_change(rm_hallway, "from_office") —
//    1) блокирует ввод, затемняет экран,
//    2) переключает комнату,
//    3) obj_game на первом кадре новой комнаты ищет obj_spawn с именем
//       "from_office", ставит туда игрока, обнуляет след,
//    4) открывает экран; компаньоны появляются позже, когда игрок
//       пройдёт немного вперёд.
// =====================================================================

function request_room_change(_room, _spawn = "") {
    if (!instance_exists(obj_game)) return;
    if (!room_exists(_room)) {
        show_debug_message("request_room_change: не найдена комната " + string(_room));
        return;
    }
    var _g = instance_find(obj_game, 0);
    if (_g.pending_room == -1 && _g.fade_dir == 0) {
        _g.pending_room = _room;
        _g.pending_spawn = _spawn;
        _g.fade_dir = 1;      // начинаем затемнение
        input_lock();
    }
}

// Найти точку входа obj_spawn в текущей комнате.
// _name == "" — взять первую попавшуюся.
function find_spawn(_name) {
    var _cnt = instance_number(obj_spawn);
    for (var _i = 0; _i < _cnt; _i++) {
        var _s = instance_find(obj_spawn, _i);
        if (_name == "" || _s.spawn_name == _name) return _s;
    }
    return noone;
}
