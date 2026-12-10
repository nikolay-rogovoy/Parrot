// Измерительный попугай в сборе: кронштейн-хомут на трубку 25 мм + коленвал (ложемент двух трубок).
// Параметры попугая (коленвала) — с префиксом p_, кронштейна — без префикса.
//
// Попугай клеится к выносной планке ответного диска кронштейна волновым соединением.
// Планка идёт вдоль трубок и ложится на спину попугая (плоское дно ложемента)
// внахлёст на lap_len от торца со стороны датчика (верх попугая): площадь склейки lap_len x bar_w.
// Поперёк ширины — волна, гребни вдоль трубок: в дне ложемента канавки, на планке ответные гребни.
// Гребни — на нижней грани планки (противоположной зубьям диска), поэтому попугай висит
// со стороны крепёжной трубы (охладителя). Планка печатается плашмя: вершины гребней на столе,
// между ними — короткие мосты; ложемент — дном на столе (своды канавок — тоже короткие мосты).

$fn = 128;

// Что показывать:
//   "assembly"     — всё в сборе
//   "print_clamp"  — раскладка кронштейна (половины хомута, ответный диск с планкой, рычаг, бочонки)
//   "print_parrot" — раскладка попугая (ложемент, крышки)
//   "fixed", "gate", "rosette", "lever", "barrel_head", "barrel_nut" — детали кронштейна (в положении для печати)
//   "cradle", "cover", "vessel" — детали попугая (в положении для печати)
//   "joint"        — сечение волнового стыка поперёк планки (проверка зазора)
part = "assembly";

// ===================================================================
// Волновое клеевое соединение (общие параметры для обеих сторон)
// ===================================================================
lap_len     = 100;   // нахлёст планки на спину попугая (от торца со стороны датчика)
wave_depth  = 1.0;   // глубина волны (канавки в дне ложемента)
wave_n      = 4;     // число волн по ширине планки (шаг bar_w / wave_n = 5 мм)
wave_seg    = 96;    // сегментов на профиль
glue_gap    = 0.2;   // зазор под клей в волне (гребни планки ниже канавок на эту величину)

// ===================================================================
// Кронштейн (clamp.scad)
// ===================================================================
// --- Трубка и кольцо ---
tube_d     = 25;    // диаметр трубки
clearance  = 0;     // зазор на диаметр (0 — касание при зазоре split_gap; в минус — туже)
wall       = 4;     // толщина стенки кольца
width      = 30;    // ширина хомута вдоль трубки (Z)
split_gap  = 1.0;   // зазор между половинами в сборе — выбирается винтами, даёт прижим

// --- Быстрозажимной узел ---
// Слева петля, справа откидной болт M5 с эксцентриковым рычагом.
// Болт проходит через бочонок в ухе неподвижной половины (под головку) и бочонок в рычаге (под гайку),
// качается вместе с ними и выходит вбок из открытого паза в ухе откидной половины.
// Натяг настраивается один раз: головка доступна шестигранником через паз в ухе.
ear_r      = 1.5;   // скругление наружных рёбер уха
latch_x    = 20;    // ось болта M5 от оси трубки (по X)
latch_end  = 29.5;  // торец уха от оси трубки
ear_h_gate = 11;    // толщина уха откидной половины: площадка под шайбой выше кривизны кольца

// Петля: ось вдоль трубки, винт M3x30 с потаем + втулка в верхней проушине откидной половины
hinge_x    = 20;    // ось петли от оси трубки (по X)
hinge_r    = 4.5;   // радиус проушины
hinge_w    = 10;    // ширина средней проушины (на неподвижной половине)
hinge_gap  = 0.5;   // зазор между проушинами по Z
hinge_rel  = hinge_r + 0.7;  // радиус выборки под чужую проушину
hinge_sink = 0.5;   // утопление головки: конец винта остаётся внутри втулки

// Болт M5x45 (DIN 912), гайка M5 со стопорным кольцом (DIN 985), шайба M5 увеличенная (DIN 9021)
m5_hole    = 5.4;   // проход под болт
m5_len     = 45;    // длина болта под головкой
m5_head_d  = 8.9;   // гнездо под головку
m5_head_h  = 5;     // высота головки
m5_nut_s   = 8.4;   // гнездо под гайку: размер под ключ 8 + зазор
m5_nut_h   = 5;     // высота гайки
washer_d   = 15;    // шайба (показывается в сборке)
washer_t   = 1.2;

// Бочонки
barrel_d   = 12;    // диаметр бочонка
barrel_fit = 0.4;   // зазор на диаметр в посадочном отверстии
barrel_y   = 9.5;   // ось бочонка в ухе неподвижной половины (от плоскости разъёма)
head_seat  = 3;     // опора головки от оси бочонка
nut_seat   = 1;     // опора гайки от оси бочонка в сторону уха
latch_slot = 6;     // ширина паза под болт в ушах
head_slot  = 9.2;   // ширина паза над бочонком: через него заводится головка
latch_swing = 45;   // на сколько откидывается болт: при этом он выходит из паза в ухе откидной половины

// Рычаг
cam_r      = 12;    // радиус эксцентрика
cam_e      = 2.5;   // эксцентриситет: ход около 1.8 мм при повороте на 90°, 3 мм на 120°
cam_over   = 15;    // переход за мёртвую точку в закрытом положении, градусы
lever_l    = 50;    // длина рычага от оси бочонка
lever_w    = 22;    // ширина рычага по Z
lever_t    = 7;     // толщина ручки
lever_gap  = 0.2;   // зазор от ручки до кольца: кольцо служит упором закрытого положения
lever_open = 125;   // на сколько рычаг открывается относительно болта, градусы
web_t      = 0.8;   // отламываемая стенка под мосты при печати откидной половины

// --- Отводная планка (на неподвижной половине) ---
// Лежит плашмя вплотную к трубке и идёт вдоль неё (по Z),
// начинается от одного торца хомута и выходит за другой.
bar_len    = 130;   // полная длина планки (вместе с участком на хомуте)
bar_w      = 20;    // ширина (X)
bar_t      = 5;     // толщина (Y)

// --- Поворотный диск с гребёнкой (на конце планки) ---
// Центр диска — на торце планки, ось — поперёк планки (по Y), болт M6 сквозной.
// Гребёнка на нижней стороне (к трубке): половина печатается планкой на стол,
// и зубья при печати смотрят вверх. Трубка не должна доходить до диска.
disc_d     = 30;    // диаметр диска
teeth_n    = 24;    // число зубьев (шаг 360/24 = 15°)
tooth_h    = 1.5;   // высота зуба
teeth_r1   = 5;     // внутренний радиус гребёнки (внутри — гладко)
teeth_rseg = 4;     // разбиение зуба по радиусу (точнее прилегание граней)
bolt_hole  = 6.4;   // отверстие под болт M6

