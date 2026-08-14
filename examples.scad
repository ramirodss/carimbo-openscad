// ============================================================
// Exemplos prontos para renderizar
// ============================================================
// Abra este arquivo, descomente UM exemplo e renderize (F6).
//
// `use` importa o módulo carimbo_brigadeiro() sem executar o
// carimbo padrão do arquivo principal — por isso dá para chamar
// aqui com os parâmetros que quiser, sem editar carimbo.scad.
// ============================================================

use <carimbo.scad>

$fa = 2;
$fs = 0.4;

// ============================================================
// Exemplo 1: Carimbo redondo "BRIGADEIRO"
// ============================================================
carimbo_brigadeiro(
    lines      = ["BRIGADEIRO", "FELIZ 2024"],
    size       = 6,
    diameter   = 34,
    border     = "solid",
    handle     = "round"
);

// ============================================================
// Exemplo 2: Carimbo retangular "OBRIGADO"
// ============================================================
/*
carimbo_brigadeiro(
    lines      = ["OBRIGADO"],
    size       = 7,
    shape      = "rectangular",
    width      = 28,
    height     = 16,
    border     = "double",
    handle     = "flat",
    grip_h     = 8
);
*/

// ============================================================
// Exemplo 3: Carimbo redondo "FESTA" com alça coroa
// ============================================================
/*
carimbo_brigadeiro(
    lines      = ["FESTA", "INFANTIL"],
    size       = 5,
    diameter   = 28,
    border     = "dashed",
    handle     = "crown"
);
*/

// ============================================================
// Exemplo 4: Mini carimbo "LOGO" retangular
// ============================================================
/*
carimbo_brigadeiro(
    lines      = ["LOGO"],
    size       = 6,
    shape      = "rectangular",
    width      = 22,
    height     = 14,
    corner_r   = 2,
    thickness  = 2.5,
    border     = "solid",
    handle     = "t",
    grip_h     = 14
);
*/

// ============================================================
// Exemplo 5: Texto em arco em volta do carimbo
// ============================================================
/*
carimbo_brigadeiro(
    lines      = ["ANA", "&", "LUÍS"],
    top_arc    = "CASAMENTO",
    bottom_arc = "2024",
    size       = 5,
    diameter   = 36,
    border     = "double",
    handle     = "round"
);
*/

// ============================================================
// Exemplo 6: Conferir a leitura do texto (sem espelhar, sem alça)
// ============================================================
/*
carimbo_brigadeiro(
    lines      = ["BRIGADEIRO", "2024"],
    diameter   = 25,
    mode       = "face_preview"
);
*/

// ============================================================
// Exemplo 7: Vários carimbos na mesma mesa de impressão
// ============================================================
/*
nomes = ["ANA", "BRUNO", "CARLA", "DIOGO"];
for (i = [0 : len(nomes) - 1])
    translate([i * 30, 0, 0])
    carimbo_brigadeiro(lines = [nomes[i]], diameter = 26, handle = "flat", grip_h = 8);
*/
