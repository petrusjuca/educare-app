import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_resposta.dart';
import '../widgets/molde_trilha.dart';

/// Tela 15 — Passo 4 "Vamos exercitar!" (pedagogia/design/telas_figma/15_vogal4_exercitar.png).
/// Igual à tela 10 (cabeçalho, cartão, "Som A", balão, botão: mesmos pixels); muda o título,
/// a letra (só a maiúscula, no meio) e o mascote, um pouco maior.
class Tela15Exercitar extends StatelessWidget {
  final String vogal;
  final int numero;
  final String selo;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoTocarSom;

  const Tela15Exercitar({
    super.key,
    this.vogal = 'A',
    this.numero = 4,
    this.selo = '4 de 5',
    this.aoAvancar,
    this.aoVoltar,
    this.aoTocarSom,
  });

  @override
  Widget build(BuildContext context) {
    final v = vogal.toUpperCase();
    final letra = GoogleFonts.nunito(fontSize: 127, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro);
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTrilha(titulo: 'Trilha das vogais', selo: selo, aoVoltar: aoVoltar)),
        Positioned(left: 0, top: 158,
            child: TituloPassoLivre(
                numero: numero, titulo: 'Vamos exercitar!', subtitulo: 'Escute, pressione e repita\no som da letra $v')),
        Positioned(
          left: 39, top: 241,
          child: CartaoPasso(
            cor: const Color(0xFFE8D7E4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // "A" com o topo em y 349 e base em 440 (coordenadas da tela; o cartão começa em 39, 241)
                Positioned(left: 149.6 - 39, top: 306.8 - 241, child: Text(v, style: letra)),
                Positioned(left: 77 - 39, top: 505 - 241, child: BotaoSom(vogal: v, aoTocar: aoTocarSom)),
                // Mascote: recorte x 270–332, y 491–548
                Positioned(left: 270 - 39, top: 491 - 241, width: 63, height: 58,
                    child: Image.asset('assets/images/figma/t15_mascote.png', fit: BoxFit.fill)),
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
