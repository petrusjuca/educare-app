import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_palavras.dart';

/// Telas 21, 22 e 23 — jogo "complete a palavra" (pedagogia/design/telas_figma/21_palavras_S_P_.png,
/// 22_palavras_SAP_.png e 23_palavras_SAPO.png). Uma tela só, em 3 estados:
/// 21 = preenchidas 0 ("S _ P _"), 22 = preenchidas 1 ("S A P _"), 23 = preenchidas 2 ("S A P O").
class TelaPalavraLacunas extends StatelessWidget {
  final String palavra;

  /// Posições das lacunas; null = as vogais da palavra (SAPO: 1 e 3).
  final List<int>? lacunas;

  /// Quantas lacunas já foram completadas, na ordem.
  final int preenchidas;

  /// Texto do selo; null = "(preenchidas + 1) de (lacunas + 1)": "1 de 3", "2 de 3", "3 de 3".
  final String? selo;

  /// Fração da barra (0 a 1); null = as medidas do Figma para cada estado.
  final double? progresso;

  /// Desenho da palavra (recorte do PNG).
  final String figura;

  final VoidCallback? aoVoltar;
  final VoidCallback? aoTocarSom;
  final ValueChanged<String>? aoTocarVogal;

  const TelaPalavraLacunas({
    super.key,
    this.palavra = 'SAPO',
    this.lacunas,
    this.preenchidas = 0,
    this.selo,
    this.progresso,
    this.figura = 'assets/images/figma/t21_sapo.png',
    this.aoVoltar,
    this.aoTocarSom,
    this.aoTocarVogal,
  });

  // Barra no Figma (preenchimento, listra) em px: 21 = 36,1/21 · 22 = 163,1/83 · 23 = 280/224
  static const _barraFigma = [(36.1, 21.0), (163.1, 83.0), (280.0, 224.0)];

  @override
  Widget build(BuildContext context) {
    final buracos = lacunas ?? [for (var i = 0; i < palavra.length; i++) if ('AEIOU'.contains(palavra[i])) i];
    final feitas = preenchidas.clamp(0, buracos.length);
    final completa = feitas == buracos.length;

    final p = progresso;
    final (cheio, listra) = p != null
        ? (280 * p.clamp(0.0, 1.0), (280 * p.clamp(0.0, 1.0) - 16).clamp(0.0, 280.0))
        : _barraFigma[feitas.clamp(0, _barraFigma.length - 1)];

    // Detalhes que mudam entre os PNG: na 21 as letras são ExtraBold (800) e na 22/23 Black (900);
    // na 23 a seta e a barra estão 1 px abaixo.
    final peso = feitas == 0 ? FontWeight.w800 : FontWeight.w900;
    final dy = completa ? 1.0 : 0.0;

    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoPalavras(
                titulo: 'Trilha das palavras', selo: selo ?? '${feitas + 1} de ${buracos.length + 1}', aoVoltar: aoVoltar)),
        // Seta "←" (recorte, x 41–62, y 123–141)
        // (área de toque 12 px maior em volta; a seta fica no mesmo lugar)
        Positioned(
          left: 28, top: 110 + dy, width: 48,
          child: Apertavel(
              aoTocar: aoVoltar, folga: 12, descricao: 'Voltar',
              child: Image.asset('assets/images/figma/t21_seta_voltar.png')),
        ),
        Positioned(left: 84, top: 124 + dy, child: BarraProgressoPalavras(preenchido: cheio, listra: listra)),
        Positioned(left: 0, top: 200,
            child: PalavraLacunas(palavra: palavra, lacunas: buracos, preenchidas: feitas, peso: peso)),
        Positioned(left: 33, top: 289, child: PainelFigura(imagem: figura)),
        Positioned(left: 290, top: 498, child: BotaoSomPequeno(aoTocar: aoTocarSom)),
        Positioned.fill(child: CruzVogais(aoTocarVogal: aoTocarVogal)),
      ],
    );
  }
}
