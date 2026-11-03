import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_trilha.dart';

/// Tela 10 — Passo 1 "Conhecendo a vogal" (pedagogia/design/telas_figma/10_vogal1_conhecendo.png).
/// O Figma só desenhou a vogal A; as cores das outras vogais ainda não existem no design.
class Tela10Conhecendo extends StatelessWidget {
  final String vogal;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoTocarSom;

  const Tela10Conhecendo({super.key, this.vogal = 'A', this.aoAvancar, this.aoVoltar, this.aoTocarSom});

  @override
  Widget build(BuildContext context) {
    final letra = GoogleFonts.nunito(fontSize: 127, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro);
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTrilha(titulo: 'Trilha das vogais', selo: '1 de 5', aoVoltar: aoVoltar)),
        const Positioned(left: 0, top: 158,
            child: TituloPasso(numero: 1, titulo: 'Conhecendo a vogal', subtitulo: 'Observe a letra e escute seu som')),
        Positioned(
          left: 39, top: 241,
          child: CartaoPasso(
            cor: const Color(0xFFE8D7E4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Letras: "A" com o topo em y 346 e base em 437 (coordenadas da tela; o cartão começa em 39, 241)
                Positioned(left: 94.6 - 39, top: 303.8 - 241, child: Text(vogal.toUpperCase(), style: letra)),
                Positioned(left: 229 - 39, top: 303.8 - 241, child: Text(vogal.toLowerCase(), style: letra)),
                Positioned(left: 61 - 39, top: 376 - 241, width: 26,
                    child: Image.asset('assets/images/figma/passo_risco_esq.png')),
                Positioned(left: 311 - 39, top: 379 - 241, width: 26,
                    child: Image.asset('assets/images/figma/passo_risco_dir.png')),
                Positioned(left: 77 - 39, top: 505 - 241, child: BotaoSom(vogal: vogal.toUpperCase(), aoTocar: aoTocarSom)),
                Positioned(left: 266 - 39, top: 496 - 241, width: 58,
                    child: Image.asset('assets/images/figma/passo_mascote_pequeno.png')),
              ],
            ),
          ),
        ),
        const Positioned(
          left: 47, top: 616,
          child: BalaoPasso(
            texto: 'Pressione na vogal correspondente no seu EDUCARE',
            cor: Color(0xFFE0BFDC),
            corTexto: Color(0xFF631E64),
          ),
        ),
        Positioned(left: 61, top: 765, child: BotaoAvancar(aoTocar: aoAvancar)),
      ],
    );
  }
}
