/// @description End Step (Step_2) — посимвольная «печать» текста и переход к следующей странице.
// Используется End Step, чтобы Step игрока и NPC уже отработали в этом кадре.

if (current_message < 0) exit;                  // Диалог ещё не активирован — выходим

var _str = messages[current_message].msg;       // Полный текст текущей страницы

// --- Пока строка ещё НЕ допечатана до конца ---
if (current_char < string_length(_str))
{
	// keyboard_check(input_key) даёт true (зажата E) или false (не зажата).
	// real(...) превращает bool в число 1 или 0:
	//   - обычная печать:  0.5 * (1 + 0) = 0.5 символа за кадр
	//   - с зажатой E:     0.5 * (1 + 1) = 1.0 символ за кадр (вдвое быстрее)
	current_char += char_speed * (1 + real(keyboard_check(input_key)));

	// Вырезаем видимую часть строки от начала до current_char (дробная часть отбрасывается).
	// [ЗАМЕТКА] В GML символы нумеруются с 1; индекс 0 движок сам приводит к 1.
	draw_message = string_copy(_str, 0, current_char);
}
// --- Строка уже полностью показана, и игрок нажал E (один раз, не удержание) ---
else if (keyboard_check_pressed(input_key))
{
	current_message++;                          // Переходим к следующей странице массива messages
	if (current_message >= array_length(messages))
	{ instance_destroy(); }                     // Страницы закончились — закрываем окно (уничтожаем себя)
	else
	{ current_char = 0; }                       // Иначе начинаем печатать новую страницу с нуля
	                                            // [ЗАМЕТКА] draw_message здесь не очищается — на 1 кадр может мелькнуть старая фраза
}
