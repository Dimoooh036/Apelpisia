// ===== МАКРОСЫ РАЗМЕРОВ ОКНА, ПОВЕРХНОСТИ, КАМЕРЫ И GUI =====
// #macro — это не переменная, а текстовая подстановка ДО запуска игры:
// везде, где написано BASE_W, GameMaker просто подставит 360.
// Удобно, чтобы не писать длинные функции по десять раз и менять размер в одном месте.

// --- Базовое (виртуальное) разрешение игры (соотношение 4:3) ---
#macro BASE_W 360                          // Ширина игрового вида в пикселях мира
#macro BASE_H 270                          // Высота игрового вида в пикселях мира
#macro BASE_ASPECT (BASE_W / BASE_H)       // Пропорция сторон базового кадра (4 / 3 ≈ 1.333)

// --- Физический монитор ---
#macro DISP_W display_get_width()          // Ширина экрана монитора в пикселях
#macro DISP_H display_get_height()         // Высота экрана монитора в пикселях

// --- Окно игры на рабочем столе ---
#macro WIN_W window_get_width()            // Текущая ширина окна игры в пикселях
#macro WIN_H window_get_height()           // Текущая высота окна игры в пикселях
#macro WIN_GET_FULL window_get_fullscreen() // true — игра в полноэкранном режиме, false — в окне

// --- Главная поверхность кадра (application_surface) ---
// Сюда GameMaker сначала рисует весь игровой мир (события Draw),
// и только потом выводит эту «готовую картинку» на экран.
#macro APP_SURF application_surface                  // Короткое имя для главной поверхности рендера
#macro APP_W surface_get_width(APP_SURF)             // Ширина этой поверхности в пикселях
#macro APP_H surface_get_height(APP_SURF)            // Высота этой поверхности в пикселях
#macro APP_ASPECT (APP_W / APP_H)                    // Пропорция сторон поверхности

// --- Камера / вид комнаты (view_camera[0]) ---
// VIEW — основная (нулевая) камера, через которую мы смотрим на комнату.
#macro VIEW view_camera[0]                           // Ссылка на камеру №0
#macro VIEW_X camera_get_view_x(VIEW)                // X левого края видимой области в мире
#macro VIEW_Y camera_get_view_y(VIEW)                // Y верхнего края видимой области в мире
#macro VIEW_W camera_get_view_width(VIEW)            // Ширина видимой области в мире
#macro VIEW_H camera_get_view_height(VIEW)           // Высота видимой области в мире
#macro VIEW_R (VIEW_X + VIEW_W)                      // X правого края камеры (Left + Width)
#macro VIEW_B (VIEW_Y + VIEW_H)                      // Y нижнего края камеры (Top + Height)
#macro VIEW_CENTER_X (VIEW_X + VIEW_W/2)             // X центра камеры в мире
#macro VIEW_CENTER_Y (VIEW_Y + VIEW_H/2)             // Y центра камеры в мире
#macro VIEW_ASPECT (VIEW_W / VIEW_H)                 // Пропорция сторон области камеры

// --- Слой интерфейса (Draw GUI) ---
// Отдельные координаты экрана: не зависят от того, куда уехала камера.
#macro GUI_W display_get_gui_width()                 // Ширина GUI-слоя
#macro GUI_H display_get_gui_height()                // Высота GUI-слоя
#macro GUI_ASPECT (GUI_W / GUI_H)                    // Пропорция сторон GUI-слоя
