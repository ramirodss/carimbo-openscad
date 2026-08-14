// ============================================================
// Carimbo de Brigadeiro — Gerador Paramétrico em OpenSCAD
// ============================================================
// Autor: Ramiro Silva (ramirodss)
// Licença: MIT
//
// COMO USAR:
// 1. Abra este arquivo no OpenSCAD
// 2. Ajuste os parâmetros na seção "Parâmetros do Usuário"
// 3. Renderize (F6) e exporte como STL (F7)
// 4. Imprima com a FACE DO CARIMBO PARA BAIXO (é como o modelo
//    já vem orientado) — sem suportes
// ============================================================
//
// ORIENTAÇÃO DO MODELO
//
//   ┌──────────┐   <- alça (topo, +Z)
//   │  placa   │
//   ▀▀  ▀▀▀ ▀▀     <- relevo do texto, z = 0, encosta na mesa
//
// Como a face já nasce virada para BAIXO, o texto NÃO é espelhado:
// pressionando o carimbo para baixo, a marca sai legível. Só é
// preciso espelhar (mirror_text) se você virar o modelo de cabeça
// para baixo no fatiador para imprimir com a face para cima.
// ============================================================

// =================================================================
// PARÂMETROS DO USUÁRIO — Edite à vontade!
// =================================================================

// ---- Texto do carimbo ----
// Linhas centrais. Ex: ["FELIZ", "ANIVERSÁRIO"] ou ["RAMIRO"]
text_lines = ["BRIGADEIRO", "2024"];

// Texto curvo nas bordas (só no formato circular). "" = desligado
arc_top_text = "";
arc_bottom_text = "";

// Fonte (use o nome exato instalado no seu sistema).
// "Liberation Sans:style=Bold" existe em qualquer instalação do
// OpenSCAD. No Windows/Mac também vale "Arial:style=Bold".
font_name = "Liberation Sans:style=Bold";

// Tamanho da fonte (mm). É um teto: se não couber, o texto é
// reduzido automaticamente (veja auto_fit).
font_size = 6;

// Espaçamento entre linhas, em múltiplos do corpo da fonte
line_spacing = 1.35;

// Reduz o texto automaticamente até caber dentro da borda
auto_fit = true;

// O encaixe usa uma tabela de larguras de glifo medida em
// Liberation Sans Bold (compatível com Arial/Helvetica Bold).
// Para uma fonte mais estreita ou mais larga, corrija aqui:
// 0.9 numa condensada, 1.1 numa bem larga.
width_factor = 1.0;

// Largura assumida para caracteres fora da tabela (emojis,
// símbolos, alfabetos não latinos), em múltiplos de font_size.
glyph_width_fallback = 0.9;

// Folga entre a borda e o texto (mm)
text_margin = 1.0;

// ---- Relevo ----
// Altura do relevo que encosta no papel/docinho (mm).
// 0.8–1.2 mm funciona bem; abaixo de 0.5 mm a marca some.
relief_height = 1.0;

// Espelha o relevo. Deixe DESLIGADO: o modelo já sai na orientação
// de uso (face para baixo) e a marca fica legível. Ligue só se for
// virar o carimbo no fatiador para imprimir com a face para cima.
mirror_text = false;

// ---- Forma da placa ----
// "circular" ou "rectangular"
plate_shape = "circular";

// Diâmetro do carimbo (mm) — formato circular
plate_diameter = 30;

// Largura e altura (mm) — formato retangular
plate_width = 30;
plate_height_rect = 20;

// Cantos arredondados (mm) — formato retangular
corner_radius = 3;

// Espessura da placa (mm)
plate_thickness = 3;

// Margem da beirada quando border_type = "none" (mm)
edge_margin = 1.5;

// ---- Borda ----
// "none", "solid", "dashed", "double"
border_type = "solid";

// Espessura do filete da borda (mm). Menos de 0.8 mm não imprime bem.
border_width = 1.2;

// Recuo da borda em relação à beirada da placa (mm)
border_inset = 1.0;

