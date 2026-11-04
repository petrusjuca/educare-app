import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_entrada.dart';

/// Tela 02 — "Olá, professor(a)!" (pedagogia/design/telas_figma/02_ola_professor.png, 402 × 874).
/// Coruja e ícone da seta são recortes do PNG; o resto é desenhado com as medidas do Figma.
class Tela02OlaProfessor extends StatelessWidget {
  /// Botão "SEU ESPAÇO DE ENSINO".
  final VoidCallback? aoContinuar;

  const Tela02OlaProfessor({super.key, this.aoContinuar});

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        // Coruja com o lápis e a sombra no chão (ink x 101–320, y 102–361)
        Positioned(
          left: 100, top: 101, width: 221, height: 261,
          child: Image.asset('assets/images/figma/t02_coruja.png', semanticLabel: 'Coruja professora'),
        ),
        // Texto claro atrás do título: camada do Figma em #ECECEC (quase invisível); mantida igual ao PNG
        Positioned(
          left: 0, top: 404.9, width: larguraFigma,
          child: Text('Olá professor(a)!',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(fontSize: 30.4, fontWeight: FontWeight.w800, color: const Color(0xFFECECEC))),
        ),
        // Título: "!" de 396,8 a 421,1 → 34; linha de base 421,0
        Positioned(
          left: 0, top: 386.6, width: larguraFigma,
          child: Text('Olá, professor(a)!',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(fontSize: 34, fontWeight: FontWeight.w800, color: EducareCores.azulPrimario)),
        ),
        // Subtítulo: ascendente 15,0 px → 21; linha de base 456,0
        Positioned(
          left: 0, top: 434.8, width: larguraFigma,
          child: Text('Que bom ter você por aqui.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                  fontSize: 21, fontWeight: FontWeight.w700, color: EducareCores.azulPrimario, shadows: sombraTextoEntrada)),
        ),
        // Arcos azuis de baixo (dois círculos de raio 360,1 que saem da tela)
        const Positioned.fill(child: CustomPaint(painter: _Arcos())),
        // Botão "SEU ESPAÇO DE ENSINO": 292,8 × 77, pílula, sombra 0 4 4
        Positioned(
          left: 60.1, top: 623, width: 292.8, height: 77,
          child: GestureDetector(
            onTap: aoContinuar,
            child: Container(
              decoration: BoxDecoration(
                color: EducareCores.azulEscuro,
                borderRadius: BorderRadius.circular(38.5),
                boxShadow: sombraCaixaEntrada,
              ),
              child: Stack(
                children: [
                  // texto: maiúscula 12,0 px → 17; linha de base 667,0 (coordenadas da tela − 60,1 / − 623)
                  Positioned(
                    left: 90.1 - 60.1, top: 649.8 - 623,
                    child: Text('SEU ESPAÇO DE ENSINO',
                        style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w700, color: EducareCores.branco)),
                  ),
                  // círculo com a seta (recorte, ink 307–336 × 647–676)
                  Positioned(
                    left: 306 - 60.1, top: 646 - 623, width: 31, height: 31,
                    child: Image.asset('assets/images/figma/t02_icone_seta.png'),
                  ),
                ],
              ),
            ),
          ),
        ),
        // "Tudo pronto para começar!" centralizado sob o botão; maiúscula 10,0 px → 14,2; linha de base 722,1
        Positioned(
          left: 122.2, top: 707.7,
          child: Text('Tudo pronto para começar!',
              style: GoogleFonts.nunito(
                  fontSize: 14.2, fontWeight: FontWeight.w500, color: EducareCores.azulEscuro, shadows: sombraTextoEntrada)),
        ),
      ],
    );
  }
}

/// Dois círculos do fundo de baixo: o claro (#9EC6D8) atrás e o azul (#589DBC) 29 px abaixo.
/// Os dois têm uma sombra interna no topo (escurece ~6 px a partir da borda).
class _Arcos extends CustomPainter {
  const _Arcos();

  @override
  void paint(Canvas canvas, Size size) {
    _circulo(canvas, const Offset(207.2, 839.9), EducareCores.azulClaro, 0.21, 3.2);
    _circulo(canvas, const Offset(207.2, 868.9), EducareCores.azulPrimario, 0.105, 4);
  }

  void _circulo(Canvas canvas, Offset centro, Color cor, double alfa, double dy) {
    const raio = 360.1;
    final circulo = Path()..addOval(Rect.fromCircle(center: centro, radius: raio));
    canvas.drawPath(circulo, Paint()..color = cor);
    // sombra interna: tudo fora do círculo deslocado dy para baixo, borrado e recortado no círculo
    canvas.save();
    canvas.clipPath(circulo);
    final fora = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromCircle(center: centro, radius: raio + 40))
      ..addOval(Rect.fromCircle(center: centro + Offset(0, dy), radius: raio));
    canvas.drawPath(
        fora,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, alfa)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.7));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
