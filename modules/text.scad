// ============================================================
// Módulo: text.scad
// Texto 2D do carimbo (reto e em arco) + cálculo de encaixe
// ============================================================
//
// Todo o texto é gerado em 2D. Quem extruda (e espelha) é o
// arquivo principal, para que relevo e borda saiam como um único
// sólido com a mesma altura.
// ============================================================

// ------------------------------------------------------------
// Métrica de fonte
// ------------------------------------------------------------
// O OpenSCAD não sabe medir texto, então carregamos uma tabela de
// larguras. Os valores são o avanço de cada glifo dividido por
// `size`, medidos em Liberation Sans Bold — que é metricamente
// compatível com Arial Bold e Helvetica Bold, as fontes mais
// usadas em carimbo. Para outras fontes ajuste `width_factor`.
//
// Lembre que no OpenSCAD `size` é a altura acima da linha de base
// (~altura de caixa alta), não o corpo em ems: por isso os valores
// passam de 1.0 em letras largas.
GLYPH_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;!?-+*/&%#@'\"()[]ÁÀÃÂÉÊÍÓÔÕÚÇ";
GLYPH_WIDTHS = [
    0.979, 0.979, 0.979, 0.979, 0.905, 0.829, 1.055, 0.979, 0.377, 0.754, 0.979, 0.829,
    1.130, 0.979, 1.055, 0.905, 1.055, 0.979, 0.905, 0.829, 0.979, 0.905, 1.280, 0.905,
    0.905, 0.829, 0.754, 0.829, 0.754, 0.829, 0.754, 0.452, 0.829, 0.829, 0.377, 0.377,
    0.754, 0.377, 1.206, 0.829, 0.829, 0.829, 0.829, 0.528, 0.754, 0.452, 0.829, 0.754,
    1.055, 0.754, 0.754, 0.678, 0.754, 0.754, 0.754, 0.754, 0.754, 0.754, 0.754, 0.754,
    0.754, 0.754, 0.377, 0.377, 0.377, 0.452, 0.452, 0.452, 0.829, 0.452, 0.792, 0.528,
    0.377, 0.979, 1.206, 0.754, 1.323, 0.323, 0.643, 0.452, 0.452, 0.452, 0.452, 0.979,
    0.979, 0.979, 0.979, 0.905, 0.905, 0.377, 1.055, 1.055, 1.055, 0.979, 0.979
];

// Largura de um caractere, em múltiplos de `size`.
function glyph_width(c, fallback = 0.9) =
    let (i = search(c, GLYPH_CHARS))
    len(i) > 0 ? GLYPH_WIDTHS[i[0]] : fallback;

function sum_glyph_widths(s, fallback, n) =
    n <= 0 ? 0 : sum_glyph_widths(s, fallback, n - 1) + glyph_width(s[n - 1], fallback);

// Largura de uma linha de texto, em mm.
function est_text_width(s, size, fallback = 0.9, factor = 1.0) =
    size * factor * sum_glyph_widths(s, fallback, len(s));

// Uma linha ocupa verticalmente `size`; o passo entre linhas é
// size * line_spacing.
function est_block_height(lines, size, line_spacing) =
    len(lines) == 0 ? 0 : (len(lines) - 1) * size * line_spacing + size;

// Distância do centro do bloco até a borda mais afastada da linha i.
function line_ymax(i, n, size, line_spacing) =
    let (
        h  = (n - 1) * size * line_spacing + size,
        yc = h / 2 - size / 2 - i * size * line_spacing
    )
    abs(yc) + size / 2;

// Fator de escala para o bloco de texto caber na área útil.
// Retorna 1 quando já cabe — nunca aumenta o texto.
//
// No círculo o limite é avaliado linha a linha: o canto de uma
// linha em (w/2, ymax) precisa ficar dentro do raio útil. Isso é
// bem menos conservador que usar a diagonal do bloco inteiro, e
// aproveita que as linhas centrais podem ser mais largas.
function text_fit_scale(lines, size, line_spacing, fallback, factor,
                        shape, inner_d, inner_w, inner_h) =
    let (n = len(lines))
    n == 0 ? 1
    : (shape == "rectangular")
        ? min(concat(
              [1, inner_h / est_block_height(lines, size, line_spacing)],
              [for (i = [0 : n - 1])
                  let (w = est_text_width(lines[i], size, fallback, factor))
                  w > 0 ? inner_w / w : 1]))
        : min(concat(
              [1],
              [for (i = [0 : n - 1])
                  let (
                      w  = est_text_width(lines[i], size, fallback, factor),
                      ym = line_ymax(i, n, size, line_spacing),
                      d  = sqrt(w * w / 4 + ym * ym)
                  )
                  d > 0 ? (inner_d / 2) / d : 1]));

// ------------------------------------------------------------
// Geometria
// ------------------------------------------------------------

// Bloco de texto centralizado em (0,0).
module stamp_text_2d(lines = [], font = "Liberation Sans:style=Bold",
                     size = 6, line_spacing = 1.35) {
    n = len(lines);
    if (n > 0) {
        lh = size * line_spacing;
        y0 = (n - 1) * lh / 2;
        for (i = [0 : n - 1])
            translate([0, y0 - i * lh])
            text(lines[i], font = font, size = size,
                 halign = "center", valign = "center", $fn = 32);
    }
}

// Texto em arco. Cada caractere é posicionado pelo comprimento de
// arco que ele realmente ocupa, então a palavra sai com
// espaçamento uniforme em qualquer raio.
//
//   center_angle = 90  -> arco superior (flip = false)
//   center_angle = 270 -> arco inferior (flip = true)
module stamp_text_arc_2d(txt = "", radius = 10, size = 5,
                         font = "Liberation Sans:style=Bold",
                         center_angle = 90, fallback = 0.9, factor = 1.0,
                         flip = false) {
    n = len(txt);
    total = est_text_width(txt, size, fallback, factor);

    if (n > 0 && radius > 0) {
        // Grau por milímetro de arco no raio pedido
        deg = 180 / (PI * radius);

        for (i = [0 : n - 1]) {
            before = size * factor * sum_glyph_widths(txt, fallback, i);
            w      = size * factor * glyph_width(txt[i], fallback);
            offset = -total / 2 + before + w / 2;   // mm ao longo do arco

            a = flip ? center_angle + offset * deg
                     : center_angle - offset * deg;

            translate([radius * cos(a), radius * sin(a)])
            rotate(flip ? a + 90 : a - 90)
            text(txt[i], font = font, size = size,
                 halign = "center", valign = "center", $fn = 32);
        }
    }
}
