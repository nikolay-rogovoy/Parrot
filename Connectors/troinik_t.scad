// Тройник: два вертикальных конца под наружную резьбу G1/4,
// боковое гнездо и вклеиваемый отвод под 50° с гнездом Ø12 под силиконовую трубку.
use <troinik.scad>

$fn = 96;
part = "assembly";  // "assembly" — сборка, "body" и "outlet" — детали для печати

thread_d   = 13.157; // наружный диаметр цилиндрической резьбы G1/4
thread_pitch = 25.4 / 19;
thread_len = 14;     // длина резьбы без заходной фаски
thread_lead = 1.2;   // фаска 1.2 × 45° для захода резьбы
mark_at    = 10;     // от нижнего торца до центра метки глубины закручивания
mark_width = 0.5;    // ширина кольцевой канавки
mark_depth = 0.2;    // глубина канавки по радиусу
hub_d      = 15;
hub_len    = 12;

od = 8.5;           // диаметр отвода и его вклеиваемого конца
main_id = 8;        // проходной канал между резьбовыми концами
branch_id = 6;      // проход до гнезда под силиконовую трубку
socket_reach = 12;  // расстояние от оси тройника до торца гнезда
socket_od = 11.5;   // гнездо по высоте укладывается между резьбовыми участками
socket_depth = 7;   // глубина гнезда до ступеньки
glue_clearance = 0.3; // зазор по диаметру между гнездом и вклеиваемым концом
socket_lead = 0.3;  // входная фаска гнезда
spigot_len = 6.7;   // длина вклейки до буртика, с запасом 0.3 мм до дна гнезда
collar_len = 1.5;   // упорный буртик на отводе
bend_offset = 3;    // прямой участок от торца гнезда до начала изгиба
bend_r   = 7;       // радиус изгиба по оси
bend_angle = 50;   // угол отвода вверх относительно горизонта
neck_len = 8;       // от конца изгиба до упора силиконовой трубки
hose_id  = 12;      // внутренний диаметр гнезда под силиконовую трубку
hose_wall = 2;      // толщина стенки гнезда
hose_len = 15;      // глубина вставки до упора
hose_lead = 0.4;    // входная фаска гнезда
eps = 0.01;

half_len = hub_len / 2 + thread_len + thread_lead;
socket_id = od + glue_clearance;
spigot_start = socket_reach - spigot_len;
bend_start = socket_reach + bend_offset;
bend_end = [bend_start + bend_r * sin(bend_angle), bend_r * (1 - cos(bend_angle)), 0];
branch_dir = [cos(bend_angle), sin(bend_angle), 0];
hose_seat = bend_end + neck_len * branch_dir;
hose_od = hose_id + 2 * hose_wall;
hose_transition = (hose_od - od) / 2;

// Осевой профиль Уитворта: угол 55°, скруглённые вершина и впадина.
function whitworth_rise(x) =
    let(
        depth = 0.640327 * thread_pitch,
        round_r = 0.137329 * thread_pitch,
        flank = 27.5,
        tangent_x = round_r * cos(flank),
        tangent_z = round_r * (1 - sin(flank))
    )
    x < tangent_x ? round_r - sqrt(round_r * round_r - x * x) :
    x > thread_pitch / 2 - tangent_x
        ? depth - round_r + sqrt(round_r * round_r - pow(thread_pitch / 2 - x, 2))
        : tangent_z + (x - tangent_x) / tan(flank);

function thread_radius(z, turn) =
    let(phase = z / thread_pitch - turn,
        root_dist = abs(phase - round(phase)) * thread_pitch,
        profile_r = thread_d / 2 - 0.640327 * thread_pitch + whitworth_rise(root_dist))
    min(profile_r, thread_d / 2 - max(0, z - thread_len));

