// Прямой коннектор с отводом в атмосферу
//
//     гнездо Ø12 под силиконовую трубку
//       ||       / отвод (открытый торец)
//       ||      //
//       ||_____//   вынос вбок, затем подъём на 50° к горизонту
//       ||_____/
//       ||
//     ёлочка
//
// Снизу ёлочка как в troinik.scad, сверху гнездо с упором,
// посередине отвод: сначала вбок, затем под углом.

$fn = 96;

// --- Параметры ---
od    = 8.5;         // внешний диаметр трубки, мм
id    = 4.8;         // внутренний диаметр, мм

A     = 140;         // угол между отводом и нижней частью трубки, градусы
S     = 7;           // отвод: горизонтальный вынос вбок, от оси трубки до начала изгиба
Rb    = 5;           // радиус изгиба отвода по оси
Ld    = 11;          // прямой наклонный участок после изгиба до торца

gap   = 2;           // от последнего зубца нижней ёлочки до отвода
out_ch = 0.6;        // фаска на внутренней кромке выхода отвода
hose_id = 12;        // внутренний диаметр гнезда под силиконовую трубку
hose_wall = 2;       // толщина стенки гнезда
hose_len = 15;       // глубина вставки до упора
hose_lead = 0.4;     // входная фаска гнезда

// "ёлочка" под шланг — как в troinik.scad
ch_out    = 0.8;     // высота зубца по радиусу
ch_len    = 5;       // длина зубца вдоль трубки
n_barbs   = 3;       // количество зубцов на нижнем конце
barb_over = 0.3;      // насколько вершина зубца выступает над трубкой по радиусу

eps = 0.01;
barb_zl = n_barbs * ch_len;

// Длина прямой части: ёлочка + gap + отвод + gap + гнездо.
L = barb_zl + 2*gap + od + hose_len;
hose_seat = L - hose_len;
hose_od = hose_id + 2 * hose_wall;
hose_transition = (hose_od - od) / 2;

// Отвод: сначала горизонтально вбок (+X) на S, затем изгиб радиусом Rb
// до направления под углом A к нижней части трубки, затем прямой участок Ld.
// Нижняя часть трубки смотрит в -Y (угол -90°), поэтому направление
// наклонного участка b_ang = A - 90 (50° — вправо-вверх).
b_ang = A - 90;
b_dir = [cos(b_ang), sin(b_ang)];
// ось отвода на такой высоте, чтобы его нижняя кромка была в gap мм
// от последнего зубца нижней ёлочки
C     = [0, barb_zl + gap + od/2];
B1    = C + [S, 0];                                        // начало изгиба
B2    = B1 + Rb * [sin(b_ang), 1 - cos(b_ang)];            // конец изгиба
P3    = B2 + Ld * b_dir;                                   // торец отвода

// цилиндр от точки p в направлении угла a (в плоскости XY)
module seg(p, a, len, d, ext=0)
    translate([p[0], p[1], 0]) rotate([0, 0, a]) translate([-ext, 0, 0])
        rotate([0, 90, 0]) cylinder(h = len + 2*ext, d = d);

module shape(d, ext=0) {
    seg([0, 0], 90, L, d, ext);      // прямая часть
    seg(C, 0, S, d, eps);            // вынос вбок с перекрытием стыка
    translate([B1[0], B1[1] + Rb, 0]) rotate([0, 0, -90])  // изгиб
        rotate_extrude(angle = b_ang) translate([Rb, 0]) circle(d = d + 2*eps);
    seg(B2 - eps * b_dir, b_ang, Ld + eps, d, ext);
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

module at_lower_end() {
    translate([0, 0, 0]) rotate([-90, 0, 0]) children();  // низ
}

// В локальных координатах Z = 0 — упор силиконовой трубки, +Z — к выходу.
module at_hose_seat() {
    translate([0, hose_seat, 0]) rotate([-90, 0, 0]) children();
}

// фаска на выходе отвода
module out_chamfer()
    translate(P3 - out_ch * b_dir) rotate([0, 0, b_ang]) rotate([0, 90, 0])
        cylinder(h = out_ch + eps, d1 = id + 2*eps, d2 = id + 2*(out_ch + eps));

difference() {
    union() {
        difference() {
            shape(od);
            at_lower_end() barb_cut();
        }
        at_lower_end() barbs();
        at_hose_seat() {
            translate([0, 0, -hose_transition])
                cylinder(d1 = od + 2 * eps, d2 = hose_od, h = hose_transition);
            cylinder(d = hose_od, h = hose_len);
        }
    }
    shape(id, eps);
    at_hose_seat() {
        cylinder(d = hose_id, h = hose_len + eps);
        translate([0, 0, hose_len - hose_lead])
            cylinder(d1 = hose_id, d2 = hose_id + 2 * (hose_lead + eps),
                     h = hose_lead + eps);
    }
    out_chamfer();
}
