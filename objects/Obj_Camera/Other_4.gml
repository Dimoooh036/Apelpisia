// Рум только что загрузился и применил СВОИ настройки вида.
// Мы переприменяем свои — поэтому новые румы настраивать не нужно.
Scr_Apply_View();

// Мгновенно встаём на цель (иначе первый кадр камера будет в углу,
// а к игроку плавно поедет оттуда)
if (instance_exists(target)) {
    var _max_x = max(0, room_width  - BASE_W);
    var _max_y = max(0, room_height - BASE_H);

    x = clamp(target.x - BASE_W / 2, 0, _max_x);
    y = clamp(target.y - BASE_H / 2, 0, _max_y);
    x = round(x);
    y = round(y);

    camera_set_view_pos(VIEW, x, y);
}