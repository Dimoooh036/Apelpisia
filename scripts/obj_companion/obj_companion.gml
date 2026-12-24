/*

// =====================================================================
//  obj_companion — компаньон «паровозика»
//  События: Create, Step
//
//  НЕ размещай в комнатах вручную! Эти экземпляры создаёт obj_game
//  сам из списка party_def при входе в любую комнату.
// =====================================================================

// ===== CREATE =====
persistent = true;

sprite_base = "spr_companion";  // заменяется на party_def[i] при спавне
face        = "down";
follow_dist = 34;               // отстоит от игрока по пути на N пикселей
appear_at   = 30;               // становится видимым после N пройденных px
vis_alpha   = 0;                // текущая прозрачность (0..1)
walk        = 0;
walk_cycle  = 12;

// ===== STEP =====
var _dt = delta_time / 1000000;

var _g = instance_find(obj_game, 0);
if (_g == noone) { visible = true; image_alpha = 1; exit; }

var _t = _g.trail;

// --- плавное появление после перехода ---
// Пока игрок не прошёл appear_at пикселей — компаньон невидим.
// Поэтому сначала в новую комнату заходит только игрок.
if (_t.total >= appear_at) vis_alpha = min(1, vis_alpha + 4 * _dt);
else                       vis_alpha = 0;
visible     = (vis_alpha > 0);
image_alpha = vis_alpha;

// --- идём ровно по следу игрока ---
var _tgt = trail_point_behind(_t, follow_dist);
var _dx  = _tgt.x - x;
var _dy  = _tgt.y - y;
var _d   = sqrt(_dx * _dx + _dy * _dy);

if (_d > 0.3) {
    // направление взгляда по смещению
    if (abs(_dx) >= abs(_dy)) apply_facing(id, (_dx > 0) ? "right" : "left");
    else                      apply_facing(id, (_dy > 0) ? "down"  : "up");

    x = _tgt.x;               // точное попадание в след = ходьба «по пятам»
    y = _tgt.y;
    animate_walk(id, _d, walk_cycle);
} else {
    animate_walk(id, 0, walk_cycle);   // игрок стоит — компаньон стоит
}

depth = -y;
