import 'package:flutter/material.dart';
import 'animacoes.dart';

/// Largura das telas no Figma do Educare (PNG exportados: 402 px).
const double larguraFigma = 402;

/// Altura padrão de uma tela do Figma (sem rolagem).
const double alturaFigma = 874;

/// Desenha uma tela nas coordenadas EXATAS do Figma e escala para o aparelho.
///
/// Os filhos usam `Positioned(left:, top:, width:)` com os números medidos no PNG
/// do Figma (pedagogia/design/telas_figma). A moldura escala tudo junto, sem mudar
/// proporção: no celular fica igual ao Figma; no tablet aparece maior e centralizada.
/// Telas mais altas que a do aparelho (ex.: listas) rolam na vertical.
class FigmaFrame extends StatelessWidget {
  final double altura;
  final Color fundo;
  final List<Widget> children;

  /// As peças aparecem em cascata, de cima para baixo, ao abrir a tela (terminam no lugar do Figma).
  /// Fundos e cabeçalhos (peças presas no canto 0, 0) não se mexem.
  final bool entrada;

  const FigmaFrame({
    super.key,
    this.altura = alturaFigma,
    required this.fundo,
    required this.children,
    this.entrada = true,
  });

  List<Widget> _comEntrada() => [
    for (final c in children)
      if (c is Positioned && !(c.left == 0 && c.top == 0) && (c.top ?? 0) < alturaFigma)
        Positioned(
          left: c.left, top: c.top, right: c.right, bottom: c.bottom, width: c.width, height: c.height,
          child: Entrada(
            // quanto mais para baixo, mais tarde (no máximo 0,35 s)
            atraso: Duration(milliseconds: (350 * (c.top ?? 0) / alturaFigma).round()),
            de: const Offset(0, 18),
            child: c.child,
          ),
        )
      else
        c,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: LayoutBuilder(
        builder: (context, tela) {
          // Mesma escala na largura e na altura: nada distorce
          final escala = (tela.maxWidth / larguraFigma)
              .clamp(0.0, tela.maxHeight / alturaFigma);
          final moldura = SizedBox(
            width: larguraFigma * escala,
            height: altura * escala,
            child: FittedBox(
              fit: BoxFit.fill,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: larguraFigma,
                height: altura,
                child: Stack(clipBehavior: Clip.hardEdge, children: entrada ? _comEntrada() : children),
              ),
            ),
          );
          final cabe = altura * escala <= tela.maxHeight + 0.5;
          return Align(
            alignment: Alignment.topCenter,
            child: cabe ? moldura : SingleChildScrollView(child: moldura),
          );
        },
      ),
    );
  }
}
