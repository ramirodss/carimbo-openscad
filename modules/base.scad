// ============================================================
// Módulo: base.scad
// Base do carimbo — placa com o relevo do texto
// ============================================================

include <../carimbo.scad>

module stamp_plate(diameter, text_lines, border_width, border_radius, plate_height, emboss_depth) {
    // Placa circular do carimbo
    difference() {
        // Base da placa
        cylinder(h = plate_height, r = diameter / 2, $fn = 80);
        
        // Rebaixo para o relevo
        if (emboss_depth > 0) {
            translate([0, 0, plate_height - emboss_depth])
            cylinder(h = emboss_depth + 0.1, r = (diameter / 2) - border_width, $fn = 80);
        }
    }
    
    // Texto em relevo na placa
    stamp_text(text_lines, diameter, border_width, plate_height - emboss_depth);
    
    // Borda decorativa
    stamp_border(diameter, border_width, border_radius, plate_height, emboss_depth);
}

module stamp_plate_rect(width, height, text_lines, border_width, corner_radius, plate_height, emboss_depth) {
    // Placa retangular com cantos arredondados
    difference() {
        minkowski() {
            cube([width - corner_radius * 2, height - corner_radius * 2, plate_height]);
            cylinder(r = corner_radius, h = 0.01, $fn = 30);
        }
        
        if (emboss_depth > 0) {
            inner_w = width - border_width * 2 - corner_radius * 2;
            inner_h = height - border_width * 2 - corner_radius * 2;
            translate([0, 0, plate_height - emboss_depth])
            minkowski() {
                cube([inner_w < 1 ? 1 : inner_w, inner_h < 1 ? 1 : inner_h, emboss_depth + 0.1]);
                cylinder(r = corner_radius, h = 0.01, $fn = 30);
            }
        }
    }
    
    // Texto em relevo
    stamp_text_rect(text_lines, width, height, border_width, plate_height - emboss_depth);
    
    // Borda
    stamp_border_rect(width, height, border_width, corner_radius, plate_height, emboss_depth);
}