// --- Ответный диск ---
rs_body    = 8;     // толщина тела ответного диска (без зубьев)
nut_s      = 10.4;  // гнездо под головку болта M6 (DIN 933): размер под ключ 10 + зазор
nut_h      = 4.2;   // глубина гнезда под головку (головка M6 — 4 мм); с другой стороны — барашек
rs_bar_len = 140;   // планка ответного диска: длина от центра диска (сечение то же: bar_w x bar_t)
rs_angle   = 75;    // угол в шарнире для показа сборки (кратно 360/teeth_n); 0 — планки по одной линии

// --- Винт M3 с потаем (DIN 7991) ---
screw_hole = 3.4;   // сквозное отверстие под M3
head_d     = 6.7;   // диаметр потая под головку M3 (как в CopperHead)
head_angle = 90;    // угол потая
head_sink  = 0.2;   // утопление головки ниже поверхности
head_depth = (head_d - screw_hole) / 2 / tan(head_angle / 2);  // высота конуса

// --- Вплавляемая втулка M3 ---
// Втулка M3 Ø4.4 x 4 мм (те же, что в CopperHead)
insert_d   = 4.0;   // отверстие = диаметр тела втулки: в пластик вплавляется только рифление (Ø4.4)
insert_rib = 4.4;   // диаметр втулки по рифлению (для проверки стенки)
insert_l   = 4;     // длина втулки
insert_extra = 1;   // гнездо глубже втулки на 1 мм
insert_chamfer = 0.5; // фаска на входе, чтобы втулка встала ровно
screw_pass = 3.4;   // проход под конец винта ниже втулки

// --- Производные ---
r_in  = (tube_d + clearance) / 2;
r_out = r_in + wall;
bar_y0  = -split_gap / 2 + r_in;   // низ планки (в координатах половины) — касание с трубкой
ear_h_fixed = bar_y0 + bar_t;      // ухо неподвижной половины — заподлицо с верхом планки (на столе при печати)

// Положение рычага в сборке (закрыто, половины в зазоре split_gap; y от оси трубки)
cam_vec   = [cam_e * cos(90 - cam_over), cam_e * sin(90 - cam_over)];  // центр эксцентрика от оси бочонка
lever_y   = -(split_gap / 2 + ear_h_gate + washer_t + cam_r + cam_vec[1]);  // ось бочонка в рычаге
handle_y1 = -r_out - lever_gap - lever_y;  // опорная сторона ручки в системе рычага
// Болт: вход под головкой и конец в сборке
head_y    = split_gap / 2 + barrel_y + head_seat;
tip_y     = head_y - m5_len;
nut_end_y = lever_y + nut_seat - m5_nut_h;  // конец гайки
assert(bar_w / 2 < r_out, "Планка шире кольца — края не сольются со стенкой");
assert(barrel_y - (barrel_d + barrel_fit) / 2 >= 3, "Тонкая нагруженная стенка между бочонком и разъёмом");
assert(cam_r - cam_e - (barrel_d + barrel_fit) / 2 >= 3, "Тонкая стенка эксцентрика вокруг бочонка");
assert(tip_y <= nut_end_y && tip_y >= lever_y - barrel_d / 2, "Длина болта не подходит: конец должен выйти из гайки и остаться внутри бочонка");
assert(hinge_x - hinge_rel - r_in >= 2, "Тонкая стенка кольца у петли");
assert(hinge_r - insert_rib / 2 >= 2, "Тонкая стенка вокруг втулки петли");
eps   = 0.01;

// Полукольцо + ухо замка. Половина лежит в y >= 0, плоскость разъёма — y = 0.
// Кольцо срезано на split_gap/2 выше центра, поэтому в сборе (с зазором split_gap)
// отверстие получается круглым, а половины не смыкаются — при закрытии рычага
// весь зазор уходит в прижим трубки.
// ear_h — толщина уха по Y.
module half_body(ear_h) {
    translate([0, -split_gap / 2, 0])
    difference() {
        union() {
            // кольцо выше плоскости разъёма
            intersection() {
                cylinder(r = r_out, h = width, center = true);
                translate([-r_out - 1, split_gap / 2, -width / 2 - 1])
                    cube([2 * r_out + 2, r_out + 1, width + 2]);
            }
            // ухо: от внутренней стенки до торца, наружные рёбра скруглены
            hull() {
                translate([r_in, split_gap / 2, -width / 2])
                    cube([eps, ear_h, width]);
                for (y = [split_gap / 2 + ear_r, split_gap / 2 + ear_h - ear_r])
                    translate([latch_end - ear_r, y, 0])
                        cylinder(r = ear_r, h = width, center = true);
            }
        }
        // посадочное отверстие под трубку
        cylinder(r = r_in, h = width + 2, center = true);
    }
}

// Проушина петли по Z = [z0, z1]. Ось петли лежит на высоте оси трубки (y = -split_gap/2)
module hinge_lobe(z0, z1) {
    hull() {
        translate([-hinge_x, -split_gap / 2, z0])
            cylinder(r = hinge_r, h = z1 - z0);
        translate([-r_in - 1, 1, z0])
            cube([eps, eps, z1 - z0]);
        // вторая опора — внутри стенки кольца, чтобы при печати проушина росла из кольца, а не из воздуха
        translate([-r_out * cos(45) + 0.2, r_out * sin(45) - split_gap / 2 - 0.2, z0])
            cube([eps, eps, z1 - z0]);
    }
}

// Выборка под проушину другой половины
module hinge_relief(z0, z1) {
    translate([-hinge_x, -split_gap / 2, z0])
        cylinder(r = hinge_rel, h = z1 - z0);
}

// Отводная планка. Координаты половины: центр трубки в y = -split_gap/2.
// Низ планки касается трубки сверху (касательная плоскость), в пределах хомута
// планка врезана в стенку кольца — по краям ширины кольцо и планка перекрываются.
module bar() {
    translate([-bar_w / 2, bar_y0, -width / 2])
        cube([bar_w, bar_t, bar_len]);
}

