# 🍬 Carimbo de Brigadeiro — Gerador OpenSCAD

Gere carimbos personalizados para brigadeiros e docinhos com OpenSCAD.
Perfeito para festas, eventos, casamentos e confeitaria.

> **Imprima em 3D** com filamento PLA ou PETG e use com almofada de tinta comestível ou convencional.

## ✨ Funcionalidades

- **Texto personalizado** — quantas linhas quiser, fonte ajustável
- **Encaixe automático** — o texto é reduzido até caber dentro da borda, usando uma tabela de larguras de glifo medida (nada de texto vazando da placa)
- **Texto em arco** — palavras curvas em volta do carimbo, com espaçamento uniforme
- **Formatos**: circular ou retangular com cantos arredondados
- **Bordas decorativas**: sólida, tracejada ou dupla — todas acompanhando o contorno da placa
- **Alças**: redonda (botão), plana, em T ou coroa (vintage)
- **Tamanho paramétrico** — do mini (15 mm) ao grande (50 mm)
- **Pronto para imprimir** — face para baixo, sem suportes, nenhuma parede acima de 45°

## 📐 Como o modelo é orientado

```
        ╭────╮
        │alça│          z = 4 .. 19   (topo)
   ┌────┴────┴────┐
   │    placa     │     z = 1 .. 4
   └─▀▀──▀▀▀───▀▀─┘     z = 0 .. 1    relevo, encosta na mesa
```

A face do carimbo já nasce virada para **baixo**, apoiada na mesa da
impressora. Isso resolve dois problemas de uma vez:

- **Impressão**: o relevo sai contra o vidro, com o melhor detalhe possível, e a alça cresce para cima — sem suportes.
- **Leitura**: como a face aponta para baixo, o texto **não** é espelhado. Ao pressionar o carimbo, a marca sai legível.

Só ligue `mirror_text` se você virar o modelo de cabeça para baixo no
fatiador para imprimir com a face para cima.

## 📦 Estrutura do Projeto

```
carimbo-openscad/
├── carimbo.scad          # Parâmetros + montagem — configure e renderize aqui
├── examples.scad         # Exemplos prontos (comente/descomente)
├── modules/
│   ├── base.scad         # Contorno 2D e corpo da placa
│   ├── text.scad         # Texto 2D, métrica da fonte e cálculo de encaixe
│   ├── border.scad       # Bordas decorativas 2D
│   └── handle.scad       # Alças (botão, plana, T, coroa)
├── LICENSE
└── README.md
```

Os módulos recebem tudo por parâmetro — nenhum deles depende das
variáveis globais de `carimbo.scad`, então dá para reaproveitá-los em
outro projeto.

## 🚀 Como Usar

### Pré-requisitos

- [OpenSCAD](https://openscad.org/) (gratuito, Windows/Mac/Linux)
- Uma impressora 3D (ou serviço de impressão)

### Passo a passo

1. **Abra** `carimbo.scad` no OpenSCAD
2. **Ajuste os parâmetros** no topo do arquivo:

```openscad
text_lines     = ["BRIGADEIRO", "2024"];
font_size      = 6;            // teto: reduz sozinho se não couber
plate_diameter = 30;
plate_shape    = "circular";   // circular, rectangular
border_type    = "solid";      // none, solid, dashed, double
handle_type    = "round";      // round, flat, t, crown
relief_height  = 1.0;          // altura do relevo
```

3. **Visualize** com F5 (rápido) ou **Renderize** com F6 (preciso)
4. **Exporte** como STL (F7) ou 3MF
5. **Imprima em 3D** — recomendações:
   - PLA ou PETG
   - Layer height: 0.12–0.16 mm
   - Suportes: **não** são necessários
   - Cama: 50 °C (PLA) ou 70 °C (PETG)

Fique de olho no console: o gerador avisa quando o texto foi reduzido,
quando a fonte ficou pequena demais para imprimir, ou quando a alça não
coube na altura pedida.

### Usando de outro arquivo

`carimbo_brigadeiro()` aceita todos os parâmetros como argumentos, então
dá para gerar variações sem editar `carimbo.scad`:

```openscad
use <carimbo.scad>

carimbo_brigadeiro(lines = ["OBRIGADO"], diameter = 28, handle = "flat");
```

## 🎨 Exemplos

| Parâmetro | Mini | Médio | Grande |
|-----------|------|-------|--------|
| Diâmetro  | 18 mm | 30 mm | 40 mm |
| Texto | 1 palavra curta | 2 linhas | 2 linhas + arco |
| Alça | Plana | Redonda | Coroa |
| Uso | Nomes | Brigadeiros | Bolos |

Veja `examples.scad` para configurações prontas.

## 🖨️ Dicas de Impressão

- **Brim**: recomendado para diâmetros < 20 mm (aderência)
- **Elephant foot**: ative a compensação do fatiador — a primeira camada é a face do carimbo, e um alargamento ali engrossa as letras
- **Acabamento**: se precisar, lixe levemente com lixa 400 apoiando a face num plano
- **Tinta**: use almofada de tinta para carimbo comum ou tinta comestível (para contato com alimento)

## ⚙️ Personalização Avançada

### Texto em Arco

Basta preencher os parâmetros (só funciona no formato circular):

```openscad
arc_top_text    = "CASAMENTO";
arc_bottom_text = "2024";
text_lines      = ["ANA", "&", "LUÍS"];
plate_diameter  = 36;
```

Cada letra é posicionada pelo comprimento de arco que ela realmente
ocupa, então a palavra sai com espaçamento uniforme em qualquer raio.

### Trocar a fonte

A tabela de larguras usada no encaixe automático foi medida em
**Liberation Sans Bold**, que é metricamente compatível com Arial Bold e
Helvetica Bold. Para outra família, corrija a proporção:

```openscad
font_name    = "DejaVu Sans:style=Bold";
width_factor = 1.05;   // 0.9 numa condensada, 1.1 numa bem larga
```

### Exportar o desenho da marca

`carimbo_face_2d()` devolve, em 2D, exatamente a marca que o carimbo
deixa — útil para conferir o layout ou gerar um SVG:

```openscad
use <carimbo.scad>
carimbo_face_2d();
```

### Inserir Logos SVG

```openscad
// dentro do relevo, na mesma altura do texto
linear_extrude(height = relief_height)
resize([18, 0], auto = true)
import("logo.svg");
```

### Múltiplos Carimbos

```openscad
use <carimbo.scad>

nomes = ["ANA", "BRUNO", "CARLA", "DIOGO"];
for (i = [0 : len(nomes) - 1])
    translate([i * 30, 0, 0])
    carimbo_brigadeiro(lines = [nomes[i]], diameter = 26, handle = "flat", grip_h = 8);
```

## 📄 Licença

MIT — use, modifique e compartilhe à vontade.

---

Feito com ☕ e OpenSCAD por [Ramiro Silva](https://github.com/ramirodss)
