// Тройник для попугая в форме буквы "Ч"
//
//   |     |
//   |     |
//    \____|
//         |
//         |

$fn = 96;

// --- Параметры ---
od    = 8.5;        // внешний диаметр трубки, мм
id    = 4.8;        // внутренний диаметр, мм
wall  = (od - id)/2; // толщина стенки = 1.85 мм

H     = 44;         // высота правой (длинной) стойки
W     = 20.5;       // расстояние между осями стоек
J     = H/2;        // высота перемычки от низа
R     = 6;          // радиус изгиба левой стойки (по оси трубки)

// "ёлочка" под шланг на концах
ch_out = 0.8;       // высота зубца по радиусу
ch_len = 5;         // длина зубца вдоль трубки (больше — положе заход)
n_barbs = 3;        // количество зубцов на каждом верхнем конце
barb_over = 0.3;    // насколько вершина зубца выступает над трубкой по радиусу

// гнездо под вклейку переходника на нижнем конце правой стойки
sock_id  = 6.5;     // внутренний диаметр гнезда, мм
sock_len = 18;      // глубина гнезда, мм
sock_od  = 10;      // внешний диаметр в зоне гнезда (стенка 1.75 мм)
sock_ch  = 0.5;     // фаска на входе гнезда

eps   = 0.01;

// трубка вдоль Y
module tube_y(x, y0, len, d, ext=0)
    translate([x, y0 - ext, 0]) rotate([-90, 0, 0]) cylinder(h = len + 2*ext, d = d);

// трубка вдоль X
module tube_x(x0, y, len, d, ext=0)
    translate([x0 - ext, y, 0]) rotate([0, 90, 0]) cylinder(h = len + 2*ext, d = d);

// осевая линия "Ч", заполненная диаметром d
module shape(d, ext=0) {
    // правая стойка — на всю высоту
    tube_y(W, 0, H, d, ext);
    // левая стойка — сверху до начала изгиба
    tube_y(0, J + R, H - J - R, d, ext);
    // изгиб на 90°
    translate([R, J + R, 0]) rotate([0, 0, 180])
        rotate_extrude(angle = 90) translate([R, 0]) circle(d = d);
    // перемычка до правой стойки
    tube_x(R, J, W - R, d, ext);
}

// ёлочка на торце: локальная Z направлена внутрь трубки, торец в z=0
// пилообразный профиль: пологий подъём, резкий спад; последний зубец
// спадает прямо на тело трубки
barb_zl = n_barbs * ch_len;

module barbs() {
    rp = od/2 + barb_over;   // вершина зубца
    r0 = rp - ch_out;        // впадина
    rotate_extrude() polygon(concat(
        [[0, 0]],
        [for (i = [0 : n_barbs - 1]) each [
            [r0, i * ch_len],
            [rp, (i + 1) * ch_len]
        ]],
        [[0, barb_zl]]
    ));
}

// срезаем тело трубки на длину ёлочки (с перекрытием eps)
module barb_cut()
    translate([0, 0, -eps]) cylinder(h = barb_zl, d = od + 1);

// торцы с ёлочкой: верх левой и верх правой стойки
// (нижний одиночный конец — гладкая трубка)
module at_ends()
    for (e = [[0, H, 90], [W, H, 90]])
        translate([e[0], e[1], 0]) rotate([e[2], 0, 0]) children();

// утолщение вокруг гнезда + конический переход 45° к трубке
module socket_body() {
    tr = (sock_od - od)/2;
    translate([W, 0, 0]) rotate([-90, 0, 0]) {
        cylinder(h = sock_len, d = sock_od);
        translate([0, 0, sock_len - eps]) cylinder(h = tr + eps, d1 = sock_od, d2 = od);
    }
}

// отверстие гнезда с фаской на входе; на дне — упор (ступенька до id)
module socket_bore()
    translate([W, 0, 0]) rotate([-90, 0, 0]) {
        translate([0, 0, -eps]) cylinder(h = sock_len + eps, d = sock_id);
        translate([0, 0, -eps]) cylinder(h = sock_ch + eps, d1 = sock_id + 2*sock_ch, d2 = sock_id);
    }

difference() {
    union() {
        difference() {
            shape(od);
            at_ends() barb_cut();
        }
        at_ends() barbs();
        socket_body();
    }
    shape(id, eps);
    socket_bore();
}
