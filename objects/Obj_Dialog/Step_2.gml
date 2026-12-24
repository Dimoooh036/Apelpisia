// Событие End Step: обновляем диалог — печатаем текст и листаем страницы.

if (current_message < 0) exit;                  // Диалог не открыт — ничего не делаем

var _str = messages[current_message].msg;       // Весь текст текущей страницы

if (current_char < string_length(_str))
{
	// Текст ещё не допечатан: прибавляем символы.
	// keyboard_check() даёт true/false, real() превращает их в 1/0,
	// поэтому при зажатой клавише скорость удваивается: 0.5 * (1 + 1) = 1 символ за шаг.
	current_char += char_speed * (1 + real(keyboard_check(input_key)));
	// Обновляем видимую часть строки: символы появляются постепенно.
	draw_message = string_copy(_str, 0, current_char);
}
else if (keyboard_check_pressed(input_key))
{
	// Страница дочитана и клавиша нажата — идём дальше.
	current_message++;
	if (current_message >= array_length(messages))
	{ instance_destroy(); }                     // Страницы закончились — закрываем окно
	else
	{ current_char = 0; }                       // Новая страница — печать с начала
}
