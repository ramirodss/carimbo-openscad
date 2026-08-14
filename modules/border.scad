// ============================================================
// Módulo: border.scad
// Bordas decorativas para carimbos de brigadeiro
// ============================================================

include <../carimbo.scad>

module stamp_border(diameter, border_width, border_radius, plate_height, emboss_depth) {
    // Borda circular simples — anel em relevo
    inner_r = (diameter / 2) - border_width;
    outer_r = diameter / 2;
    z = plate_height - emboss_depth;
    
    if (border_type == "solid") {
        // Anel sólido
        difference() {
            cylinder(h = emboss_height, r = outer_r, $fn = 80);
            cylinder(h = emboss_height, r = inner_r, $fn = 80);
        }
        
        translate([0, 0, z])
        difference() {
            cylinder(h = emboss_height, r = outer_r - 0.5, $fn = 80);
            cylinder(h = emboss_height, r = inner_r + 0.5, $fn = 80);
        }
    } else if (border_type == "dashed") {
        // Borda tracejada (pontinhos)
        num_dots = floor(inner_r * PI * 2 / 3);
        for (i = [0 : num_dots - 1]) {
            angle = i * 360 / num_dots;
            r = (outer_r + inner_r) / 2;
            x = r * cos(angle);
            y = r * sin(angle);
            
            translate([x, y, z])
            cylinder(h = emboss_height, r = 0.6, $fn = 12);
        }
    } else if (border_type == "double") {
        // Borda dupla
        for (r_offset = [0.8, border_width - 0.8]) {
            r = outer_r - r_offset;
            difference() {
                cylinder(h = emboss_height, r = r, $fn = 80);
                cylinder(h = emboss_height, r = r - 0.6, $fn = 80);
            }
            translate([0, 0, z])
            difference() {
                cylinder(h = emboss_height, r = r - 0.3, $fn = 80);
                cylinder(h = emboss_height, r = r - 0.9, $fn = 80);
            }
        }
    }
}

module stamp_border_rect(width, height, border_width, corner_radius, plate_height, emboss_depth) {
    // Borda retangular com cantos arredondados
    z = plate_height - emboss_depth;
    outer_w = width / 2;
    outer_h = height / 2;
    inner_w = outer_w - border_width;
    inner_h = outer_h - border_width;
    
    difference() {
        minkowski() {
            cube([width - corner_radius * 2, height - corner_radius * 2, emboss_height]);
            cylinder(r = corner_radius, h = 0.01, $fn = 30);
        }
        translate([0, 0, -0.01])
        minkowski() {
            cube([
                max(0, width - (border_width + corner_radius) * 2),
                max(0, height - (border_width + corner_radius) * 2),
                emboss_height + 0.02
            ]);
            cylinder(r = max(0.1, corner_radius - border_width / 2), h = 0.01, $fn = 30);
        }
    }
}