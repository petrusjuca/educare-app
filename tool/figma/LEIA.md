# Ferramentas para deixar as telas IGUAIS ao Figma

As telas-alvo são os PNG em `EDUCARE/pedagogia/design/telas_figma/` (402 px de largura = 1x;
a 19 é 2x; as 06, 07 e 08 foram exportadas maiores: escala = largura do PNG / 402).

| Ferramenta | Para quê | Uso |
|---|---|---|
| `inspetor.py` | lista os blocos da tela (posição, tamanho, cor) em 2 níveis | `python3 inspetor.py tela.png ESCALA [area_minima]` |
| `medir.py` | caixa exata de uma cor numa região (`!` na frente do nome = "tudo que NÃO é essa cor") | `python3 medir.py tela.png ESCALA "nome:#RRGGBB:tolerancia:x0,y0,x1,y1"` |
| `compara.sh` | nota de semelhança (SSIM, 1.0 = idêntico) + imagem Figma \| app \| diferença | `./compara.sh figma.png print_do_app.png saida` |

## Regras do método
1. Toda tela usa `FigmaFrame` (`lib/core/widgets/figma_frame.dart`) e `Positioned` com os números medidos.
2. Texto é texto de verdade (`GoogleFonts.nunito`/`poppins`); ilustrações são recortes do PNG em
   `assets/images/figma/` (provisórios até o Luis exportar os originais).
3. Tamanho de fonte: meça a altura da maiúscula SEM a borda suavizada (tolerância ≤ 60 da cor pura).
   Nunito: maiúscula = 0,705 da fonte, minúscula (x) = 0,484. Poppins: maiúscula ≈ 0,70, x ≈ 0,55.
   Topo da caixa de texto no Flutter = linha de base − 1,011 × fonte (Nunito) ou − 1,05 × fonte (Poppins).
4. **Cor:** para comparar, tire print do app E do PNG do Figma no MESMO navegador. O print do navegador
   converte as cores (ex.: `#589DBC` aparece como `#699DB7` nos dois) — comparar print com arquivo engana.
