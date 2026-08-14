// ============================================================
// Módulo: handle.scad
// Alças para carimbo de brigadeiro
// ============================================================

include <../carimbo.scad>

module stamp_handle_round(diameter, plate_height) {
    // Alça redonda tipo botão — ideal para brigadeiro
    handle_d = min(diameter * 0.55, handle_size);
    handle_h = handle_height;
    stem_h = 3;
    stem_d = handle_d * 0.4;
    
    // Haste de conexão
    translate([0, 0, plate_height])
    cylinder(h = stem_h, r1 = stem_d / 2, r2 = handle_d * 0.35, $fn = 40);
    
    // Botão (alça)
    translate([0, 0, plate_height + stem_h])
    cylinder(h = handle_h, r1 = handle_d * 0.35, r2 = handle_d / 2, $fn = 40);
    
    // Arredondamento do topo
    translate([0, 0, plate_height + stem_h + handle_h])
    sphere(r = handle_d * 0.45, $fn = 40);
}

module stamp_handle_flat(diameter, plate_height) {
    // Alça plana tipo disco — baixa, minimalista
    handle_d = min(diameter * 0.6, handle_size);
    handle_h = handle_height;
    stem_h = 2;
    stem_d = handle_d * 0.3;
    
    translate([0, 0, plate_height])
    cylinder(h = stem_h, r = stem_d / 2, $fn = 30);
    
    translate([0, 0, plate_height + stem_h])
    cylinder(h = handle_h, r = handle_d / 2, $fn = 40);
    
    // Chanfro
    translate([0, 0, plate_height + stem_h + handle_h])
    cylinder(h = 1, r1 = handle_d / 2, r2 = handle_d / 2 - 1, $fn = 40);
}

module stamp_handle_t(diameter, plate_height) {
    // Alça em T — ergonômica
    stem_h = 5;
    stem_d = diameter * 0.2;
    bar_w = min(diameter * 0.55, handle_size);
    bar_h = handle_height;
    bar_d = 6;
    
    translate([0, 0, plate_height])
    cylinder(h = stem_h, r = stem_d / 2, $fn = 30);
    
    translate([0, 0, plate_height + stem_h])
    rotate([90, 0, 0])
    cylinder(h = bar_w, r = bar_d / 2, center = true, $fn = 30);
    
    // Arredondamento das pontas da barra
    for (x = [-bar_w/2, bar_w/2]) {
        translate([x, 0, plate_height + stem_h])
        sphere(r = bar_d / 2, $fn = 20);
    }
}

module stamp_handle_crown(diameter, plate_height) {
    // Alça coroa — decorativa, estilo vintage
    handle_d = min(diameter * 0.5, handle_size);
    handle_h = handle_height;
    stem_h = 3;
    crown_points = 8;
    
    translate([0, 0, plate_height])
    cylinder(h = stem_h, r = handle_d * 0.3, $fn = 30);
    
    // Corpo da coroa
    translate([0, 0, plate_height + stem_h])
    cylinder(h = handle_h, r = handle_d / 2, $fn = 40);
    
    // Pontos decorativos ao redor
    for (i = [0 : crown_points - 1]) {
        angle = i * 360 / crown_points;
        r = handle_d / 2 + 1.5;
        x = r * cos(angle);
        y = r * sin(angle);
        
        translate([x, y, plate_height + stem_h + handle_h / 2])
        sphere(r = 2, $fn = 15);
    }
}