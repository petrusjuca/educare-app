import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_palavras.dart';
import '../widgets/molde_trilha.dart';

/// Tela 20 — Trilha das palavras, passo "Reconheça no controle"
/// (pedagogia/design/telas_figma/20_palavras_reconheca_controle.png).
/// O cartão é o mesmo da tela 11; o desenho do controle (recorte) só existe com o A marcado.
class Tela20PalavrasControle extends StatelessWidget {
  final String selo; // "2 de 5" no Figma
  final int passo; // 1 no Figma
  final String vogal; // só muda o texto "Som A"
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoTocarSom;

  const Tela20PalavrasControle({
    super.key,
    this.selo = '2 de 5',
    this.passo = 1,
    this.vogal = 'A',
    this.aoAvancar,
    this.aoVoltar,
    this.aoTocarSom,
  });

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTrilha(titulo: 'Trilha das palavras', selo: selo, aoVoltar: aoVoltar)),
        Positioned(left: 0, top: 158,
            child: TituloPasso(
                numero: passo, titulo: 'Reconheça no controle', subtitulo: 'Observe a as vogais no\nseu EDUCARE')),
        Positioned(
          left: 39, top: 241,
          child: CartaoPasso(
            cor: const Color(0xFFE8D7E4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Controle (recorte x 69–345, y 271–480 da tela; o cartão começa em 39, 241)
                Positioned(left: 69 - 39, top: 271 - 241, width: 277,
                    child: Image.asset('assets/images/figma/t20_controle.png')),
                // Botão e mascote iguais aos da tela 10, só mais abaixo (+7 e +12 px)
                Positioned(left: 77 - 39, top: 512 - 241, child: BotaoSom(vogal: vogal.toUpperCase(), aoTocar: aoTocarSom)),
                Positioned(left: 266 - 39, top: 508 - 241, width: 58,
                    child: Image.asset('assets/images/figma/passo_mascote_pequeno.png')),
              ],
            ),
          ),
        ),
        const Positioned(
          left: 32, top: 622,
          child: BalaoPalavras(
              texto: 'Observe a vogal correspondente\nao espaço incompleto. Pressione\na vogal que completará a palavra.'),
        ),
        Positioned(left: 61, top: 765, child: BotaoAvancar(aoTocar: aoAvancar)),
      ],
    );
  }
}