// Кольцевая гребёнка в локальной системе: основание z = 0, зубья вверх до tooth_h.
// Профиль треугольный, зубья радиальные. Две одинаковые гребёнки входят друг в друга,
// если одну перевернуть и повернуть на полшага.
module teeth_ring(r1, r2, n, h, nseg = teeth_rseg) {
    pitch = 360 / n;
    for (i = [0 : n - 1], k = [0 : nseg - 1]) {
        a0 = i * pitch;  am = a0 + pitch / 2;  a1 = a0 + pitch;
        ra = r1 + (r2 - r1) * k / nseg;
        rb = r1 + (r2 - r1) * (k + 1) / nseg;
        polyhedron(
            points = [
                [ra * cos(a0), ra * sin(a0), 0],   // 0
                [rb * cos(a0), rb * sin(a0), 0],   // 1
                [rb * cos(a1), rb * sin(a1), 0],   // 2
                [ra * cos(a1), ra * sin(a1), 0],   // 3
                [ra * cos(am), ra * sin(am), h],   // 4 — гребень
                [rb * cos(am), rb * sin(am), h]    // 5 — гребень
            ],
            faces = [[0, 1, 2, 3], [0, 4, 5], [0, 5, 1], [3, 2, 5], [3, 5, 4], [0, 3, 4], [1, 5, 2]]
        );
    }
}

// Диск в локальной системе: тело z = [0, thick], гребёнка сверху, отверстие под болт
module toothed_disc(thick) {
    difference() {
        union() {
            cylinder(d = disc_d, h = thick);
            translate([0, 0, thick - eps])
                intersection() {
                    teeth_ring(teeth_r1, disc_d / 2 + 1, teeth_n, tooth_h);
                    cylinder(d = disc_d, h = tooth_h + 1);
                }
        }
        translate([0, 0, -1])
            cylinder(d = bolt_hole, h = thick + tooth_h + 2);
    }
}

// Центр диска на планке (Z в координатах половины)
disc_zc = -width / 2 + bar_len;

// Диск на конце планки: тело в толщине планки, гребёнка вниз (к трубке)
module bar_disc() {
    translate([0, bar_y0 + bar_t, disc_zc])
        rotate([90, 0, 0])        // локальный +Z -> -Y
            toothed_disc(bar_t);
}

// --- Волновой стык ---
// Профиль поперёк планки: x — по ширине (±bar_w/2), z — высота волны над плоскостью стыка.
// На краях ширины волна выходит в ноль, поэтому кромки канавок в дне чистые.
function wave_z(x) = wave_depth / 2 * (1 - cos(360 * wave_n * (x + bar_w / 2) / bar_w));

// Область 0..wave_z(x) - gap (с запасом eps вниз), x — по ширине
module wave_profile_2d(gap = 0) {
    polygon(concat(
        [[bar_w / 2, -eps], [-bar_w / 2, -eps]],
        [for (i = [0 : wave_seg]) let(x = -bar_w / 2 + bar_w * i / wave_seg) [x, max(0, wave_z(x) - gap)]]
    ));
}

// Волна, вытянутая вдоль оси Y на длину len (система ложемента: x — ширина, y — вдоль трубок)
module wave_strip(len, gap = 0) {
    rotate([90, 0, 0])
        mirror([0, 0, 1])
            linear_extrude(len)
                wave_profile_2d(gap);
}

// Ответный диск с планкой: тело + гребёнка сверху, снизу гнездо под головку болта M6
// (болт не проворачивается, затягивается барашком со стороны диска на планке хомута).
// Планка лежит заподлицо с низом тела (печать на столе без поддержек).
// Повёрнута на -полшага, чтобы в зацеплении (где диск доворачивается на полшага)
// она вставала ровно по шагу гребёнки.
module rosette() {
    difference() {
        union() {
            toothed_disc(rs_body);
            rotate([0, 0, -180 / teeth_n]) {
                difference() {
                    translate([0, -bar_w / 2, 0])
                        cube([rs_bar_len, bar_w, bar_t]);
                    // в зоне нахлёста грань стыка поднята на bar_face_z — под гребни
                    bar_joint_frame0()
                        translate([-bar_w / 2 - 1, 0, -1])
                            cube([bar_w + 2, lap_len + 1, bar_face_z + 1]);
                }
                // гребни вниз от грани стыка, вершинами на стол
                bar_joint_frame0()
                    translate([0, 0, bar_face_z])
                        rotate([0, 180, 0])
                            wave_strip(lap_len, glue_gap);
            }
        }
        translate([0, 0, -eps])
            cylinder(d = nut_s / cos(30), h = nut_h + eps, $fn = 6);
        translate([0, 0, -1])
            cylinder(d = bolt_hole, h = rs_body + tooth_h + 2);
    }
}

// Ответный диск в зацеплении (координаты неподвижной половины)
module rosette_frame() {
    translate([0, bar_y0 - tooth_h - rs_body, disc_zc])
        rotate([-90, 0, 0])               // локальный +Z -> +Y
            rotate([0, 0, 180 / teeth_n - 90 - rs_angle])  // полшага — зуб во впадину; -90 — планка продолжает первую
                children();
}

module rosette_mated() {
    rosette_frame() rosette();
}

// Грань стыка на нижней стороне планки: поднята над столом на высоту гребней
bar_face_z = wave_depth - glue_gap;

// Система стыка на планке (в координатах планки, до поворота на -полшага):
// начало — в начале нахлёста, локальная Y — к концу планки, X — по ширине.
module bar_joint_frame0() {
    translate([rs_bar_len - lap_len, 0, 0])
        rotate([0, 0, -90])     // локальный +Y -> +X планки
            children();
}

// Попугай, приклеенный к планке (в координатах rosette()): спина ложемента (z = 0)
// на грани стыка, попугай — под планкой (сторона, противоположная зубьям), y = 0 — к диску
module parrot_on_bar() {
    rotate([0, 0, -180 / teeth_n])
        bar_joint_frame0()
            translate([0, 0, bar_face_z])
                rotate([0, 180, 0])
                    children();
}

