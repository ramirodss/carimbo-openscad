// ============================================================
// Módulo: handle.scad
// Alças do carimbo
// ============================================================
//
// Todas as alças são construídas a partir de z = 0 e respeitam
// exatamente a altura total `h`. Quem posiciona no topo da placa
// é o arquivo principal.
//
// `d` é um teto: se a alça pedida não couber na altura `h` sem
// deformar, o diâmetro é reduzido (e a redução é avisada). Isso
// mantém `handle_height` como a altura real do modelo.
//
// Regra de projeto: nenhuma parede passa de 45° em relação à
// vertical, para imprimir sem suportes com a face do carimbo
// apoiada na mesa.
// ============================================================

// Meia esfera (cúpula) com a base plana em z = 0.
module dome(d = 10) {
    intersection() {
        sphere(d = d, $fn = 64);
        cylinder(h = d / 2 + 1, d = d + 1, $fn = 64);
    }
}

module grip_warn(d, d_max, name) {
    if (d_max < d)
        echo(str("[carimbo] Alça \"", name, "\" reduzida de ", d, " para ",
                 d_max, " mm para caber em handle_height. Aumente a altura ",
                 "se quiser a alça mais larga."));
}

// Botão redondo — pega em pinça, o formato mais confortável
// para carimbar docinho.
module stamp_handle_round(d = 14, h = 15) {
    // Proporções: pescoço 0.45d, base 0.85d, cúpula d.
    // Altura = 0.2d (concordância) + pescoço + 0.275d (ombro) + 0.5d
    min_neck = 1;
    d_max = max(3, (h - min_neck) / 0.975);
    grip_warn(d, d_max, "round");
    dd = min(d, d_max);

    neck_d     = dd * 0.45;
    base_d     = dd * 0.85;
    flare_h    = (base_d - neck_d) / 2;   // 45°
    shoulder_h = (dd - neck_d) / 2;       // 45°
    neck_h     = max(min_neck, h - flare_h - shoulder_h - dd / 2);

    hull() {
        cylinder(h = 0.01, d = base_d, $fn = 64);
        translate([0, 0, flare_h]) cylinder(h = 0.01, d = neck_d, $fn = 64);
    }

    translate([0, 0, flare_h])
    cylinder(h = neck_h + 0.01, d = neck_d, $fn = 64);

    translate([0, 0, flare_h + neck_h])
    hull() {
        cylinder(h = 0.01, d = neck_d, $fn = 64);
        translate([0, 0, shoulder_h]) dome(dd);
    }
}

// Disco baixo — minimalista, boa para carimbos pequenos.
module stamp_handle_flat(d = 16, h = 8) {
    chamfer  = min(1.5, max(0.5, h * 0.15));
    min_body = 1;
    d_max = max(3, (h - min_body - chamfer) / 0.25);
    grip_warn(d, d_max, "flat");
    dd = min(d, d_max);

    base_d  = dd * 0.5;
    flare_h = (dd - base_d) / 2;          // 45°
    body_h  = max(min_body, h - flare_h - chamfer);

    cylinder(h = flare_h, d1 = base_d, d2 = dd, $fn = 64);

    translate([0, 0, flare_h])
    cylinder(h = body_h, d = dd, $fn = 64);

    translate([0, 0, flare_h + body_h])
    cylinder(h = chamfer, d1 = dd, d2 = max(1, dd - 2 * chamfer), $fn = 64);
}

// Barra em T — a mais ergonômica para apertar com força.
module stamp_handle_t(d = 18, h = 15) {
    // Altura = 0.104d (concordância) + haste + 0.4d (barra)
    min_stem = 1.5;
    d_max = max(5, (h - min_stem) / 0.504);
    grip_warn(d, d_max, "t");
    dd = min(d, d_max);

    bar_d   = dd * 0.40;
    stem_d  = dd * 0.26;
    base_d  = stem_d * 1.8;
    flare_h = (base_d - stem_d) / 2;
    stem_h  = max(min_stem, h - flare_h - bar_d);
    bar_z   = flare_h + stem_h + bar_d / 2;
    end_off = max(0, dd / 2 - bar_d / 2);

    hull() {
        cylinder(h = 0.01, d = base_d, $fn = 48);
        translate([0, 0, flare_h]) cylinder(h = 0.01, d = stem_d, $fn = 48);
    }

    translate([0, 0, flare_h])
    cylinder(h = stem_h + 0.01, d = stem_d, $fn = 48);

    // A barra e a transição saem de um único hull: sem degraus e
    // sem paredes soltas.
    hull() {
        translate([0, 0, flare_h + stem_h]) cylinder(h = 0.01, d = stem_d, $fn = 48);
        translate([0, -end_off, bar_z]) sphere(d = bar_d, $fn = 40);
        translate([0,  end_off, bar_z]) sphere(d = bar_d, $fn = 40);
    }
}

// Coroa — decorativa, estilo vintage.
module stamp_handle_crown(d = 16, h = 15) {
    min_point = 2;
    body_h    = max(1.5, h * 0.5);
    d_max = max(4, (h - body_h - min_point) / 0.225);
    grip_warn(d, d_max, "crown");
    dd = min(d, d_max);

    base_d  = dd * 0.55;
    flare_h = (dd - base_d) / 2;          // 45°
    points  = 8;
    point_h = max(min_point, h - flare_h - body_h);
    point_d = min(point_h * 0.9, dd * PI / points * 0.85);

    cylinder(h = flare_h, d1 = base_d, d2 = dd, $fn = 64);

    translate([0, 0, flare_h])
    cylinder(h = body_h, d = dd, $fn = 64);

    for (i = [0 : points - 1])
        rotate([0, 0, i * 360 / points])
        translate([dd / 2 - point_d / 2, 0, flare_h + body_h - 0.01])
        cylinder(h = point_h, d1 = point_d, d2 = max(0.8, point_d * 0.25), $fn = 24);
}
