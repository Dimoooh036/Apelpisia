// --- Отключение Стандартной Отрисовки ---
// Запрещаем GameMaker самому рисовать экран игры,
// потому что мы нарисуем его вручную в событии Post-Draw через наш шейдер.
application_surface_draw_enable(false);

// --- Основные Настройки ---
// Максимальное количество цветов в таблице (например, 8x8 = 64).
// Должно совпадать с PAL_SIZE внутри шейдера!
pal_size = 64;

// Получаем "адрес" текстуры u_pal в шейдере, чтобы потом передать туда нашу таблицу
u_pal    = shader_get_sampler_index(Shd_Palette_Swap, "u_pal");

// --- Список Цветов Палитры ---
// Записываем нужные RGB-цвета прямо в коде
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

// --- Состояние Каждого Цвета ---
// Массив из 64 чисел: 0.0 = чёрно-белый, 1.0 = полностью цветной.
// Промежуточные значения (например, 0.5) дают полуцветной оттенок для плавных переходов.
state = array_create(pal_size, 0.0);

// --- Функция Быстрого Задания Маски ---
// Позволяет включить/выключить цвета одной строкой из нулей и единиц.
// Например: set_mask("100100") включит 0-й и 3-й цвета, остальные сделает ч/б.
set_mask = function(_mask_str) {
    // Берём меньшую из длин: либо длину строки, либо количество цветов в palette
    var _len = min(string_length(_mask_str), array_length(palette));

    for (var i = 0; i < _len; i++) {
        // Внимание: в GameMaker нумерация символов в string_char_at начинается с 1, а не с 0!
        state[i] = (string_char_at(_mask_str, i + 1) == "1") ? 1.0 : 0.0;
    }

    dirty = true;	// Ставим флаг, что таблицу нужно пересобрать перед следующей отрисовкой
};

// --- Память Для Таблицы Палитры ---
// Буфер — это кусок обычной оперативной памяти для хранения пикселей таблицы:
// pal_size (ширина 64) * 2 (две строки) * 4 (4 байта на пиксель: R, G, B, A).
pal_buf = buffer_create(pal_size * 2 * 4, buffer_fixed, 1);

// Поверхность (Surface) — это картинка в памяти видеокарты.
// Сначала ставим -1 (её ещё нет), она создастся в rebuild_palette.
pal_surf = -1;

// Флаг "Данные Изменились":
// true  — нужно обновить таблицу в видеокарте
// false — таблица актуальна, лишний раз ничего не пересчитываем
dirty = true;

// --- Текущий Ряд Для Тестирования Цветов ---
// 0 = ID 0..7, 1 = ID 8..15, 2 = ID 16..23, ... , 7 = ID 56..63
test_row = 0;

// --- Функция Пересборки Таблицы ---
// Записывает оба ряда пикселей (Исходные и Текущие цвета) в буфер,
// а затем одним махом копирует буфер в pal_surf.
rebuild_palette = function() {
    // Если поверхность ещё не создана или пропала (например, после Alt+Tab), создаём заново
    if (!surface_exists(pal_surf)) {
        pal_surf = surface_create(pal_size, 2);
    }

    var _count = min(array_length(palette), pal_size);

    // Перематываем курсор записи в самое начало буфера (байт 0)
    buffer_seek(pal_buf, buffer_seek_start, 0);

    // === Строка 0: Исходные Цвета ===
    for (var i = 0; i < pal_size; i++) {
        if (i < _count) {
            // Записываем R, G, B реального цвета и A = 255 (ячейка заполнена)
            var _c = palette[i];
            buffer_write(pal_buf, buffer_u8, color_get_red(_c));
            buffer_write(pal_buf, buffer_u8, color_get_green(_c));
            buffer_write(pal_buf, buffer_u8, color_get_blue(_c));
            buffer_write(pal_buf, buffer_u8, 255);
        } else {
            // Пустая ячейка: пишем нули. A = 0 скажет шейдеру пропустить этот слот.
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
        }
    }

    // === Строка 1: Текущие (Итоговые) Цвета ===
    for (var i = 0; i < pal_size; i++) {
        if (i < _count) {
            var _c = palette[i];
            var _r = color_get_red(_c);
            var _g = color_get_green(_c);
            var _b = color_get_blue(_c);

            // Считаем серую (ч/б) яркость этого цвета
            var _gray = _r * 0.299 + _g * 0.587 + _b * 0.114;

            // Ограничиваем состояние строго от 0.0 до 1.0
            var _t = clamp(state[i], 0.0, 1.0);

            // Смешиваем серый цвет с оригиналом по коэффициенту _t:
            // при _t = 0 будет серый, при _t = 1 будет оригинал, при _t = 0.5 — середина
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _r, _t)));
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _g, _t)));
            buffer_write(pal_buf, buffer_u8, round(lerp(_gray, _b, _t)));
            buffer_write(pal_buf, buffer_u8, 255);
        } else {
            // Для пустых ячеек также пишем нули
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
            buffer_write(pal_buf, buffer_u8, 0);
        }
    }

    // Копируем готовые байты из оперативной памяти (pal_buf) в текстуру видеокарты (pal_surf)
    buffer_set_surface(pal_buf, pal_surf, 0);

    // Сбрасываем флаг — таблица теперь свежая
    dirty = false;
};

// --- Начальное Состояние ---
// Пример: сразу после старта включаем 0-й и 3-й цвета
set_mask("100100");
