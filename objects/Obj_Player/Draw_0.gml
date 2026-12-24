draw_sprite(sprite_index, image_index, x, y - z);

if (draw_rect) { // Видимая Маска Столкновений
draw_rectangle_color(bbox_left, bbox_top, bbox_right, bbox_bottom,
	c_yellow, c_yellow, c_yellow, c_yellow, true);
}
