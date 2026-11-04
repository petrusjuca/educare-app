import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/services/audio_service.dart';
import '../../core/widgets/animacoes.dart';

/// Peças do molde das telas da trilha (Figma 10–18 e 20–24), com as medidas do PNG.
/// Coordenadas na moldura do Figma (402 × 874).

// Sombra do Figma "0 4 4 25%": o blur 4 do Figma equivale a blurRadius 2,6 no Flutter
const _sombra = [
  BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4)),
];

/// Preenchimento medido no PNG, dentro de uma caixa maior (as posições das telas usam a caixa).
Widget _preenchimento({
  required double esq,
  required double larg,
  required double alt,
  required Color cor,
  required double raio,
  double topo = 0,
}) => Positioned(
  left: esq,
  top: topo,
  width: larg,
  height: alt,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: cor,
      borderRadius: BorderRadius.circular(raio),
      boxShadow: _sombra,
    ),
  ),
);

/// Cabeçalho azul "‹ Trilha das vogais" com o selo "1 de 5" (Figma: bordas de baixo levemente curvas).
class CabecalhoTrilha extends StatelessWidget {
  final String titulo;
  final String selo; // ex.: "1 de 5"
  final VoidCallback? aoVoltar;

  const CabecalhoTrilha({
    super.key,
    required this.titulo,
    required this.selo,
    this.aoVoltar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 402,
      height: 112,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _FundoCabecalho())),
          // "‹" desenhado (no Figma é um ícone, x 24–31, y 57–72)
          Positioned(
            // Área de toque 50 × 54 (dedo de criança); a seta desenhada continua em 18, 50 (22 × 30)
            left: 4, top: 38, width: 50, height: 54,
            child: Apertavel(
              aoTocar: aoVoltar,
              descricao: 'Voltar',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: CustomPaint(painter: _Seta()),
              ),
            ),
          ),
          Positioned(
            left: 42.8,
            top: 47.8,
            child: Text(
              titulo,
              style: GoogleFonts.nunito(
                fontSize: 23.6,
                fontWeight: FontWeight.w900,
                color: EducareCores.branco,
                shadows: const [
                  Shadow(
                    color: Color(0x40000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 334,
            top: 24,
            width: 44,
            height: 24,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF7BADC4),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                selo,
                style: GoogleFonts.nunito(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: EducareCores.branco,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FundoCabecalho extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Camada de trás (faixa clara) até 103.5 e a da frente (azul) até 91; cantos de baixo 15; sombra 0 4 4
    const r = Radius.circular(15);
    final tras = RRect.fromLTRBAndCorners(
      0,
      -20,
      402,
      103.5,
      bottomLeft: r,
      bottomRight: r,
    );
    canvas.drawRRect(
      tras.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawRRect(tras, Paint()..color = EducareCores.azulClaro);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(0, -20, 402, 91, bottomLeft: r, bottomRight: r),
      Paint()..color = EducareCores.azulPrimario,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Seta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = EducareCores.branco
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    // pontos em coordenadas da tela: (30,58) (25.5,64.5) (30,71) — a caixa começa em (18,50)
    final path = Path()
      ..moveTo(12, 8.5)
      ..lineTo(7.5, 14.5)
      ..lineTo(12, 20.5);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Círculo azul com o número do passo + título e subtítulo (Figma 10: x 46, y 158).
class TituloPasso extends StatelessWidget {
  final int numero;
  final String titulo;
  final String subtitulo;

  const TituloPasso({
    super.key,
    required this.numero,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 402,
      height: 90,
      child: Stack(
        children: [
          Positioned(
            left: 46,
            top: 0,
            width: 47,
            height: 47,
            child: Container(
              decoration: const BoxDecoration(
                color: EducareCores.azulPrimario,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$numero',
                style: GoogleFonts.nunito(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: EducareCores.branco,
                ),
              ),
            ),
          ),
          Positioned(
            left: 104.5,
            top: -5.3,
            child: Text(
              titulo,
              style: GoogleFonts.nunito(
                fontSize: 22.4,
                fontWeight: FontWeight.w900,
                color: EducareCores.azulPrimario,
              ),
            ),
          ),
          Positioned(
            left: 104.5,
            top: 24.4,
            width: 225,
            child: Text(
              subtitulo,
              style: GoogleFonts.nunito(
                fontSize: 18.2,
                fontWeight: FontWeight.w800,
                color: EducareCores.azulEscuro,
                height: 1.43,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão grande (Figma 10: preenchimento 319 × 335 em x+2, cantos 35, sombra 0 4 4). Caixa externa 323.
class CartaoPasso extends StatelessWidget {
  final Color cor;
  final Widget child;
  const CartaoPasso({super.key, required this.cor, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 323,
      height: 335,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _preenchimento(esq: 2, larg: 319, alt: 335, cor: cor, raio: 35),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Balão de instrução (Figma 10: preenchimento 304 × 101 em x+2, cantos 30, sombra 0 4 4). Caixa externa 308.
class BalaoPasso extends StatelessWidget {
  final String texto;
  final Color cor;
  final Color corTexto;
  const BalaoPasso({
    super.key,
    required this.texto,
    required this.cor,
    required this.corTexto,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 308,
      height: 101,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _preenchimento(esq: 2, larg: 304, alt: 101, cor: cor, raio: 30),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 3.4),
              child: Center(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 19.1,
                    fontWeight: FontWeight.w800,
                    color: corTexto,
                    height: 1.414,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão AVANÇAR (Figma 10: preenchimento 272 × 57 em x+2, azul escuro, sombra 0 4 4). Caixa externa 276.
class BotaoAvancar extends StatelessWidget {
  final VoidCallback? aoTocar;
  final String texto;
  const BotaoAvancar({super.key, this.aoTocar, this.texto = 'AVANÇAR'});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      // Fala "Avançar!" (gravação da equipe); a narração da próxima tela espera ela terminar
      aoTocar: aoTocar == null
          ? null
          : () {
              AudioService().falar(['falas/avancar']);
              aoTocar!();
            },
      child: SizedBox(
        width: 276,
        height: 57,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _preenchimento(
              esq: 2,
              larg: 272,
              alt: 57,
              cor: EducareCores.azulEscuro,
              raio: 28.5,
            ),
            Center(
              child: Text(
                texto,
                style: GoogleFonts.nunito(
                  fontSize: 17.4,
                  fontWeight: FontWeight.w900,
                  color: EducareCores.branco,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão "Som A" (Figma 10: preenchimento 109 × 39 em x+1, cantos 8, sombra 0 4 4). Caixa externa 111.
class BotaoSom extends StatelessWidget {
  final String vogal;
  final VoidCallback? aoTocar;
  const BotaoSom({super.key, required this.vogal, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: SizedBox(
        width: 111,
        height: 39,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _preenchimento(
              esq: 1,
              larg: 109,
              alt: 39,
              cor: EducareCores.fundo,
              raio: 8,
            ),
            Positioned(
              left: 4,
              top: 6,
              width: 26,
              height: 28,
              child: Image.asset('assets/images/figma/passo_icone_som.png'),
            ),
            Positioned(
              left: 47.4,
              top: 8.6,
              child: Text(
                'Som $vogal',
                style: GoogleFonts.nunito(
                  fontSize: 14.3,
                  fontWeight: FontWeight.w900,
                  color: EducareCores.azulEscuro,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
