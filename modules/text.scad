// ============================================================
// Módulo: text.scad
// Renderização de texto para carimbos de brigadeiro
// ============================================================

include <../carimbo.scad>

module stamp_text(lines, diameter, border_width, z_height) {
    // Texto centralizado em uma placa circular
    num_lines = len(lines);
    line_height = font_size * 1.4;
    total_height = (num_lines - 1) * line_height;
    start_y = total_height / 2;
    
    for (i = [0 : num_lines - 1]) {
        line = lines[i];
        y_pos = start_y - i * line_height;
        
        translate([0, y_pos, z_height])
        linear_extrude(height = emboss_height)
        text(
            text = line,
            font = font_name,
            size = font_size,
            halign = "center",
            valign = "center"
        );
    }
}

module stamp_text_arc(lines, diameter, border_width, z_height, arc_angle = 180) {
    // Texto em arco (para bordas superiores/inferiores)
    // Útil para "FELIZ ANIVERSÁRIO" em volta do carimbo
    line = lines[0];
    r = diameter / 2 - border_width - font_size;
    num_chars = len(line);
    
    if (num_chars > 0) {
        angle_step = arc_angle / (num_chars - 1);
        start_angle = -arc_angle / 2;
        
        for (i = [0 : num_chars - 1]) {
            angle = start_angle + i * angle_step;
            x = r * cos(angle);
            y = r * sin(angle);
            
            translate([x, y, z_height])
            rotate([0, 0, angle - 90])
            linear_extrude(height = emboss_height)
            text(
                text = line[i],
                font = font_name,
                size = font_size * 0.8,
                halign = "center",
                valign = "center"
            );
        }
    }
    
    // Se tiver segunda linha, coloca reta no centro
    if (len(lines) > 1) {
        center_lines = [for (i = [1 : len(lines) - 1]) lines[i]];
        stamp_text(center_lines, diameter - border_width * 4, border_width, z_height);
    }
}

module stamp_text_rect(lines, width, height, border_width, z_height) {
    // Texto centralizado em placa retangular
    num_lines = len(lines);
    line_height = font_size * 1.4;
    total_height = (num_lines - 1) * line_height;
    start_y = total_height / 2;
    
    for (i = [0 : num_lines - 1]) {
        line = lines[i];
        y_pos = start_y - i * line_height;
        
        translate([0, y_pos, z_height])
        linear_extrude(height = emboss_height)
        text(
            text = line,
            font = font_name,
            size = font_size,
            halign = "center",
            valign = "center"
        );
    }
}