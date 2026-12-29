/// @description Clean Up — освобождаем память и возвращаем стандартную отрисовку.
// Срабатывает при удалении объекта, выходе из комнаты (объект НЕ persistent!) и закрытии игры.

// ОБЯЗАТЕЛЬНО возвращаем стандартный автовывод application_surface,
// иначе при переходе в комнату без Obj_Palette_Controller (например, по F5 в меню) экран будет чёрным!
application_surface_draw_enable(true);

// Освобождаем поверхность в памяти видеокарты (GPU), чтобы не было утечек памяти
if (surface_exists(pal_surf)) {
    surface_free(pal_surf);
}

// Освобождаем буфер в оперативной памяти (RAM)
if (buffer_exists(pal_buf)) {
    buffer_delete(pal_buf);
}
