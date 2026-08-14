// ============================================================
// Módulo: border.scad
// Bordas decorativas 2D — acompanham o contorno da placa
// ============================================================

use <base.scad>

// Largura total ocupada pela borda, medida da beirada da placa
// para dentro. Serve para descontar da área útil de texto.
function border_band(style, line_width, inset, gap) =
      (style == "none")   ? 0
    : (style == "double") ? inset + line_width * 2 + gap
    :                       inset + line_width;

// Um filete acompanhando o contorno, recuado `inset` da beirada.
module border_ring_2d(shape, diameter, width, height, corner_radius, inset, line_width) {
    difference() {
        offset(r = -inset)
        stamp_outline_2d(shape, diameter, width, height, corner_radius);

        offset(r = -(inset + line_width))
        stamp_outline_2d(shape, diameter, width, height, corner_radius);
    }
}

module stamp_border_2d(shape = "circular", style = "solid",
                       diameter = 25, width = 30, height = 20, corner_radius = 3,
                       line_width = 1.2, inset = 1.0, gap = 0.8, dashes = 24) {
    reach = max(diameter, width, height);

    if (style == "solid") {
        border_ring_2d(shape, diameter, width, height, corner_radius, inset, line_width);

    } else if (style == "double") {
        border_ring_2d(shape, diameter, width, height, corner_radius, inset, line_width);
        border_ring_2d(shape, diameter, width, height, corner_radius,
                       inset + line_width + gap, line_width);

    } else if (style == "dashed") {
        // Filete contínuo menos fendas radiais igualmente espaçadas.
        difference() {
            border_ring_2d(shape, diameter, width, height, corner_radius, inset, line_width);
            for (i = [0 : dashes - 1])
                rotate([0, 0, i * 360 / dashes])
                translate([0, -gap / 2])
                square([reach, gap]);
        }
    }
}
