// Выход трубки в атмосферу
//
//   ёлочка
//     ||        / выход
//     ||       //
//     ||      //
//      \\____//     изгиб на 170°
//
// Конец с ёлочкой под шланг (как в troinik.scad), прямой участок,
// изгиб на 170°, прямой участок ~2 см и открытый торец.

$fn = 96;

// --- Параметры ---
od    = 8.5;         // внешний диаметр трубки, мм
id    = 4.8;         // внутренний диаметр, мм

L1    = 22;          // прямой участок с ёлочкой (от торца до начала изгиба)
R     = 10;          // радиус изгиба по оси трубки (≈20 мм между осями, запас под хомут)
A     = 170;         // угол поворота, градусы
L2    = 20;          // прямой участок после изгиба до выхода

out_ch = 0.6;        // фаска на внутренней кромке выхода

// "ёлочка" под шланг — как в troinik.scad
ch_out    = 0.8;     // высота зубца по радиусу
ch_len    = 5;       // длина зубца вдоль трубки
n_barbs   = 3;       // количество зубцов
barb_over = 0.3;      // насколько вершина зубца выступает над трубкой по радиусу

eps = 0.01;
barb_zl = n_barbs * ch_len;

// --- Осевая линия ---
// Участок 1 идёт вдоль Y от торца (0, L1) вниз до (0, 0),
// изгиб вокруг центра (R, 0) против часовой стрелки на угол A,
// затем участок 2 по касательной.
end_ang = 180 + A;                              // угол точки конца изгиба
P2  = [R + R*cos(end_ang), R*sin(end_ang)];     // начало участка 2
dir = [-sin(end_ang), cos(end_ang)];            // направление участка 2
P3  = P2 + L2*dir;                              // торец выхода
dir_ang = atan2(dir[1], dir[0]);                // угол направления участка 2

// цилиндр от точки p в направлении угла a (в плоскости XY)
module seg(p, a, len, d, ext=0)
    translate([p[0], p[1], 0]) rotate([0, 0, a]) translate([-ext, 0, 0])
        rotate([0, 90, 0]) cylinder(h = len + 2*ext, d = d);

module shape(d, ext=0) {
    // участок 1 (вниз от торца с ёлочкой)
    seg([0, 0], 90, L1, d, ext);
    // изгиб
    translate([R, 0, 0]) rotate([0, 0, 180])
        rotate_extrude(angle = A) translate([R, 0]) circle(d = d);
    // участок 2 до выхода
    seg(P2, dir_ang, L2, d, ext);
}

// ёлочка: локальная Z направлена внутрь трубки, торец в z=0
module barbs() {
    rp = od/2 + barb_over;
    r0 = rp - ch_out;
    rotate_extrude() polygon(concat(
        [[0, 0]],
        [for (i = [0 : n_barbs - 1]) each [
            [r0, i * ch_len],
            [rp, (i + 1) * ch_len]
        ]],
        [[0, barb_zl]]
    ));
}

module barb_cut()
    translate([0, 0, -eps]) cylinder(h = barb_zl, d = od + 1);

module at_barb_end()
    translate([0, L1, 0]) rotate([90, 0, 0]) children();

// фаска на выходе: локальная Z внутрь трубки от торца
module out_chamfer()
    translate([P3[0], P3[1], 0]) rotate([0, 0, dir_ang + 180]) rotate([0, 90, 0])
        translate([0, 0, -eps]) cylinder(h = out_ch + eps, d1 = id + 2*out_ch, d2 = id);

difference() {
    union() {
        difference() {
            shape(od);
            at_barb_end() barb_cut();
        }
        at_barb_end() barbs();
    }
    shape(id, eps);
    out_chamfer();
}