// Vão entre os dois filetes (double) ou entre os traços (dashed) (mm)
border_gap = 0.8;

// Quantidade de traços na borda tracejada
dash_count = 24;

// ---- Alça ----
// "round", "flat", "t", "crown"
handle_type = "round";

// Largura máxima da alça (mm). É limitada ao tamanho da placa.
handle_size = 14;

// Altura total da alça (mm)
handle_height = 15;

// ---- Visualização ----
// "final"        = carimbo completo, pronto para exportar
// "plate_only"   = placa + relevo, sem alça
// "face_preview" = placa + relevo sempre sem espelhar (para conferir
//                  a leitura mesmo com mirror_text ligado)
view_mode = "final"; // [final, plate_only, face_preview]

// Suavidade das curvas
$fa = 2;
$fs = 0.4;

// =================================================================
// FIM DOS PARÂMETROS — Não edite abaixo salvo se souber o que faz
// =================================================================

use <modules/base.scad>
use <modules/text.scad>
use <modules/border.scad>
use <modules/handle.scad>

// A marca que o carimbo deixa, em 2D e sem espelhar.
// É a fonte única do relevo: carimbo_brigadeiro() apenas extruda e
// espelha o que sai daqui. Também dá para exportar direto em SVG
// (openscad -o marca.svg -D 'x=carimbo_face_2d();').
module carimbo_face_2d(
    lines        = text_lines,
    top_arc      = arc_top_text,
    bottom_arc   = arc_bottom_text,
    font         = font_name,
    size         = font_size,
    spacing      = line_spacing,
    fit          = auto_fit,
    w_fallback   = glyph_width_fallback,
    w_factor     = width_factor,
    margin       = text_margin,
    shape        = plate_shape,
    diameter     = plate_diameter,
    width        = plate_width,
    height       = plate_height_rect,
    corner_r     = corner_radius,
    edge_gap     = edge_margin,
    border       = border_type,
    border_w     = border_width,
    border_edge  = border_inset,
    border_sep   = border_gap,
    dashes       = dash_count
) {
    // --- Área útil para o texto -------------------------------
    band  = border_band(border, border_w, border_edge, border_sep);
    inset = (border == "none") ? edge_gap : band + margin;

    has_arc  = (shape == "circular") && (top_arc != "" || bottom_arc != "");

    // Texto em arco: além de caber na faixa, cada arco precisa de um
    // limite de varredura, senão as pontas de um arco encontram as do
    // outro nas laterais da placa.
    arc_outer  = diameter / 2 - max(band, edge_gap) - margin;
    max_sweep  = (top_arc != "" && bottom_arc != "") ? 150 : 200;
    nominal    = size * 0.8;
    r_nominal  = max(0.1, arc_outer - nominal / 2);
    sweep_deg  = 180 / (PI * r_nominal);
    arc_fit    = min(1,
                     top_arc == ""    ? 1 : max_sweep / (est_text_width(top_arc,    nominal, w_fallback, w_factor) * sweep_deg),
                     bottom_arc == "" ? 1 : max_sweep / (est_text_width(bottom_arc, nominal, w_fallback, w_factor) * sweep_deg));
    arc_size = nominal * arc_fit;
    arc_r    = max(0.1, arc_outer - arc_size / 2);

    // O texto em arco come uma faixa em cima e embaixo
    arc_pad = has_arc ? (arc_size + margin) : 0;

    inner_d = max(1, diameter - 2 * inset - 2 * arc_pad);
    inner_w = max(1, width    - 2 * inset);
    inner_h = max(1, height   - 2 * inset);

    natural_fit = text_fit_scale(lines, size, spacing, w_fallback, w_factor,
                                 shape, inner_d, inner_w, inner_h);
    s = fit ? natural_fit : 1;
    eff_size = size * s;

    // --- Avisos ------------------------------------------------
    if (fit && natural_fit < 0.999)
        echo(str("[carimbo] Texto reduzido a ", round(natural_fit * 100),
                 "% — fonte efetiva ", eff_size, " mm."));
    if (!fit && natural_fit < 0.999)
        echo("[carimbo] AVISO: o texto passa da borda. Ligue auto_fit ou reduza font_size.");
    if (eff_size < 2.0)
        echo(str("[carimbo] AVISO: fonte efetiva de ", eff_size,
                 " mm — pode sumir na impressão. Aumente a placa."));
    if (border != "none" && border_w < 0.8)
        echo("[carimbo] AVISO: border_width < 0.8 mm é fino demais para imprimir.");
    if (has_arc && arc_fit < 0.999)
        echo(str("[carimbo] Texto em arco reduzido a ", round(arc_fit * 100),
                 "% — fonte efetiva ", arc_size, " mm."));

    stamp_border_2d(shape, border, diameter, width, height, corner_r,
                    border_w, border_edge, border_sep, dashes);

    stamp_text_2d(lines, font, eff_size, spacing);

    if (has_arc) {
        if (top_arc != "")
            stamp_text_arc_2d(top_arc, arc_r, arc_size, font, 90, w_fallback, w_factor, false);
        if (bottom_arc != "")
            stamp_text_arc_2d(bottom_arc, arc_r, arc_size, font, 270, w_fallback, w_factor, true);
    }
}