// Неподвижная половина: планка с шарниром, средняя проушина петли, бочонок болта в ухе
module half_fixed() {
    difference() {
        union() {
            half_body(ear_h_fixed);
            hinge_lobe(-hinge_w / 2, hinge_w / 2);
            bar();
            bar_disc();
        }
        // посадочное отверстие
        translate([0, -split_gap / 2, 0])
            cylinder(r = r_in, h = width + 2, center = true);
        // отверстие под болт M6 в диске — сквозь диск и заходящий на него конец планки
        translate([0, bar_y0 - tooth_h - 1, disc_zc])
            rotate([-90, 0, 0])
                cylinder(d = bolt_hole, h = tooth_h + bar_t + 2);
        // место под проушины откидной половины
        for (s = [-1, 1])
            hinge_relief(s > 0 ? hinge_w / 2 : -width / 2 - 1, s > 0 ? width / 2 + 1 : -hinge_w / 2);
        // ось петли (печатается с поддержками)
        translate([-hinge_x, -split_gap / 2, 0])
            cylinder(d = screw_hole, h = hinge_w + 2, center = true);
        // посадочное отверстие бочонка: вдоль всего уха, бочонок заводится с торца
        translate([latch_x, barrel_y, 0])
            cylinder(d = barrel_d + barrel_fit, h = width + 2, center = true);
        // паз под болт: открыт к разъёму и наружу, чтобы болт откидывался
        translate([latch_x - latch_slot / 2, -1, -latch_slot / 2])
            cube([latch_end - latch_x + latch_slot / 2 + 1, barrel_y + 1, latch_slot]);
        // паз над бочонком: заводится головка, доступ шестигранника;
        // расширен в сторону кольца — головка уходит туда, когда болт откидывается
        translate([latch_x, barrel_y, 0])
            for (a = [0 : 5 : latch_swing])
                rotate(a)
                    translate([-head_slot / 2, 0, -head_slot / 2])
                        cube([head_slot, ear_h_fixed - barrel_y + 1, head_slot]);
        // остаток уха между расширенным пазом и кольцом
        translate([r_in - 2, ear_h_fixed - 2.5, -head_slot / 2])
            cube([latch_x - r_in + 2, 3.5, head_slot]);
    }
}

// Откидная половина: две крайние проушины петли, открытый паз под болт в ухе.
// webs — отламываемые стенки: при печати на торце держат мосты над пазами
module half_gate(webs = false) {
    difference() {
        union() {
            half_body(ear_h_gate);
            hinge_lobe(-width / 2, -hinge_w / 2 - hinge_gap);
            hinge_lobe(hinge_w / 2 + hinge_gap, width / 2);
        }
        translate([0, -split_gap / 2, 0])
            cylinder(r = r_in, h = width + 2, center = true);
        // место под среднюю проушину
        hinge_relief(-hinge_w / 2 - hinge_gap, hinge_w / 2 + hinge_gap);
        // паз под болт, открыт наружу
        translate([latch_x - latch_slot / 2, -1, -latch_slot / 2])
            cube([latch_end - latch_x + latch_slot / 2 + 1, ear_h_gate + 2, latch_slot]);
        // ось петли
        translate([-hinge_x, -split_gap / 2, 0])
            cylinder(d = screw_hole, h = width + 2, center = true);
        // потай снизу (на столе при печати)
        translate([-hinge_x, -split_gap / 2, -width / 2 + hinge_sink])
            cylinder(d1 = head_d, d2 = screw_hole, h = head_depth + eps);
        translate([-hinge_x, -split_gap / 2, -width / 2 - 1])
            cylinder(d = head_d, h = hinge_sink + 1 + eps);
        // втулка сверху
        translate([-hinge_x, -split_gap / 2, width / 2 + eps])
            mirror([0, 0, 1])
                cylinder(d = insert_d, h = insert_l + eps);
        translate([-hinge_x, -split_gap / 2, width / 2 + eps])
            mirror([0, 0, 1])
                cylinder(d1 = insert_d + 2 * insert_chamfer, d2 = insert_d, h = insert_chamfer + eps);
    }
    if (webs) {
        // стенка в пазу петли: снаружи проушины
        translate([-hinge_x - hinge_r + 0.3, -split_gap / 2 - 2, -hinge_w / 2 - hinge_gap - eps])
            cube([web_t, 4, hinge_w + 2 * hinge_gap + 2 * eps]);
        // стенка в пазу болта: у торца уха
        translate([latch_end - web_t - 0.5, 2, -latch_slot / 2 - eps])
            cube([web_t, ear_h_gate - 4, latch_slot + 2 * eps]);
    }
}

// Бочонок: ось Z, болт вдоль Y. Отверстие поперёк оси бочонка от y_top до y_bot
module barrel_hole(y_top, y_bot, d) {
    translate([0, y_top, 0])
        rotate([90, 0, 0])
            cylinder(d = d, h = y_top - y_bot);
}

// Бочонок в ухе: гнездо под головку со стороны +Y.
// Отверстия круглые — печатается лёжа на боку с поддержками
module barrel_head() {
    l = width - 0.4;
    difference() {
        cylinder(d = barrel_d, h = l, center = true);
        barrel_hole(barrel_d, -barrel_d, m5_hole);
        barrel_hole(barrel_d, head_seat, m5_head_d);
    }
}

// Бочонок в рычаге: гнездо под гайку со стороны -Y.
// Отверстия круглые — печатается лёжа на боку с поддержками
module barrel_nut() {
    l = lever_w - 0.4;
    difference() {
        cylinder(d = barrel_d, h = l, center = true);
        barrel_hole(barrel_d, -barrel_d, m5_hole);
        translate([0, nut_seat, 0])
            rotate([90, 0, 0])
                linear_extrude(barrel_d)
                    rotate(90)
                        circle(d = m5_nut_s / cos(30), $fn = 6);
    }
}

// Рычаг в закрытом положении: начало — ось бочонка, ручка к -X над кольцом,
// +Y — к уху. Открывается против часовой стрелки: эксцентрик проходит мёртвую точку
// и отпускает болт. Печатается плашмя (ось Z вертикально)
module lever() {
    difference() {
        linear_extrude(lever_w, center = true)
            union() {
                translate(cam_vec) circle(r = cam_r);
                hull() {
                    translate([-lever_l + lever_t / 2, handle_y1 - lever_t / 2]) circle(d = lever_t);
                    translate([0, handle_y1 - lever_t]) square([eps, lever_t]);
                }
            }
        cylinder(d = barrel_d + barrel_fit, h = lever_w + 2, center = true);
        // паз под болт: от закрытого положения до полного открытия
        linear_extrude(latch_slot + 0.4, center = true)
            for (a = [0 : 5 : lever_open])
                rotate(-a)
                    translate([-(latch_slot + 0.4) / 2, 0])
                        square([latch_slot + 0.4, cam_r + cam_e + 2]);
    }
}

// Неподвижная половина в положении для печати: верх планки и уха на столе (z = 0)
module print_fixed() {
    translate([0, 0, ear_h_fixed])
        rotate([-90, 0, 0])
            half_fixed();
}