// Правая резьба вдоль локальной +Z: за оборот профиль смещается на один шаг.
module threaded_end() {
    sides = 48;
    step = thread_pitch / 16;
    end_z = thread_len + thread_lead;
    rows = ceil((end_z + eps) / step);
    polyhedron(
        points = [
            for (j = [0 : rows], i = [0 : sides - 1])
                let(z = min(end_z, j * step - eps),
                    angle = 360 * i / sides,
                    r = thread_radius(z, i / sides))
                [r * cos(angle), r * sin(angle), z]
        ],
        faces = concat(
            [[for (i = [0 : sides - 1]) i]],
            [for (j = [0 : rows - 1], i = [0 : sides - 1])
                let(a = j * sides + i, b = j * sides + (i + 1) % sides)
                each [[a, a + sides, b + sides], [a, b + sides, b]]],
            [[for (i = [sides - 1 : -1 : 0]) rows * sides + i]]
        ),
        convexity = 10
    );
}

// Геометрия в плоскости XY: ось резьбовых концов — Y, отвод выходит в +X и поворачивает в +Y.
module outlet_path(d, start_x, straight_len) {
    tube_x(start_x, 0, bend_start - start_x + eps, d);
    translate([bend_start, bend_r, 0])
        rotate([0, 0, -90])
            rotate_extrude(angle = bend_angle)
                // Небольшой припуск на стыках тороида с прямыми участками.
                translate([bend_r, 0]) circle(d = d + 2 * eps);
    translate(bend_end)
        rotate([0, 0, bend_angle])
            tube_x(-eps, 0, straight_len + eps, d);
}

module tee_body() {
    difference() {
        union() {
            tube_y(0, -hub_len / 2, hub_len, hub_d);
            for (s = [-1, 1])
                translate([0, s * hub_len / 2, 0])
                    rotate([-s * 90, 0, 0])
                        threaded_end();
            tube_x(0, 0, socket_reach, socket_od);
        }
        tube_y(0, -half_len, 2 * half_len, main_id, eps);
        translate([0, -half_len + mark_at, 0])
            rotate([-90, 0, 0])
                rotate_extrude()
                    translate([thread_d / 2 - mark_depth, -mark_width / 2])
                        square([mark_depth + eps, mark_width]);
        tube_x(0, 0, socket_reach, branch_id, eps);
        tube_x(socket_reach - socket_depth, 0, socket_depth + eps, socket_id);
        translate([socket_reach - socket_lead, 0, 0])
            rotate([0, 90, 0])
                cylinder(d1 = socket_id, d2 = socket_id + 2 * (socket_lead + eps),
                         h = socket_lead + eps);
    }
}

// В локальных координатах Z = 0 — упор силиконовой трубки, +Z — к выходу.
module at_hose_seat() {
    translate(hose_seat)
        rotate([0, 0, bend_angle])
            rotate([0, 90, 0]) children();
}

module outlet() {
    difference() {
        union() {
            outlet_path(od, spigot_start, neck_len + eps);
            tube_x(socket_reach, 0, collar_len, socket_od);
            at_hose_seat() {
                translate([0, 0, -hose_transition])
                    cylinder(d1 = od + 2 * eps, d2 = hose_od, h = hose_transition);
                cylinder(d = hose_od, h = hose_len);
            }
        }
        outlet_path(branch_id, spigot_start - eps, neck_len + eps);
        at_hose_seat() {
            cylinder(d = hose_id, h = hose_len + eps);
            translate([0, 0, hose_len - hose_lead])
                cylinder(d1 = hose_id, d2 = hose_id + 2 * (hose_lead + eps),
                         h = hose_lead + eps);
        }
    }
}

if (part == "outlet") {
    // Для печати: торец вклеиваемого конца на столе.
    rotate([0, -90, 0]) translate([-spigot_start, 0, 0]) outlet();
} else if (part == "body" || part == "assembly") {
    translate([0, 0, half_len])
        rotate([90, 0, 0]) {
            tee_body();
            if (part == "assembly")
                color("SteelBlue") outlet();
        }
}
