/*

// =====================================================================
//  СЛЕД ("паровозик")
//
//  Игрок каждый кадр записывает свой путь в массив точек. Компаньоны
//  не придумывают свой маршрут — они берут точку на ЭТОМ ЖЕ пути,
//  отстоящую от игрока на follow_dist пикселей. Получается ходьба
//  строго по пятам, включая все развороты и петли.
//
//  Побочный бонус: компаньоны не цепляются за стены, потому что идут
//  ровно по той траектории, которую игрок уже прошёл (она свободна).
// =====================================================================

function trail_create(_max_len = 1200, _spacing = 3) {
    return {
        pts: [],          // [{x, y, len}, ...] len — длина пути от начала
        total: 0,         // общая длина записанного пути
        max_len: _max_len,// сколько хранить (не меньше максимального follow_dist!)
        spacing: _spacing // минимальный шаг записи в пикселях (отсекает дрожание)
    };
}

function trail_reset(_t, _x, _y) {
    _t.pts = [{ x: _x, y: _y, len: 0 }];
    _t.total = 0;
}

function trail_push(_t, _x, _y) {
    var _n = array_length(_t.pts);
    if (_n == 0) { trail_reset(_t, _x, _y); return; }

    var _last = _t.pts[_n - 1];
    var _d = point_distance(_last.x, _last.y, _x, _y);
    if (_d < _t.spacing) return;   // слишком мало — не записываем

    _t.total += _d;
    array_push(_t.pts, { x: _x, y: _y, len: _t.total });

    // отрезаем самый старый хвост, чтобы массив не рос бесконечно
    var _min = _t.total - _t.max_len;
    while (array_length(_t.pts) > 2 && _t.pts[0].len < _min) {
        array_delete(_t.pts, 0, 1);
    }
}

// Точка на пути на расстоянии _arc от НАЧАЛА следа (с интерполяцией
// между соседними записанными точками — поэтому движение плавное).
function trail_point_at(_t, _arc) {
    var _n = array_length(_t.pts);
    if (_n == 0) return { x: 0, y: 0 };

    _arc = clamp(_arc, 0, _t.total);
    if (_arc <= _t.pts[0].len) return { x: _t.pts[0].x, y: _t.pts[0].y };

    var _end = _t.pts[_n - 1];
    if (_arc >= _end.len) return { x: _end.x, y: _end.y };

    for (var _i = 0; _i < _n - 1; _i++) {
        var _a = _t.pts[_i];
        var _b = _t.pts[_i + 1];
        if (_arc >= _a.len && _arc <= _b.len) {
            var _span = _b.len - _a.len;
            var _f = (_span <= 0) ? 0 : (_arc - _a.len) / _span;
            return { x: lerp(_a.x, _b.x, _f), y: lerp(_a.y, _b.y, _f) };
        }
    }
    return { x: _end.x, y: _end.y };
}

// Точка, отстоящая от ГОЛОВЫ следа (от игрока) на _offset пикселей.
// Если игрок прошёл меньше, чем _offset — возвращается начало следа
// (дверь), т.е. компаньон ждёт на пороге.
function trail_point_behind(_t, _offset) {
    return trail_point_at(_t, _t.total - _offset);
}