// ===================================================================
// Попугай — коленвал (crankshaft.scad)
// Ложемент для двух трубок + прижимные крышки на винтах M3 во вплавляемых втулках
// ===================================================================
// --- Параметры ---
p_tube_d     = 11.5;  // внешний диаметр трубки (стенка 1.8)
p_tube_id    = 7.9;   // внутренний диаметр трубки — под него штуцеры ёмкости
p_clearance  = 0.3;   // зазор под печать (на диаметр)
p_length     = 110;   // длина ложемента вдоль трубок
p_tube_gap   = 9;     // расстояние между трубками: между ними втулка центрального винта верхней крышки
p_side_wall  = 4;     // боковая стенка снаружи пазов
p_depth_k    = 0.6;   // глубина паза в долях диаметра (0.5 = ровно половина)

// Отверстие под датчик (сбоку, в зоне крышки, до касания с трубкой)
p_sensor_d    = 28.3; // гнездо под торцевой поясок датчика
p_sensor_h1   = 4;    // высота пояска Ø p_sensor_d от торца датчика
p_sensor_d2   = 25.5; // дальше датчик тоньше: гнездо Ø25.5 без зазора — плотно обжимает датчик
p_sensor_h    = 17;   // высота датчика (от торца наружу)
                      // Торец датчика поясом лежит на полке вокруг ёмкости, серединой — на стенке ёмкости

// Ёмкость у датчика: трубка со стороны датчика разрезана, концы надеты на штуцеры ёмкости.
// Ёмкость лежит в гнезде ложемента и крышки, датчик торцом прижат к её стенке.
// Верх попугая — торец y = 0: нижний штуцер (+Y) — вход жидкости, верхний (-Y) — отвод в атмосферу
// (на него надет отрезок трубки, выходящий за торец корпуса).
// Ёмкость — диск соосно с датчиком (ось по X), штуцеры радиально по оси трубки.
// Диск по радиусу на p_v_shelf меньше пояска датчика: поясок упирается в полку корпуса вокруг гнезда.
// Печать — стенкой к датчику на столе: штуцеры лежат на столе, задняя стенка — круглый мост.
p_v_wall    = 1.0;   // стенка ёмкости (снаружи обливается эпоксидкой от протечек); стенка к датчику — та же
p_v_barb    = 1.0;   // ёрш: прибавка к p_tube_id на гребне
p_v_main_gap = 0;    // от внутренней стенки ёмкости до наружной поверхности магистральной трубки:
                     // 0 — стенка ёмкости вплотную к трубке, гнездо вскрывает паз (перемычки корпуса нет)
// глубина — от гребня ёрша штуцера (вровень с наружной стенкой, к датчику) до магистральной трубки
p_v_depth   = (p_tube_d + p_tube_gap) + (p_tube_id + p_v_barb) / 2 - p_tube_d / 2 - p_v_main_gap - 2 * p_v_wall;
p_sensor_grip = 5.9; // длина гнезда Ø p_sensor_d2 за пояском датчика (обжим датчика корпусом)
p_v_shelf   = 1;     // диск меньше пояска датчика по радиусу
p_v_d       = p_sensor_d - 2 * p_v_shelf;   // наружный диаметр диска
// полость и габарит: X — вдоль оси датчика, Y — вдоль трубки, Z — поперёк корпуса
p_v_in      = [p_v_depth, p_v_d - 2 * p_v_wall, p_v_d - 2 * p_v_wall];
p_v_clr     = 0.5;   // зазор ёмкости в гнезде (на сторону); со стороны датчика — 0: датчик упирается в стенку
p_v_floor   = 1.2;   // минимум материала корпуса под и над гнездом ёмкости
p_v_fit_l   = 10;    // длина штуцера (заходит в трубку)
p_v_fit_bore = 6;    // проходное отверстие штуцеров
p_v_barbs   = 2;     // число гребней ёрша
p_v_sleeve_l = 11;   // утолщение паза от ёмкости вниз (+Y): трубка, надетая на нижний штуцер, распёрта
p_v_sleeve_k = 1;    // прибавка к диаметру паза на утолщении

p_v_out = p_v_in + 2 * [p_v_wall, p_v_wall, p_v_wall];
// ёмкость максимально придвинута к магистральной трубке: наружная стенка (к датчику) вровень с гребнем
// ёрша штуцера — штуцер не выступает в сторону пояска датчика
p_v_in_face = p_v_out[0] - (p_tube_id + p_v_barb) / 2;   // от оси штуцеров до внутренней стенки ёмкости
// дно и крышка — по высоте ёмкости (ёмкость по Z симметрична относительно оси трубки)
p_base_h    = p_v_floor + p_v_clr + p_v_out[2] / 2 - (p_tube_d + p_clearance) / 2;  // толщина под трубкой

// Крышка
p_cover_len  = 12;    // длина концевых полос с ушами вдоль трубок (винты в ряд по их середине)
p_top_row_clear = 5;  // от края отверстия датчика до рядов винтов (верхнего и нижнего)
p_cover_top  = p_base_h;  // толщина крышки над трубкой — по высоте ёмкости
p_cover_gap  = 0.5;   // зазор между крышкой и ложементом — выбирается винтами, даёт прижим
p_cover_grow = 0.5;   // крышки толще вниз на эту величину: штуцер распирает трубки и зазор растёт;
                      // по чертежу зазор p_cover_gap - p_cover_grow, на распёртых трубках — ~p_cover_gap
p_slot_w     = 5;     // смотровая прорезь над магистральной трубкой — наблюдение уровня
p_slot_margin = 0;    // от прорези до концевых полос крышки: 0 — прорезь на одной линии с ушами угловых винтов
p_ear_w      = 9;     // ширина ушей под винты (с каждой стороны); 9 — стенки ~2.3 мм вокруг втулки

// Крепёж: винты M3x10 с потаем DIN 7991 + вплавляемые втулки M3 Ø4.4x4.
// Размеры отверстий, потая и гнёзд — общие параметры кронштейна (screw_hole, head_d,
// insert_d, insert_l, ...). Втулки — в ложементе, потай — в крышках.
p_screw_edge  = 5.5;  // от торцов крышки до осей винтов в ушах
// Крышка — цельная, по всей длине и контуру ложемента: концевые полосы с ушами поперёк обеих трубок
// (по 3 винта в ряд), ухо со стороны датчика через всю зону датчика. Над магистральной трубкой
// между полосами — смотровая прорезь p_slot_w.
// У датчика: ряд за датчиком — между трубками и в ухе со стороны датчика.
// Винта между трубками напротив датчика нет — на его месте ёмкость, придвинутая к магистральной трубке
p_screw_len   = 10;   // длина всех винтов (M3x10)
p_engage_min  = insert_l + 0.5;  // винт в разжатом положении — на всю втулку с запасом

