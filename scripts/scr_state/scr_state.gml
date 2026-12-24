/*

// =====================================================================
//  ГЛОБАЛЬНОЕ СОСТОЯНИЕ: блокировка ввода, флаги мира, направление взгляда
// =====================================================================

// ---- Блокировка управления (диалоги, переходы) ----
// Счётчик, а не просто true/false: одновременно может быть и диалог,
// и переход — разблокировка случится только когда оба закончатся.

function input_lock() {
    if (!variable_global_exists("input_locks")) global.input_locks = 0;
    global.input_locks++;
}

function input_unlock() {
    if (!variable_global_exists("input_locks")) global.input_locks = 0;
    global.input_locks = max(0, global.input_locks - 1);
}

function input_locked() {
    return variable_global_exists("input_locks") && global.input_locks > 0;
}

// ---- Флаги мира: «изменения локаций」 ----
// Флаги переживают смену комнат (они global), поэтому комната после
// события выглядит иначе, чем в первый раз.

function flag_set(_name, _value) {
    if (!variable_global_exists("world_flags")) global.world_flags = {};
    global.world_flags[$ _name] = _value;
}

function flag_get(_name, _default = undefined) {
    if (!variable_global_exists("world_flags")) return _default;
    if (variable_struct_exists(global.world_flags, _name)) {
        return global.world_flags[$ _name];
    }
    return _default;
}

// ---- Направление взгляда / смена спрайта ----
// _obj должен иметь переменные:
//   sprite_base — база имени спрайта, например "spr_player"
//   face        — текущее направление: "down" / "up" / "left" / "right"
// Требуемые спрайты: <sprite_base>_down, _up, _left, _right
function apply_facing(_obj, _face) {
    var _changed = (_obj.face != _face);
    _obj.face = _face;
    var _s = asset_get_index(_obj.sprite_base + "_" + _face);
    if (_s != -1 && sprite_exists(_s)) {
        if (_changed || _obj.sprite_index != _s) _obj.sprite_index = _s;
    }
}

// ---- Анимация ходьбы: кадр меняется через каждые _cycle пикселей пути ----
// _dist > 0 — шагаем, иначе — стоим (кадр 0).
function animate_walk(_obj, _dist, _cycle) {
    if (_dist > 0.01) {
        _obj.walk += _dist;
        var _frames = 1;
        if (_obj.sprite_index != -1) _frames = sprite_get_number(_obj.sprite_index);
        _obj.image_index = floor(_obj.walk / max(1, _cycle)) % max(1, _frames);
        return true;
    }
    _obj.walk = 0;
    _obj.image_index = 0;
    return false;
}
