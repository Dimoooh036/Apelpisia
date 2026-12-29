// ===== ВЕРШИННЫЙ ШЕЙДЕР (PASSTHROUGH / «ПРОХОДНОЙ») =====
// Работает первым: получает 4 угла прямоугольника (application_surface),
// переводит их в координаты экрана и без изменений передаёт цвет и UV дальше во фрагментный шейдер.

// attribute — входные данные для КАЖДОЙ вершины (угла) рисуемой картинки
attribute vec3 in_Position;                  // Позиция вершины в пространстве (x, y, z)
//attribute vec3 in_Normal;                  // Нормаль поверхности (для освещения; здесь не используется)
attribute vec4 in_Colour;                    // Цвет и прозрачность вершины (r, g, b, a)
attribute vec2 in_TextureCoord;              // Координаты на текстуре / UV (u, v) от 0.0 до 1.0

// varying — данные, которые автоматически сглаживаются (интерполируются) для каждого пикселя
// и передаются во фрагментный шейдер (.fsh)
varying vec2 v_vTexcoord;                    // Координата текущего пикселя на кадре игры
varying vec4 v_vColour;                      // Цвет/альфа, с которыми рисуется поверхность

void main()
{
    // Расширяем позицию (x, y, z) до 4D-вектора (x, y, z, 1.0) для умножения на матрицу 4x4
    vec4 object_space_pos = vec4( in_Position.x, in_Position.y, in_Position.z, 1.0);
    // Умножаем на встроенную матрицу GameMaker (мир -> камера -> проекция), получая позицию на экране
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
    
    // Просто пробрасываем цвет и UV-координаты во фрагментный шейдер
    v_vColour = in_Colour;
    v_vTexcoord = in_TextureCoord;
}