// --- Производные ---
p_groove_d = p_tube_d + p_clearance;
p_pitch    = p_tube_d + p_tube_gap;             // шаг между осями трубок
p_width    = p_pitch + p_groove_d + 2 * p_side_wall;
p_width_c  = p_pitch + p_groove_d + 2 * p_ear_w;  // ширина в зоне крышки
p_height   = p_base_h + p_groove_d * p_depth_k;
p_axis_z   = p_base_h + p_groove_d / 2;         // высота осей трубок
p_cover_z0 = p_height + p_cover_gap - p_cover_grow;  // низ крышки (пазы под трубки остаются на месте)
p_cover_z1 = p_axis_z + p_groove_d / 2 + p_cover_top;  // верх крышки
p_screw_x  = p_pitch / 2 + p_groove_d / 2 + p_ear_w / 2;
p_sensor_x = p_pitch / 2 - p_v_in_face + p_v_out[0];  // торец датчика = наружная стенка ёмкости = полка-упор пояска
p_side_s   = max(p_width_c / 2, p_sensor_x + p_sensor_h1 + p_sensor_grip);  // край уха со стороны датчика
// ухо со стороны датчика: от торца ложемента (y = 0) через всю зону датчика
// датчик посередине между рядами винтов: от отверстия до верхнего и нижнего ряда — по p_top_row_clear
p_sensor_y = p_cover_len / 2 + p_top_row_clear + p_sensor_d / 2;  // центр отверстия по длине ложемента
p_top_rows = [p_cover_len / 2, p_sensor_y + p_sensor_d / 2 + p_top_row_clear];  // ряды винтов: в полосе и за датчиком
p_top_len  = p_top_rows[1] + p_screw_edge;
// утолщение паза под распёртую трубку у нижнего штуцера
p_sleeve_d  = p_groove_d + p_v_sleeve_k;
// внешний винт ряда за датчиком: если ряд попадает на утолщение — посередине между утолщением и краем уха
p_sleeve_hit = p_top_rows[1] + insert_rib / 2 > p_sensor_y + p_v_out[1] / 2
            && p_top_rows[1] - insert_rib / 2 < p_sensor_y + p_v_out[1] / 2 + p_v_sleeve_l;
p_screw_x2 = p_sleeve_hit ? (p_pitch / 2 + p_sleeve_d / 2 + p_width_c / 2) / 2 : p_screw_x;
p_top_screws = concat([for (x = [-p_screw_x, 0, p_screw_x]) [x, p_top_rows[0]]],
                      [[0, p_top_rows[1]], [p_screw_x2, p_top_rows[1]]]);
p_bot_y0   = p_length - p_cover_len;            // начало дальней концевой полосы
// дальняя полоса — 3 винта в ряд поперёк трубок: в ушах и центральный между трубками
p_bot_screws = [for (x = [-p_screw_x, 0, p_screw_x]) [x, p_length - p_cover_len / 2]];
p_slot_y0  = p_cover_len + p_slot_margin;       // смотровая прорезь по длине
p_slot_y1  = p_bot_y0 - p_slot_margin;
p_cover_t  = p_cover_z1 - p_cover_z0;          // толщина крышки под винтом
// ёмкость: по X и Z — на оси трубки, по Y — по центру датчика
p_v_x0   = p_pitch / 2;                          // ось штуцеров (= ось трубки со стороны датчика)
p_v_xc   = p_v_x0 - p_v_in_face + p_v_out[0] / 2;  // центр диска ёмкости по X
p_v_y0   = p_sensor_y - p_v_out[1] / 2;          // верхняя грань ёмкости (к торцу y = 0)
p_v_y1   = p_sensor_y + p_v_out[1] / 2;          // нижняя грань

// Глубина глухого гнезда под втулку: винт в разжатом положении проходит всю втулку,
// в сжатом — конец винта не упирается в дно
// Посадка головки (высота опоры головки над прижимаемой гранью): если деталь толще,
// чем позволяет длина винта, головка утапливается — над потаем колодец Ø head_d
function p_seat(t, gap) = min(t - head_sink, p_screw_len - gap - p_engage_min);
p_cover_seat = p_seat(p_cover_t, p_cover_gap);   // зазор на распёртых трубках; крышка 13.7 мм -> головка утоплена на ~8.7 мм
function p_socket_depth(seat) = max(insert_l + insert_extra, p_screw_len - seat + 0.5);
p_cover_socket = p_socket_depth(p_cover_seat);
assert(p_cover_seat >= head_depth + 1, "Головка утоплена слишком глубоко — под потаем не остаётся материала");
assert(p_cover_socket <= p_height - 1.5, "Гнездо под втулку крышки слишком глубокое для ложемента");
assert(p_sensor_x - bar_w / 2 >= 0.5, "Датчик упирается в планку кронштейна — уменьши p_v_depth или p_v_wall");
assert(p_ear_w / 2 - insert_rib / 2 >= 2, "Тонкая стенка вокруг втулки в ухе — увеличь p_ear_w");
assert(p_ear_w >= head_d + 1, "Потай не помещается в ухе крышки");
assert((p_pitch - p_groove_d) / 2 - insert_rib / 2 >= 2, "Тонкая стенка вокруг центральной втулки между трубками — увеличь p_tube_gap");
assert(p_v_main_gap >= 0, "Ёмкость давит магистральную трубку");
assert(p_v_out[0] > p_v_in_face + p_v_fit_bore / 2, "Ёмкость не накрывает канал штуцеров");
assert(p_v_d + 2 * p_v_clr < p_sensor_d, "Гнездо ёмкости шире пояска датчика — нет полки-упора");
assert(p_tube_id + p_v_barb <= p_groove_d - 1, "Ёрш штуцера с надетой трубкой не помещается в паз");
assert(p_v_y0 - p_v_fit_l >= 0 && p_v_y1 + p_v_fit_l < p_bot_y0, "Штуцеры не помещаются по длине ложемента");
assert(p_cover_len / 2 - insert_rib / 2 >= 2 && p_cover_len >= head_d + 2, "Концевая полоса коротка для втулок и потая");
assert(p_top_rows[0] + head_d / 2 + 1 <= p_sensor_y - p_sensor_d / 2 && p_top_rows[1] - head_d / 2 - 1 >= p_sensor_y + p_sensor_d / 2,
       "Ряды винтов у датчика задевают отверстие датчика");
