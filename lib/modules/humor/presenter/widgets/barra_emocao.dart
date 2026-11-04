import 'package:flutter/material.dart';
import '../../../../core/theme/educare_cores.dart';
import '../../models/humor_model.dart';

/// Barra de 5 níveis de uma emoção, com as medidas do Figma (tela 19):
/// 253 × 34, cantos de 17, divisórias brancas de 1 px nas posições do Figma.
class BarraEmocao extends StatelessWidget {
  final Emocao emocao;
  final int nivel; // 0 a 5
  final ValueChanged<int> aoTocarNivel;

  const BarraEmocao({
    super.key,
    required this.emocao,
    required this.nivel,
    required this.aoTocarNivel,
  });

  static const double largura = 253;
  static const double altura = 34;

  // Onde cada pedaço começa e termina (medido no PNG; os pedaços não são iguais)
  static const List<List<double>> _pedacos = [
    [0, 59],
    [60, 106],
    [107, 150],
    [151, 201],
    [202, largura],
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      height: altura,
      child: Stack(
        children: [
          // Trilho cinza com cantos de 17 (os pedaços pintados ficam dentro dele)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(altura / 2),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: EducareCores.trilhoSlider),
                  ),
                  // Pintado até o fim do pedaço do nível tocado; enche (ou esvazia) deslizando.
                  // As divisórias brancas, por cima, separam os pedaços como no Figma.
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: nivel == 0 ? 0 : _pedacos[nivel - 1][1]),
                      duration: MediaQuery.of(context).disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      builder: (context, w, _) => SizedBox(width: w, child: ColoredBox(color: emocao.cor)),
                    ),
                  ),
                  // Divisórias brancas
                  for (final x in const [59.0, 106.0, 150.0, 201.0])
                    Positioned(
                      left: x,
                      top: 0,
                      bottom: 0,
                      width: 1,
                      child: const ColoredBox(color: EducareCores.branco),
                    ),
                ],
              ),
            ),
          ),
          // Nível 0: só a "pontinha" (cápsula 17 × 34), POR CIMA do trilho, sem corte
          if (nivel == 0)
            Positioned(
              left: 0,
              top: 0,
              width: 17,
              height: altura,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: emocao.cor,
                  borderRadius: BorderRadius.circular(8.5),
                ),
              ),
            ),
          // Áreas de toque, uma por pedaço
          for (int i = 0; i < niveisPorEmocao; i++)
            Positioned(
              left: _pedacos[i][0],
              width: _pedacos[i][1] - _pedacos[i][0],
              top: 0,
              bottom: 0,
              child: Semantics(
                button: true,
                label: '${emocao.nome}, nível ${i + 1} de $niveisPorEmocao',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => aoTocarNivel(i + 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
