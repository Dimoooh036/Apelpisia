/*

// =====================================================================
//  obj_dialogue — окно текста
//  События: Create, Step, Draw GUI
//
//  Обычно его не нужно создавать вручную — его порождает say().
// =====================================================================

// ===== CREATE =====
persistent = true;
depth  = -9000;      // ниже оверлея перехода (obj_game: -10000)
queue  = [];         // страницы: [{name, text, wrapped}, ...]
page   = 0;
shown  = 0;          // сколько символов уже показано
cps    = 55;         // символов в секунду (скорость печати)
fnt    = -1;         // id шрифта или -1 (стандартный)
box_pad = 18;
name_h  = 26;

// ===== STEP =====
var _dt = delta_time / 1000000;
if (array_length(queue) == 0) { instance_destroy(); exit; }

var _p = queue[page];

// перенос по ширине — один раз на страницу, до первого Draw
if (!variable_struct_exists(_p, "wrapped")) {
    draw_set_font(fnt);
    _p.wrapped = text_wrap(_p.text, display_get_gui_width() - 24 - 2 * box_pad);
}

var _len = string_length(_p.wrapped);
shown = min(_len, shown + cps * _dt);     // «печать» текста

var _next = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("Z"));
var _skip = keyboard_check_pressed(vk_shift) || keyboard_check_pressed(ord("X"));

if (_next) {
    if (shown < _len) {
        shown = _len;                      // Z в середине — показать сразу
    } else {
        page++;
        if (page >= array_length(queue)) { // все страницы прочитаны — закрываемся
            input_unlock();
            instance_destroy();
            exit;
        }
        shown = 0;
    }
} else if (_skip) {                        // X/Shift — пропустить всё
    input_unlock();
    instance_destroy();
    exit;
}

// ===== DRAW GUI =====
if (array_length(queue) == 0) exit;
var _pg = queue[page];
if (!variable_struct_exists(_pg, "wrapped")) exit;   // перенос посчитается на след. кадре

draw_set_font(fnt);
var _w = display_get_gui_width();
var _h = display_get_gui_height();
var _bw = _w - 24;
var _bh = 128;
var _bx = 12;
var _by = _h - _bh - 16;

draw_set_halign(fa_left);
draw_set_valign(fa_top);

// подложка
draw_set_alpha(0.85);
draw_set_color(c_black);
draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

var _tx = _bx + box_pad;
var _ty = _by + 14;

// имя говорящего
if (_pg.name != "") {
    draw_set_color(c_aqua);
    draw_text(_tx, _ty, _pg.name);
    _ty += name_h;
}

// текст, раскрытый по символам
draw_set_color(c_white);
var _txt = string_copy(_pg.wrapped, 1, floor(shown));
draw_text_ext(_tx, _ty, _txt, -1, _bw - 2 * box_pad);

// стрелка «далее»
if (shown >= string_length(_pg.wrapped)) {
    if ((current_time mod 700) < 450) {
        var _ax = _bx + _bw - 30;
        var _ay = _by + _bh - 18;
        draw_set_color(c_white);
        draw_triangle(_ax, _ay, _ax + 14, _ay, _ax + 7, _ay + 9, false);
    }
}

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
