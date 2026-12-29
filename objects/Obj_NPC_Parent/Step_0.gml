/// @description Step — проверка дистанции до игрока и запуск диалога по клавише E.

// Пока любой диалог уже открыт — NPC не реагируют на кнопку взаимодействия
if (instance_exists(Obj_Dialog)) exit;

// distance_to_object(Obj_Player) считает расстояние между МАСКАМИ СТОЛКНОВЕНИЙ (bbox),
// а не между точками origin — поэтому работает корректно для спрайтов любого размера.
if (instance_exists(Obj_Player) && distance_to_object(Obj_Player) < 8)
{
	can_talk = true;                          // Игрок ближе 8 px — разрешаем показать значок и говорить
	if (keyboard_check_pressed(input_key))    // В момент нажатия E запускаем диалог из переменной Dialog
	{ create_dialog(Dialog); }
}
else
{ can_talk = false; }                         // Игрок отошёл (или его нет в комнате) — прячем подсказку