assert(p_sensor_d2 < p_sensor_d && p_sensor_x + p_sensor_h1 < p_side_s - 1, "Ступень гнезда датчика не попадает в ложемент");
assert(p_top_len < p_bot_y0, "Ухо датчика наезжает на дальнюю полосу");
assert(p_slot_w < p_groove_d - 2, "Смотровая прорезь шире трубки");
assert(p_v_y1 + p_v_sleeve_l < p_bot_y0, "Утолщение паза наезжает на дальнюю полосу");
assert(p_pitch / 2 - p_sleeve_d / 2 - insert_rib / 2 >= 1.5, "Тонкая стенка между утолщением паза и центральной втулкой");
assert(p_screw_x2 - insert_rib / 2 - (p_pitch / 2 + p_sleeve_d / 2) >= 1.8 && p_width_c / 2 - p_screw_x2 - insert_rib / 2 >= 1.8,
       "Тонкая стенка вокруг втулки внешнего винта у утолщения");

// Гнездо под вплавляемую втулку: вход в z = 0, глубина depth в +Z (как на кронштейне)
module insert_socket(depth) {
    translate([0, 0, -eps])
        cylinder(d = insert_d, h = insert_l + insert_extra + eps);
    translate([0, 0, -eps])
        cylinder(d1 = insert_d + 2 * insert_chamfer, d2 = insert_d, h = insert_chamfer + eps);
    translate([0, 0, -eps])
        cylinder(d = screw_pass, h = depth + eps);
}

// Сквозное отверстие с потаем: прижимаемая грань z = 0, верх детали z = t,
// верх головки — на высоте seat (ниже t — головка утоплена в колодце Ø head_d)
module csk_hole(t, seat) {
    translate([0, 0, -1])
        cylinder(d = screw_hole, h = t + 2);
    translate([0, 0, seat - head_depth])
        cylinder(d1 = screw_hole, d2 = head_d, h = head_depth + eps);
    translate([0, 0, seat])
        cylinder(d = head_d, h = t - seat + 1);
}

// Ступенчатое гнездо датчика: поясок Ø p_sensor_d на p_sensor_h1 от торца, дальше Ø p_sensor_d2.
// Ступень гнезда держит поясок датчика и снаружи — датчик зажат между ней и трубкой
module sensor_hole() {
    translate([p_sensor_x, p_sensor_y, p_axis_z])
        rotate([0, 90, 0]) {
            translate([0, 0, -eps])
                cylinder(d = p_sensor_d, h = p_sensor_h1 + eps);
            cylinder(d = p_sensor_d2, h = p_side_s);
        }
}

// Сечение гнезда (2D в координатах x, z), вытянутое вдоль Y от y0 на длину l
module seat_slice(y0, l) {
    translate([0, y0, 0])
        rotate([-90, 0, 0])
            linear_extrude(l)
                mirror([0, 1])
                    children();
}

module seat_round_2d(x) {
    translate([x, p_axis_z]) circle(d = p_groove_d);
}

// Гнёзда трубок по всей длине ложемента (крышки вычитают их же).
// Трубка со стороны датчика у датчика разрезана — на этом участке её место занимает гнездо ёмкости
module grooves() {
    for (x = [-p_pitch / 2, p_pitch / 2])
        seat_slice(-1, p_length + 2) seat_round_2d(x);
    // утолщение под распёртую трубку на нижнем штуцере ёмкости
    seat_slice(p_v_y1 - 1, p_v_sleeve_l + 1)
        translate([p_v_x0, p_axis_z]) circle(d = p_sleeve_d);
}

// Гнездо ёмкости в ложементе и крышке: диск с зазором соосно с датчиком, со стороны датчика — без зазора
// (стенка ёмкости вровень с полкой-упором пояска датчика)
module vessel_pocket() {
    translate([p_v_x0 - p_v_in_face - p_v_clr, p_sensor_y, p_axis_z])
        rotate([0, 90, 0])
            cylinder(d = p_v_d + 2 * p_v_clr, h = p_v_out[0] + p_v_clr + eps);
}

// Штуцер-ёрш: от z = 0 (грань ёмкости) вдоль +Z на p_v_fit_l, гребни растут к основанию
module barb_fitting() {
    seg = p_v_fit_l / p_v_barbs;
    difference() {
        union() {
            cylinder(d = p_tube_id, h = p_v_fit_l);
            for (i = [0 : p_v_barbs - 1])
                translate([0, 0, i * seg])
                    cylinder(d1 = p_tube_id + p_v_barb, d2 = p_tube_id - 0.5, h = seg);
        }
        translate([0, 0, -1]) cylinder(d = p_v_fit_bore, h = p_v_fit_l + 2);
    }
}

// Ёмкость в рабочем положении (в координатах ложемента): диск, штуцеры вверх (-Y) и вниз (+Y)
// по оси трубки: снизу — вход жидкости, сверху — отвод в атмосферу
module vessel() {
    c = [p_v_x0, p_sensor_y, p_axis_z];    // ось штуцеров
    cd = [p_v_xc, p_sensor_y, p_axis_z];   // центр диска
    sag = p_v_d / 2 - sqrt(pow(p_v_d / 2, 2) - pow((p_tube_id + p_v_barb) / 2, 2));  // скругление обода под штуцером
    difference() {
        union() {
            translate(cd - [p_v_out[0] / 2, 0, 0]) rotate([0, 90, 0]) cylinder(d = p_v_d, h = p_v_out[0]);
            // штуцеры: основание на ободе, бобышка заполняет скругление обода
            for (m = [0, 1]) translate(c) mirror([0, m, 0]) {
                translate([0, -p_v_d / 2 + eps, 0]) rotate([90, 0, 0]) barb_fitting();
                translate([0, -p_v_d / 2 - eps, 0]) rotate([-90, 0, 0])
                    cylinder(d = p_tube_id + p_v_barb, h = sag + p_v_wall);
            }
        }
        translate(cd - [p_v_in[0] / 2, 0, 0]) rotate([0, 90, 0]) cylinder(d = p_v_in[1], h = p_v_in[0]);
        for (m = [0, 1]) translate(c) mirror([0, m, 0])
            translate([0, -p_v_d / 2 - 1, 0]) rotate([-90, 0, 0])
                cylinder(d = p_v_fit_bore, h = sag + p_v_wall + 2);
    }
}

// Ёмкость в положении для печати: стенкой к датчику на столе (штуцеры ложатся на стол)
module print_vessel() {
    translate([0, 0, p_v_out[0] / 2])
        rotate([0, 90, 0])
            translate(-[p_v_xc, p_sensor_y, p_axis_z])
                vessel();
}

// Контур ложемента и крышки в плане: тело + уши под винты (концевые полосы и ухо у датчика)
module p_footprint_2d() {
    translate([-p_width / 2, 0]) square([p_width, p_length]);
    translate([-p_width_c / 2, 0]) square([p_width_c, p_cover_len]);
    square([p_side_s, p_top_len]);
    translate([-p_width_c / 2, p_bot_y0]) square([p_width_c, p_cover_len]);
}