// Montagem principal.
// Todos os parâmetros são argumentos com valor padrão vindo das
// variáveis acima, então dá para chamar este módulo de outro
// arquivo (veja examples.scad) sem mexer neste.
module carimbo_brigadeiro(
    lines        = text_lines,
    top_arc      = arc_top_text,
    bottom_arc   = arc_bottom_text,
    font         = font_name,
    size         = font_size,
    spacing      = line_spacing,
    fit          = auto_fit,
    w_fallback   = glyph_width_fallback,
    w_factor     = width_factor,
    margin       = text_margin,
    relief       = relief_height,
    mirrored     = mirror_text,
    shape        = plate_shape,
    diameter     = plate_diameter,
    width        = plate_width,
    height       = plate_height_rect,
    corner_r     = corner_radius,
    thickness    = plate_thickness,
    edge_gap     = edge_margin,
    border       = border_type,
    border_w     = border_width,
    border_edge  = border_inset,
    border_sep   = border_gap,
    dashes       = dash_count,
    handle       = handle_type,
    grip_d       = handle_size,
    grip_h       = handle_height,
    mode         = view_mode
) {
    // Em "face_preview" não espelhamos, para dar para ler o texto
    do_mirror = (mode == "face_preview") ? false : mirrored;

    if (relief < 0.5)
        echo("[carimbo] AVISO: relief_height < 0.5 mm marca muito fraco.");

    // --- Relevo (face do carimbo, z = 0 .. relief) -------------
    // Sobe 0.01 mm a mais para sobrepor a placa em vez de encostar
    // (faces coincidentes deixam a união instável no CGAL).
    scale([do_mirror ? -1 : 1, 1, 1])
    linear_extrude(height = relief + 0.01)
    carimbo_face_2d(
        lines = lines, top_arc = top_arc, bottom_arc = bottom_arc,
        font = font, size = size, spacing = spacing, fit = fit,
        w_fallback = w_fallback, w_factor = w_factor, margin = margin,
        shape = shape, diameter = diameter, width = width, height = height,
        corner_r = corner_r, edge_gap = edge_gap, border = border,
        border_w = border_w, border_edge = border_edge,
        border_sep = border_sep, dashes = dashes);

    // --- Placa -------------------------------------------------
    stamp_plate(shape, diameter, width, height, corner_r, thickness, relief);

    // --- Alça --------------------------------------------------
    if (mode == "final") {
        gd = min(grip_d, plate_min_dim(shape, diameter, width, height) * 0.75);

        translate([0, 0, relief + thickness]) {
            if (handle == "round")      stamp_handle_round(gd, grip_h);
            else if (handle == "flat")  stamp_handle_flat(gd, grip_h);
            else if (handle == "t")     stamp_handle_t(gd, grip_h);
            else if (handle == "crown") stamp_handle_crown(gd, grip_h);
        }
    }
}

// Renderizar
carimbo_brigadeiro();
