draw_set_font(Font_Main);

// Название: 360 = во всю ширину комнаты, origin top-left → x = 0
draw_sprite(Spr_Haswanie_Play, 0, 0, 12);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

for (var _i = 0; _i < array_length(items); _i++) {
    var _x = btn_x0 + _i * btn_gap;

    // выбранная — ярко-белая, остальные приглушены
    var _col = (_i == sel) ? c_white : c_gray;
    draw_sprite_ext(Spr_Knopka, 0, _x, btn_y, 1, 1, 0, _col, 1);

    // круг белый → текст тёмный
    draw_set_color(c_black);
    draw_text(_x + btn_w / 2, btn_y + btn_h / 2, items[_i]);
}

// вернуть состояние по умолчанию — чтобы не протекло в другие события
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);