module cradle() {
    difference() {
        linear_extrude(p_height) p_footprint_2d();
        grooves();
        vessel_pocket();
        sensor_hole();
        // канавки волнового стыка в спине: от торца со стороны датчика на lap_len (+зазор на торец планки)
        translate([0, -1, 0])
            wave_strip(lap_len + glue_gap + 1);
        // втулки под винты крышек (вход сверху, вглубь по -Z)
        for (s = concat(p_top_screws, p_bot_screws))
            translate([s[0], s[1], p_height])
                mirror([0, 0, 1])
                    insert_socket(p_cover_socket);
    }
}

// Цельная крышка в рабочем положении (над ложементом)
module cover() {
    difference() {
        translate([0, 0, p_cover_z0])
            linear_extrude(p_cover_t) p_footprint_2d();
        grooves();
        vessel_pocket();
        sensor_hole();
        for (s = concat(p_top_screws, p_bot_screws))
            translate([s[0], s[1], p_cover_z0])
                csk_hole(p_cover_t, p_cover_seat);
        // смотровая прорезь над магистральной трубкой
        translate([-p_pitch / 2 - p_slot_w / 2, p_slot_y0, p_cover_z0 - 1])
            cube([p_slot_w, p_slot_y1 - p_slot_y0, p_cover_t + 2]);
    }
}

module parrot_assembly() {
    cradle();
    color("SteelBlue") cover();
    color("Khaki") vessel();
    %translate([p_sensor_x, p_sensor_y, p_axis_z]) rotate([0, 90, 0]) {
        cylinder(d = p_sensor_d - 0.5, h = p_sensor_h1);
        cylinder(d = p_sensor_d2, h = p_sensor_h);
    }
    %translate([-p_pitch / 2, -10, p_axis_z]) rotate([-90, 0, 0])
        cylinder(d = p_tube_d, h = p_length + 20);
    // трубка со стороны датчика разрезана и надета на штуцеры ёмкости (верхний отрезок — отвод в атмосферу)
    %translate([p_pitch / 2, -10, p_axis_z]) rotate([-90, 0, 0])
        cylinder(d = p_tube_d, h = p_v_y0 + 10);
    %translate([p_pitch / 2, p_v_y1, p_axis_z]) rotate([-90, 0, 0])
        cylinder(d = p_tube_d, h = p_length + 10 - p_v_y1);
}

// ===================================================================
// Вывод
// ===================================================================
if (part == "assembly") {
    color("orange") translate([0, split_gap / 2, 0]) half_fixed();
    color("steelblue") translate([0, -split_gap / 2, 0]) mirror([0, 1, 0]) half_gate();
    color("tomato") translate([latch_x, lever_y, 0]) lever();
    color("gold") translate([latch_x, split_gap / 2 + barrel_y, 0]) barrel_head();
    color("gold") translate([latch_x, lever_y, 0]) barrel_nut();
    // болт и шайба для наглядности
    %translate([latch_x, head_y, 0]) rotate([90, 0, 0]) cylinder(d = 5, h = m5_len);
    %translate([latch_x, -split_gap / 2 - ear_h_gate, 0]) rotate([90, 0, 0]) cylinder(d = washer_d, h = washer_t);
    translate([0, split_gap / 2, 0]) rosette_frame() {
        color("yellowgreen") rosette();
        parrot_on_bar() parrot_assembly();
    }
    // трубка для наглядности
    %translate([0, 0, -bar_len]) cylinder(d = tube_d, h = bar_len + disc_zc - disc_d / 2 - 5);  // трубка обрывается до диска
} else if (part == "print_clamp") {
    // неподвижная половина — планкой на стол, кольцо открыто вверх
    print_fixed();
    // откидная половина — стоя на торце (ось трубки вертикально), с отламываемыми стенками
    translate([r_out + latch_end + 15, 0, width / 2]) mirror([0, 1, 0]) half_gate(webs = true);
    // ответный диск с планкой — гребёнкой вверх, гнездо под головку болта снизу, планка вдоль Y
    translate([-(latch_end + disc_d / 2 + 10), 0, 0])
        rotate([0, 0, 90 + 180 / teeth_n]) rosette();
    // рычаг плашмя и бочонки на торце
    translate([115, 30, lever_w / 2]) lever();
    translate([105, 70, barrel_d / 2]) rotate([90, 0, 0]) barrel_head();
    translate([125, 70, barrel_d / 2]) rotate([-90, 0, 0]) barrel_nut();
} else if (part == "print_parrot") {
    cradle();
    // крышка перевёрнута плоским верхом на стол, рядом с ложементом
    translate([p_width_c / 2 + p_side_s + 10, 0, p_cover_z1])
        rotate([180, 0, 0])
            translate([0, -p_length, 0])
                cover();
    // ёмкость — стенкой к датчику на столе
    translate([-p_width_c / 2 - 15, p_sensor_y, 0]) print_vessel();
} else if (part == "fixed") {
    print_fixed();
} else if (part == "gate") {
    translate([0, 0, width / 2]) mirror([0, 1, 0]) half_gate(webs = true);
} else if (part == "lever") {
    translate([0, 0, lever_w / 2]) lever();
} else if (part == "barrel_head") {
    // на боку: ось болта вертикально, гнездо под головку вверх
    translate([0, 0, barrel_d / 2]) rotate([90, 0, 0]) barrel_head();
} else if (part == "barrel_nut") {
    // на боку: ось болта вертикально, гнездо под гайку вверх
    translate([0, 0, barrel_d / 2]) rotate([-90, 0, 0]) barrel_nut();
} else if (part == "rosette") {
    rotate([0, 0, 180 / teeth_n]) rosette();  // планка вдоль X
} else if (part == "cradle") {
    cradle();
} else if (part == "vessel") {
    print_vessel();
} else if (part == "cover") {
    // в положении для печати: плоским верхом на стол
    translate([0, 0, p_cover_z1]) rotate([180, 0, 0]) cover();
} else if (part == "joint") {
    // сечение поперёк планки: дно ложемента с канавками (синее) и планка с гребнями (зелёная)
    color("steelblue") difference() {
        translate([-bar_w / 2 - 3, 0]) square([bar_w + 6, 3]);
        wave_profile_2d();
    }
    color("yellowgreen") {
        translate([-bar_w / 2, -bar_t]) square([bar_w, bar_t]);
        wave_profile_2d(glue_gap);
    }
}
