import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/widgets/figma_frame.dart';

/// Tela 01 — Abertura (pedagogia/design/telas_figma/01_abertura_olhos.png).
/// Fundo azul, arcos em cima e embaixo e o rosto do mascote, nas posições do Figma.
///
/// Animação (o Figma não tem a animação; esta foi feita aqui, com as peças do frame
/// "TELA 1 - ANIMAÇÃO" exportadas separadas):
///   0,0–0,7 s  o rosto aparece crescendo;
///   1,0 s      os 3 olhos piscam, um depois do outro;
///   1,8 s      piscam juntos;
///   2,5 s      segue para a próxima tela.
/// No fim, cada peça está exatamente onde está no Figma (tela parada = Figma).
class Tela01Abertura extends StatefulWidget {
  /// Para onde ir depois da abertura.
  final VoidCallback aoTerminar;

  /// Toque longo: atalho de teste para o catálogo de telas.
  final VoidCallback? aoToqueLongo;

  const Tela01Abertura({super.key, required this.aoTerminar, this.aoToqueLongo});

  @override
  State<Tela01Abertura> createState() => _Tela01AberturaState();
}

/// Uma camada do rosto: imagem e caixa no Figma (x, y, largura, altura).
class _Camada {
  final String arquivo;
  final double x, y, l, a;
  /// Quando esta camada pisca (segundos, início de cada piscada). Vazio = não pisca.
  final List<double> piscadas;
  const _Camada(this.arquivo, this.x, this.y, this.l, this.a, [this.piscadas = const []]);
}

class _Tela01AberturaState extends State<Tela01Abertura> with SingleTickerProviderStateMixin {
  static const _duracao = 2.5; // segundos
  static const _piscada = 0.22; // duração de uma piscada (s)

  // Rosto inteiro (para crescer junto): caixa que contém todas as camadas.
  static const _rostoX = 91.0, _rostoY = 363.0, _rostoL = 219.0, _rostoA = 109.0;

  static const _camadas = [
    _Camada('abertura_rosto', 91, 434, 218, 38), // boca, bochechas e brilhos
    _Camada('abertura_olho_esq', 95, 404, 59, 35, [1.08, 1.8]),
    _Camada('abertura_olho_meio', 174, 363, 66, 41, [1.0, 1.8]),
    _Camada('abertura_olho_dir', 252, 407, 58, 37, [1.16, 1.8]),
  ];

  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: Duration(milliseconds: (_duracao * 1000).round()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Acessibilidade "reduzir movimento": rosto parado, mesmo tempo na tela.
      if (MediaQuery.of(context).disableAnimations) {
        _anim.value = 1;
        Future.delayed(Duration(milliseconds: (_duracao * 1000).round()), () {
          if (mounted) widget.aoTerminar();
        });
      } else {
        // .then só roda se a animação chegar ao fim (não roda se a tela for fechada antes)
        _anim.forward().then((_) {
          if (mounted) widget.aoTerminar();
        });
      }
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  /// Altura do olho (1 = aberto) no segundo [t]: fecha e abre numa curva suave.
  static double _abertura(double t, List<double> piscadas) {
    for (final inicio in piscadas) {
      final p = (t - inicio) / _piscada;
      if (p > 0 && p < 1) return 1 - 0.92 * math.sin(math.pi * p);
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: widget.aoToqueLongo,
      child: FigmaFrame(
        entrada: false, // a abertura tem a animação própria
        fundo: const Color(0xFF589DBC),
        children: [
          Positioned(left: 0, top: 0, width: larguraFigma,
              child: Image.asset('assets/images/figma/abertura_arco_cima.png', fit: BoxFit.fill)),
          Positioned(left: 0, top: 788, width: larguraFigma,
              child: Image.asset('assets/images/figma/abertura_arco_baixo.png', fit: BoxFit.fill)),
          Positioned(
            left: _rostoX, top: _rostoY, width: _rostoL, height: _rostoA,
            child: Semantics(
              label: 'Rosto do mascote do Educare',
              image: true,
              child: AnimatedBuilder(
                animation: _anim,
                builder: (context, _) {
                  final t = _anim.value * _duracao;
                  // Entrada: 0 → 0,7 s, aparece e cresce de 80 % a 100 % com um leve "pulo".
                  final e = (t / 0.7).clamp(0.0, 1.0);
                  final escala = 0.8 + 0.2 * Curves.easeOutBack.transform(e);
                  return Opacity(
                    opacity: Curves.easeOut.transform(e),
                    child: Transform.scale(
                      scale: escala,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final c in _camadas)
                            Positioned(
                              left: c.x - _rostoX, top: c.y - _rostoY, width: c.l, height: c.a,
                              child: Transform(
                                // Pisca de cima para baixo: a pálpebra desce até a base do olho.
                                alignment: const Alignment(0, 0.75),
                                transform: Matrix4.diagonal3Values(1, _abertura(t, c.piscadas), 1),
                                child: Image.asset('assets/images/figma/${c.arquivo}.png', fit: BoxFit.fill),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
