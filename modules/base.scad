// ============================================================
// Módulo: base.scad
// Contorno 2D da placa e corpo sólido do carimbo
// ============================================================
//
// SISTEMA DE COORDENADAS DO PROJETO (z = 0 é a mesa da impressora):
//
//   z = 0 .............. face de carimbo (relevo encosta no papel)
//   z = relief_height .. face inferior da placa
//   z = relief + esp. .. topo da placa / base da alça
//
// Assim o carimbo imprime com a face para baixo (detalhe perfeito
// contra o vidro da mesa) e a alça crescendo para cima, sem suportes.
// ============================================================

// Contorno 2D da placa. É a referência única usada pela placa,
// pela borda e pelo cálculo da área útil de texto.
module stamp_outline_2d(shape = "circular", diameter = 25, width = 30, height = 20, corner_radius = 3) {
    if (shape == "rectangular") {
        r = max(0.01, min(corner_radius, min(width, height) / 2 - 0.01));
        offset(r = r)
        square([width - 2 * r, height - 2 * r], center = true);
    } else {
        circle(d = diameter);
    }
}

// Corpo sólido da placa, posicionado acima do relevo.
module stamp_plate(shape = "circular", diameter = 25, width = 30, height = 20,
                   corner_radius = 3, thickness = 3, relief_height = 1) {
    translate([0, 0, relief_height])
    linear_extrude(height = thickness)
    stamp_outline_2d(shape, diameter, width, height, corner_radius);
}

// Menor dimensão da placa — usada para dimensionar a alça.
function plate_min_dim(shape, diameter, width, height) =
    (shape == "rectangular") ? min(width, height) : diameter;
