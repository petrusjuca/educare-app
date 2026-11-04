import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_trilha.dart';

/// Tela 11 — Passo "Reconheça no controle" (pedagogia/design/telas_figma/11_vogal2_reconheca_controle.png).
/// Cabeçalho, título, cartão, balão e botão têm as mesmas medidas da tela 10 (molde_trilha).
/// O desenho do controle (com o círculo no A) é recorte do PNG: só existe para a vogal A.
class Tela11ReconhecaControle extends StatelessWidget {
  /// Número do passo no círculo azul (no PNG: 2; na navegação do PDF vira 3).
  final int numeroPasso;

  /// Selo do cabeçalho (no PNG: "2 de 5").
  final String selo;
  final String vogal;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoTocarSom;

  const Tela11ReconhecaControle({
    super.key,
    this.numeroPasso = 2,
    this.selo = '2 de 5',
    this.vogal = 'A',
    this.aoAvancar,
    this.aoVoltar,
    this.aoTocarSom,
  });

  @override
  Widget build(BuildContext context) {
    final v = vogal.toUpperCase();
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTrilha(titulo: 'Trilha das vogais', selo: selo, aoVoltar: aoVoltar)),
        // Quebra de linha fixa: no PNG "escute" vai para a 2ª linha
        Positioned(left: 0, top: 158,
            child: TituloPasso(
                numero: numeroPasso, titulo: 'Reconheça no controle', subtitulo: 'Observe a letra $v e\nescute seu som')),
        Positioned(
          left: 39, top: 241,
          child: CartaoPasso(
            cor: const Color(0xFFE8D7E4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Controle: recorte x 69–345, y 271–480 da tela (o cartão começa em 39, 241)
                Positioned(left: 69 - 39, top: 271 - 241, width: 277,
                    child: Image.asset('assets/images/figma/t11_controle.png', semanticLabel: 'Controle do Educare')),
                // Som e mascote: iguais à tela 10, só que 7 e 12 px mais abaixo
                Positioned(left: 77 - 39, top: 512 - 241, child: BotaoSom(vogal: v, aoTocar: aoTocarSom)),
                Positioned(left: 266 - 39, top: 508 - 241, width: 58,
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
