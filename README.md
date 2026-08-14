# 🍬 Carimbo de Brigadeiro — Gerador OpenSCAD

Gere carimbos personalizados para brigadeiros e docinhos com OpenSCAD.
Perfeito para festas, eventos, casamentos e confeitaria.

> **Imprima em 3D** com filamento PLA ou PETG e use com almofada de tinta comestível ou convencional.

## ✨ Funcionalidades

- **Texto personalizado** — quantas linhas quiser, fonte ajustável
- **Formatos**: circular ou retangular com cantos arredondados
- **Bordas decorativas**: sólida, tracejada ou dupla
- **Alças**: redonda (botão), plana, em T ou coroa (vintage)
- **Tamanho paramétrico** — do mini (15 mm) ao grande (50 mm)
- **Relevo ajustável** para textura perfeita na marcação
- **Visualização parcial** — modo "só a placa" para verificar o texto antes de renderizar completo

## 📦 Estrutura do Projeto

```
carimbo-openscad/
├── carimbo.scad          # Arquivo principal — configure e renderize aqui
├── examples.scad         # Exemplos prontos (comente/descomente)
├── modules/
│   ├── base.scad         # Placa do carimbo (circular e retangular)
│   ├── text.scad         # Renderização de texto (reto e em arco)
│   ├── border.scad       # Bordas decorativas
│   └── handle.scad       # Alças (botão, plana, T, coroa)
├── LICENSE
└── README.md
```

## 🚀 Como Usar

### Pré-requisitos

- [OpenSCAD](https://openscad.org/) (gratuito, Windows/Mac/Linux)
- Uma impressora 3D (ou serviço de impressão)

### Passo a passo

1. **Abra** `carimbo.scad` no OpenSCAD
2. **Ajuste os parâmetros** no topo do arquivo:

```openscad
// Parâmetros principais
text_lines = ["BRIGADEIRO", "FELIZ 2024"];
font_size = 5.5;
plate_diameter = 25;
handle_type = "round";       // round, flat, t, crown
border_type = "solid";       // solid, dashed, double
plate_shape = "circular";    // circular, rectangular
```

3. **Visualize** com F5 (rápido) ou **Renderize** com F6 (preciso)
4. **Exporte** como STL (F7) ou 3MF
5. **Imprima em 3D** — recomendações:
   - PLA ou PETG
   - Layer height: 0.12–0.16 mm
   - Suportes: Não necessários (alça já está na posição correta)
   - Sem aquecimento de mesa para PLA

## 🎨 Exemplos

| Parâmetro | Mini | Médio | Grande |
|-----------|------|-------|--------|
| Diâmetro  | 18 mm | 25 mm | 35 mm |
| Fonte | 4 mm | 6 mm | 8 mm |
| Alça | Plana | Redonda | Coroa |
| Uso | Nomes | Brigadeiros | Bolos |

Veja `examples.scad` para configurações prontas.

## 🖨️ Dicas de Impressão

- **Cama**: 50 °C (PLA) ou 70 °C (PETG)
- **Brim**: recomendado para diâmetros < 20 mm (aderência)
- **Acabamento**: lixe levemente a base do carimbo com lixa 400 para nivelar
- **Tinta**: use almofada de tinta para carimbo comum ou tinta comestível (para contato com alimento)

## ⚙️ Personalização Avançada

### Texto em Arco
Para textos curvos (ex: "FELIZ ANIVERSÁRIO" em volta), edite `modules/text.scad` e use `stamp_text_arc()`.

### Inserir Logos SVG
O OpenSCAD suporta importação de SVG como relevo:

```openscad
translate([0, 0, z_height])
linear_extrude(height = emboss_height)
import("logo.svg");
```

### Múltiplos Carimbos
Crie um array de carimbos para imprimir vários de uma vez:

```openscad
for (i = [0 : 3]) {
    translate([i * 30, 0, 0])
    carimbo_brigadeiro();
}
```

## 📄 Licença

MIT — use, modifique e compartilhe à vontade.

---

Feito com ☕ e OpenSCAD por [Ramiro Silva](https://github.com/ramirodss)