import 'package:flutter/material.dart';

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

  const FigmaFrame({
    super.key,
    this.altura = alturaFigma,
    required this.fundo,
    required this.children,
  });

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
                child: Stack(clipBehavior: Clip.hardEdge, children: children),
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
