/*

// =====================================================================
//  ТЕКСТ / ДИАЛОГИ
//
//  say("Имя", "Текст страницы") — открыть или добавить страницу.
//  Пока диалог открыт, ввод заблокирован (input_lock), игрок стоит.
// =====================================================================

function say(_name, _text) {
    var _d = instance_find(obj_dialogue, 0);
    var _fresh = (_d == noone || array_length(_d.queue) == 0);
    if (_d == noone) {
        // комнаты обязаны иметь слой "Instances" (он есть по умолчанию)
        _d = instance_create_layer(0, 0, "Instances", obj_dialogue);
    }
    if (_fresh) {
        _d.page = 0;
        _d.shown = 0;
        input_lock();
    }
    array_push(_d.queue, { name: _name, text: _text });
    return _d;
}

// Принудительно закрыть диалог (например, при загрузке сохранения).
function dialogue_close() {
    var _d = instance_find(obj_dialogue, 0);
    if (_d != noone) {
        input_unlock();
        instance_destroy(_d);
    }
}

// Перенос строк по ширине окна. Делается ОДИН РАЗ на страницу:
// иначе по мере появления символов текст прыгал бы по строкам.
function text_wrap(_str, _max_w) {
    var _words = string_split(_str, " ");
    var _out = "";
    var _line = "";
    for (var _i = 0; _i < array_length(_words); _i++) {
        var _test = (_line == "") ? _words[_i] : (_line + " " + _words[_i]);
        if (_line != "" && string_width(_test) > _max_w) {
            _out += _line + "\n";
            _line = _words[_i];
        } else {
            _line = _test;
        }
    }
    if (_line != "") _out += _line;
    return _out;
}
