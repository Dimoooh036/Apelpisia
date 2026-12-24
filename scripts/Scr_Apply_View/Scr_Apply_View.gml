/// Применяет настройки вида. Размер камеры задаётся ТОЛЬКО здесь.
function Scr_Apply_View() {
    view_enabled   = true;          // включаем вид (рум мог его выключить)
    view_visible[0] = true;         // и показываем его

    camera_set_view_size(VIEW, BASE_W, BASE_H);   // вид = 384x288 (из макросов)
    camera_set_view_target(VIEW, noone);          // камера сама НЕ следит — следим мы сами

    // Порт = куда вид рисуется в application_surface (0,0 = весь экран окна)
    view_set_xport(0, 0);
    view_set_yport(0, 0);
    view_set_wport(0, surface_get_width(APP_SURF));
    view_set_hport(0, surface_get_height(APP_SURF));
}