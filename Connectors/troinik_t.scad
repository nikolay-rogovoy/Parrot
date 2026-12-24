// Тройник: два вертикальных конца под наружную резьбу G1/4,
// боковой отвод с поворотом на 45° вверх и ёлочкой под шланг.
use <troinik.scad>

$fn = 96;

thread_d   = 14.15;  // диаметр заготовки под наружную резьбу G1/4 с припуском 1 мм по диаметру
thread_len = 12;     // цилиндрическая часть каждого конца, без входной фаски
thread_lead = 0.7;   // высота фаски для захода плашки
hub_d      = 15;
hub_len    = 12;

od = 8.5;           // диаметр трубки отвода, как в troinik.scad
main_id = 8;        // проходной канал между резьбовыми концами
branch_id = 6;      // канал отвода; в канавках ёлочки остаётся стенка 0.75 мм
barb_len = 15;      // длина ёлочки из troinik.scad (3 зубца по 5 мм)
reach    = 8;       // от оси тройника до начала изгиба
bend_r   = 7;       // радиус изгиба по оси
bend_angle = 45;   // угол отвода вверх относительно горизонта
neck_len = 3;       // прямой участок между изгибом и ёлочкой
eps = 0.01;

half_len = hub_len / 2 + thread_len + thread_lead;
bend_end = [reach + bend_r * sin(bend_angle), bend_r * (1 - cos(bend_angle)), 0];
branch_dir = [cos(bend_angle), sin(bend_angle), 0];
barb_end = bend_end + (neck_len + barb_len) * branch_dir;

// Геометрия в плоскости XY: ось резьбовых концов — Y, отвод выходит в +X и поворачивает в +Y.
module thread_blank() {
    translate([0, 0, -eps]) cylinder(d = thread_d, h = thread_len + eps);
    translate([0, 0, thread_len - eps])
        cylinder(d1 = thread_d, d2 = thread_d - 2 * thread_lead, h = thread_lead + eps);
}

module branch(d, straight_len) {
    tube_x(0, 0, reach, d, eps);
    translate([reach, bend_r, 0])
        rotate([0, 0, -90])
            rotate_extrude(angle = bend_angle)
                // Небольшой припуск на стыках тороида с прямыми участками.
                translate([bend_r, 0]) circle(d = d + 2 * eps);
    translate(bend_end)
        rotate([0, 0, bend_angle])
            tube_x(-eps, 0, straight_len + eps, d);
}

// В готовой модели ось резьбовых концов вертикальна, ёлочка наклонена вверх.
translate([0, 0, half_len])
    rotate([90, 0, 0])
        difference() {
            union() {
                tube_y(0, -hub_len / 2, hub_len, hub_d);
                for (s = [-1, 1])
                    translate([0, s * hub_len / 2, 0])
                        rotate([-s * 90, 0, 0])
                            thread_blank();
                branch(od, neck_len + eps);
                translate(barb_end)
                    rotate([0, 0, bend_angle + 180])
                        rotate([0, 90, 0]) barbs();
            }
            tube_y(0, -half_len, 2 * half_len, main_id, eps);
            branch(branch_id, neck_len + barb_len + eps);
        }
