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
// 4. Imprima em 3D com filamento PLA/PETG
// ============================================================

// =================================================================
// PARÂMETROS DO USUÁRIO — Edite à vontade!
// =================================================================

// ---- Texto do carimbo ----
// Lista de linhas. Ex: ["FELIZ", "ANIVERSÁRIO"] ou ["RAMIRO"]
text_lines = ["BRIGADEIRO", "2024"];

// Fonte (use o nome exato instalado no seu sistema)
font_name = "Arial:style=Bold";

// Tamanho da fonte
font_size = 6;

// Altura do relevo do texto (mm)
emboss_height = 1.0;

// ---- Forma da placa ----
// "circular" ou "rectangular"
plate_shape = "circular";

// Diâmetro do carimbo (mm) — para formato circular
plate_diameter = 25;

// Largura e altura — para formato retangular
plate_width = 30;
plate_height_rect = 20;
corner_radius = 3;  // Cantos arredondados (mm)

// ---- Borda ----
// "solid", "dashed", "double"
border_type = "solid";
border_width = 2.5;

// ---- Alça ----
// "round", "flat", "t", "crown"
handle_type = "round";

// Tamanho da alça (mm) — diâmetro máximo
handle_size = 15;

// Altura da alça (mm)
handle_height = 5;

// ---- Placa (base) ----
// Espessura total da placa (mm)
plate_thickness = 3;

// Profundidade do rebaixo para o relevo (mm)
emboss_recess = 0.5;

// ---- Visualização ----
// "final" = carimbo completo (alça + placa + relevo)
// "plate_only" = só a placa (útil para verificar o texto)
view_mode = "final"; // [final, plate_only]

// =================================================================
// FIM DOS PARÂMETROS — Não edite abaixo salvo se souber o que faz
// =================================================================

// Carregar módulos
use <modules/base.scad>;
use <modules/text.scad>;
use <modules/border.scad>;
use <modules/handle.scad>;

// Montagem principal
module carimbo_brigadeiro() {
    if (plate_shape == "circular") {
        // Placa circular
        stamp_plate(
            diameter = plate_diameter,
            text_lines = text_lines,
            border_width = border_width,
            border_radius = corner_radius,
            plate_height = plate_thickness,
            emboss_depth = emboss_recess
        );
        
        // Alça (se view_mode for "final")
        if (view_mode == "final") {
            if (handle_type == "round") {
                stamp_handle_round(plate_diameter, plate_thickness);
            } else if (handle_type == "flat") {
                stamp_handle_flat(plate_diameter, plate_thickness);
            } else if (handle_type == "t") {
                stamp_handle_t(plate_diameter, plate_thickness);
            } else if (handle_type == "crown") {
                stamp_handle_crown(plate_diameter, plate_thickness);
            }
        }
    } else if (plate_shape == "rectangular") {
        // Placa retangular
        stamp_plate_rect(
            width = plate_width,
            height = plate_height_rect,
            text_lines = text_lines,
            border_width = border_width,
            corner_radius = corner_radius,
            plate_height = plate_thickness,
            emboss_depth = emboss_recess
        );
        
        // Alça
        if (view_mode == "final") {
            if (handle_type == "round") {
                stamp_handle_round(min(plate_width, plate_height_rect), plate_thickness);
            } else if (handle_type == "flat") {
                stamp_handle_flat(min(plate_width, plate_height_rect), plate_thickness);
            } else if (handle_type == "t") {
                stamp_handle_t(min(plate_width, plate_height_rect), plate_thickness);
            } else if (handle_type == "crown") {
                stamp_handle_crown(min(plate_width, plate_height_rect), plate_thickness);
            }
        }
    }
}

// Renderizar
carimbo_brigadeiro();