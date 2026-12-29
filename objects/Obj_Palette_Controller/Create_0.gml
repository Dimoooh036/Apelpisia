/// @description Create — отключает авторендер, хранит палитру из 64 цветов и готовит таблицу для шейдера.
// Как это работает: собираем картинку-таблицу 64x2 пикселя (pal_surf):
//   - строка 0: исходные RGB-цвета (для поиска совпадения)
//   - строка 1: итоговые цвета (серые, цветные или смешанные по массиву state[])
// Затем в Post-Draw (Draw_77) рисуем весь кадр через шейдер Shd_Palette_Swap с этой таблицей.

// --- Отключение стандартной отрисовки ---
// Запрещаем GameMaker самому выводить application_surface на экран,
// потому что мы нарисуем её вручную в Draw_77 через шейдер.
// (В CleanUp_0 обязательно возвращаем true, иначе после удаления объекта экран станет чёрным!)
application_surface_draw_enable(false);

// --- Основные настройки ---
// Максимальное количество цветов в таблице (8x8 = 64).
// ДОЛЖНО совпадать с const int PAL_SIZE внутри Shd_Palette_Swap.fsh!
pal_size = 64;

// Получаем «адрес» (индекс семплера) входа u_pal внутри шейдера, чтобы привязать к нему pal_surf
u_pal    = shader_get_sampler_index(Shd_Palette_Swap, "u_pal");

// --- Список цветов палитры (ровно 64 цвета) ---
// Формат #RRGGBB в GML автоматически переводится во внутренний BGR,
// поэтому color_get_red/green/blue ниже возвращают правильные каналы R, G, B.
palette = [
    #000000, #15191f, #241415, #3c171d,
	#101024, #301c27, #1a3028, #2f2838,
	#5c2527, #6d233b, #6f3f31, #234e2e,
	#3c692e, #251c47, #2c3366, #5c2f65,
	#4b346b, #32454f, #20574c, #144b60,
	#277e60, #404040, #5a6959, #567b79,
	#7b6d67, #9c1e33, #bd1a2b, #c2633e,
	#9f3971, #c83a4d, #b97c5b, #6c9e49,
	#cf8f3c, #dcb54b, #c9887d, #9ad15c,
	#ced54f, #e7dc41, #3f6c99, #4a569a,
	#666886, #7153b5, #8757a4, #b562a7,
	#e153a6, #50ba81, #4d95a8, #66c0b7,
	#808080, #9c9fb3, #e2b497, #eed880,
	#bf80e1, #ca89cd, #b0e7ce, #ade2e4,
	#c0c0c0, #eed5c3, #f0f4c1, #ddd8eb,
	#eec1e5, #d0e4ec, #f4f1e3, #ffffff
];

// --- Состояние каждого из 64 цветов ---
// 0.0 = полностью чёрно-белый, 1.0 = оригинальный цвет, 0.5 = полуцвет (для плавных переходов).
state = array_create(pal_size, 0.0);

// --- Метод быстрого задания маски строкой из "0" и "1" ---
// Пример: set_mask("100100") включит цвета с ID 0 и 3, а ID 1, 2, 4, 5 сделает ч/б.
set_mask = function(_mask_str) {
    // Берём меньшую из длин, чтобы не выйти за пределы строки или массива palette
    var _len = min(string_length(_mask_str), array_length(palette));

    for (var i = 0; i < _len; i++) {
        // В GML символы в string_char_at нумеруются с 1, а массивы с 0 — поэтому i + 1
        state[i] = (string_char_at(_mask_str, i + 1) == "1") ? 1.0 : 0.0;
    }

    dirty = true;	// Сигнал для Draw_77: таблицу пора пересобрать
};

// --- Буфер в ОЗУ (RAM) и поверхность в видеопамяти (GPU) ---
// buffer_fixed — фиксированный размер; alignment = 1 — пишем байты плотно без пропусков.
// Размер: 64 пикселя * 2 строки * 4 байта (R, G, B, A) = 512 байт.
pal_buf = buffer_create(pal_size * 2 * 4, buffer_fixed, 1);

// Поверхность (картинка на видеокарте). -1 = пока не создана (создастся в rebuild_palette).
pal_surf = -1;

// Флаг «данные устарели»: true — пересобрать таблицу перед выводом кадра; false — уже актуальна.
dirty = true;

// --- Текущий ряд по 8 цветов для теста клавишами 1..8 (меняется клавишей ё / `) ---
// 0 = ID 0..7, 1 = ID 8..15, ..., 7 = ID 56..63
test_row = 0;

// --- Метод пересборки таблицы палитры ---
// Заполняет оба ряда пикселей в pal_buf (RAM) и одним вызовом копирует их в pal_surf (GPU).
rebuild_palette = function() {
    // Если поверхность ещё не создана или пропала (Alt+Tab, смена разрешения) — создаём заново
    if (!surface_exists(pal_surf)) {
        pal_surf = surface_create(pal_size, 2);
    }

    var _count = min(array_length(palette), pal_size);

    // Ставим курсор записи буфера в самый первый байт (позиция 0)
    buffer_seek(pal_buf, buffer_seek_start, 0);

    // === Строка 0: исходные (эталонные) цвета ===
    for (var i = 0; i < pal_size; i++) {
        if (i < _count) {
            var _c = palette[i];
            buffer_write(pal_buf, buffer_u8, color_get_red(_c));     // R (0..255, без знака)
            buffer_write(pal_buf, buffer_u8, color_get_green(_c));   // G (0..255)
            buffer_write(pal_buf, buffer_u8, color_get_blue(_c));    // B (0..255)
            buffer_write(pal_buf, buffer_u8, 255);                   // A = 255 (слот занят)
        } else {
            // Пустой слот: A = 0 подскажет шейдеру пропустить эту ячейку
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
        }
    }

    // === Строка 1: итоговые цвета (подмена с учётом state[i]) ===
    for (var i = 0; i < pal_size; i++) {
        if (i < _count) {
            var _c = palette[i];
            var _r = color_get_red(_c);
            var _g = color_get_green(_c);
            var _b = color_get_blue(_c);

            // Яркость серого оттенка (те же веса восприятия глаза, что и в шейдере)
            var _gray = _r * 0.299 + _g * 0.587 + _b * 0.114;

            // Зажимаем state[i] строго в [0.0 .. 1.0], чтобы lerp не ушёл за границы цвета
            var _t = clamp(state[i], 0.0, 1.0);

            // lerp смешивает серый (_t = 0) с оригиналом (_t = 1); round округляет до целого байта (0..255)
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _r, _t)));
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _g, _t)));
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _b, _t)));
            buffer_write(pal_buf, buffer_u8, 255);
        } else {
            // Пустой слот
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
        }
    }

    // Копируем 512 байт из оперативной памяти (pal_buf) в текстуру видеокарты (pal_surf) со смещением 0
    buffer_set_surface(pal_buf, pal_surf, 0);

    // Таблица свежая — больше не пересобираем, пока кто-нибудь снова не выставит dirty = true
    dirty = false;
};

// --- Стартовая маска ---
// Включаем цвета ID 0 (#000000) и ID 3 (#3c171d); все остальные (1, 2, 4..63) стартуют в ч/б.
set_mask("100100");
