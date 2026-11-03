import 'package:flutter/material.dart';
import '../../core/widgets/figma_frame.dart';

/// Tela 01 — Abertura (pedagogia/design/telas_figma/01_abertura_olhos.png).
/// Fundo azul, arcos em cima e embaixo e os olhos do mascote, nas posições do Figma.
/// O TELAS_FIGMA.md diz "3 olhos animados", mas a animação não existe nos arquivos:
/// por enquanto a tela é parada (pedir a animação ao Luis).
class Tela01Abertura extends StatefulWidget {
  /// Para onde ir depois da abertura.
  final VoidCallback aoTerminar;

  /// Toque longo: atalho de teste para o catálogo de telas.
  final VoidCallback? aoToqueLongo;

  const Tela01Abertura({super.key, required this.aoTerminar, this.aoToqueLongo});

  @override
  State<Tela01Abertura> createState() => _Tela01AberturaState();
}

class _Tela01AberturaState extends State<Tela01Abertura> {
  @override
  void initState() {
    super.initState();
    // Fica 2,5 s na tela e segue sozinha
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) widget.aoTerminar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.aoToqueLongo,
      child: FigmaFrame(
        fundo: const Color(0xFF589DBC),
        children: [
          Positioned(left: 0, top: 0, width: larguraFigma,
              child: Image.asset('assets/images/figma/abertura_arco_cima.png', fit: BoxFit.fill)),
          Positioned(left: 0, top: 788, width: larguraFigma,
              child: Image.asset('assets/images/figma/abertura_arco_baixo.png', fit: BoxFit.fill)),
          Positioned(left: 90, top: 361, width: 222,
              child: Image.asset('assets/images/figma/abertura_olhos.png',
                  semanticLabel: 'Olhos do mascote do Educare')),
        ],
      ),
    );
  }
}
