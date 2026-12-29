/// Рисует игрока со смещением по высоте Z и (в режиме отладки) жёлтый хитбокс.

// Вычитаем z из y, чтобы при прыжке спрайт поднимался вверх
draw_sprite(sprite_index, image_index, x, y - z);

// Проверяет, существует ли объект отладки и включен ли в нём режим, и если да:
if (instance_exists(Obj_Debug) && Obj_Debug.debug_on) {
    // Рисуем жёлтый контур по реальным границам маски столкновений
    draw_rectangle_color(bbox_left, bbox_top, bbox_right, bbox_bottom,
        c_yellow, c_yellow, c_yellow, c_yellow, true);
}
