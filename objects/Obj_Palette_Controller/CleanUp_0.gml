// --- Уборка Памяти При Удалении Объекта или Выходе Из Игры ---
// Возвращаем стандартную автоматическую отрисовку экрана
application_surface_draw_enable(true);

// Удаляем поверхность из памяти видеокарты (чтобы не было утечек памяти)
if (surface_exists(pal_surf)) {
    surface_free(pal_surf);
}

// Удаляем буфер из оперативной памяти
if (buffer_exists(pal_buf)) {
    buffer_delete(pal_buf);
}