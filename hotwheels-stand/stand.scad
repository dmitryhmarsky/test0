// Блочный стенд для машинок Hot Wheels (масштаб 1:64)
// Каждый блок — сетка ячеек cols x rows. Блоки соединяются друг с другом
// сбоку и сверху через сквозные отверстия: печатными штифтами (part="pin")
// или болтами M4 с гайками.

/* [Что печатать] */
part = "block";      // [block, pin]
cols = 1;            // ячеек по горизонтали
rows = 1;            // ячеек по вертикали

/* [Размер ячейки — внутренний, мм] */
cell_w = 82;         // ширина: машинка ~75-78 мм в длину
cell_h = 42;         // высота: подходит большинству моделей
cell_d = 45;         // глубина: машинка ~30-35 мм в ширину

/* [Конструкция] */
wall      = 3;       // толщина стенок
back      = true;    // задняя стенка с отверстиями для подвеса
lip_h     = 3;       // бортик спереди, чтобы машинка не скатилась
lip_t     = 2;
hole_d    = 4.2;     // отверстия под штифт / болт M4
hole_in   = 10;      // отступ отверстий от переднего и заднего края
chamfer   = 1.2;     // фаска по переднему краю ячейки
key_d     = 8.5;     // замочная скважина: под шляпку шурупа
key_slot  = 4.2;     //                    под тело шурупа

/* [Печать] */
print_flat = true;   // положить блок задней стенкой на стол — печать без поддержек

/* [Штифт] */
pin_d     = 4.0;     // уменьшите до 3.9, если туго
pin_clear = 0.4;     // штифт чуть короче двух стенок

$fn = 48;
eps = 0.01;

W = cols * cell_w + (cols + 1) * wall;
H = rows * cell_h + (rows + 1) * wall;
D = cell_d + (back ? wall : 0);

function cx(i) = wall + i * (cell_w + wall);   // левый край ячейки i
function cz(j) = wall + j * (cell_h + wall);   // нижний край ряда j

module cell_cavity() {
    // ячейка открыта спереди (y = 0), с фаской по контуру
    translate([0, -eps, 0]) cube([cell_w, cell_d + eps, cell_h]);
    hull() {
        translate([0, -eps, 0]) cube([cell_w, eps, cell_h]);
        translate([-chamfer, -eps, -chamfer])
            cube([cell_w + 2 * chamfer, eps, cell_h + 2 * chamfer]);
        translate([0, chamfer, 0]) cube([cell_w, eps, cell_h]);
    }
}

module side_holes() {
    // только во внешних стенках, внутренние перегородки целые
    ys = [hole_in, D - hole_in];
    for (j = [0 : rows - 1], y = ys, x = [-eps, W - wall - eps])
        translate([x, y, cz(j) + cell_h / 2])
            rotate([0, 90, 0]) cylinder(d = hole_d, h = wall + 2 * eps);
    for (i = [0 : cols - 1], y = ys, z = [-eps, H - wall - eps])
        translate([cx(i) + cell_w / 2, y, z])
            cylinder(d = hole_d, h = wall + 2 * eps);
}

module keyhole() {
    // шляпка внизу, паз вверх — блок надевается сверху вниз
    rotate([-90, 0, 0]) translate([0, 0, -eps]) {
        cylinder(d = key_d, h = wall + 2 * eps);
        translate([-key_slot / 2, -8, 0]) cube([key_slot, 8, wall + 2 * eps]);
        translate([0, -8, 0]) cylinder(d = key_slot, h = wall + 2 * eps);
    }
}

module block() {
    difference() {
        cube([W, D, H]);
        for (i = [0 : cols - 1], j = [0 : rows - 1])
            translate([cx(i), 0, cz(j)]) cell_cavity();
        side_holes();
        if (back)
            for (i = [0, cols - 1]) {
                // по одной скважине у верхнего ряда в крайних колонках
                translate([cx(i) + cell_w / 2, cell_d, cz(rows - 1) + cell_h * 0.55])
                    keyhole();
            }
    }
    // передний бортик в каждой ячейке
    for (i = [0 : cols - 1], j = [0 : rows - 1])
        translate([cx(i), chamfer + 0.5, cz(j) - eps])
            cube([cell_w, lip_t, lip_h + eps]);
}

module pin() {
    L = 2 * wall - pin_clear;
    c = 0.5;
    cylinder(d1 = pin_d - 2 * c, d2 = pin_d, h = c);
    translate([0, 0, c]) cylinder(d = pin_d, h = L - 2 * c);
    translate([0, 0, L - c]) cylinder(d1 = pin_d, d2 = pin_d - 2 * c, h = c);
}

if (part == "pin") pin();
else if (print_flat) translate([0, 0, D]) rotate([-90, 0, 0]) block();
else block();
