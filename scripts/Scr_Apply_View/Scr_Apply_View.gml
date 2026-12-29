/// @description Принудительно включает view[0] и задаёт размер камеры (BASE_W x BASE_H) и порта.
/// Вызывается из Obj_Camera в Create, Room Start и после смены размера окна (F3/F4),
/// чтобы не настраивать камеру вручную в каждой комнате — новая комната перебивается этим кодом.
function Scr_Apply_View() {
    view_enabled   = true;          // Включаем систему видов/камер в комнате (вдруг в редакторе выключена)
    view_visible[0] = true;         // Делаем активным именно нулевой вид (view[0])

    // Размер видимого куска мира = BASE_W x BASE_H (сейчас 360x270 из scrViewMacros)
    camera_set_view_size(VIEW, BASE_W, BASE_H);
    // noone — отключаем встроенное автоследование камеры за объектом:
    // её координаты вручную двигает Obj_Camera в событии End Step (Step_2)
    camera_set_view_target(VIEW, noone);

    // Порт (viewport) — это прямоугольник внутри application_surface, куда выводится картинка камеры.
    view_set_xport(0, 0);                              // Левый край порта = 0
    view_set_yport(0, 0);                              // Верхний край порта = 0
    view_set_wport(0, surface_get_width(APP_SURF));    // Ширина порта = вся ширина application_surface
    view_set_hport(0, surface_get_height(APP_SURF));   // Высота порта = вся высота application_surface
}
