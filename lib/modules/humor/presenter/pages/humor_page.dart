import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/educare_cores.dart';
import '../../../../core/widgets/animacoes.dart';
import '../../../../core/widgets/figma_frame.dart';
import '../../../../figma/widgets/molde_trilha.dart';
import '../../models/humor_model.dart';
import '../../providers/humor_provider.dart';
import '../widgets/barra_emocao.dart';

/// Tela "Como está se sentindo hoje?" — IGUAL ao Figma (pedagogia/design/telas_figma/19_humor.png).
/// Todas as posições são as medidas no PNG (402 de largura). É só registro: o app não analisa o humor.
class HumorPage extends StatelessWidget {
  /// O Figma não tem botão para seguir. Depois que a criança marca o humor, aparece um AVANÇAR
  /// (o mesmo das telas da trilha) e o mascote pulsa; tocar em qualquer um dos dois chama isto.
  final VoidCallback? aoContinuar;

  const HumorPage({super.key, this.aoContinuar});

  // Uma linha por emoção: topo da barra, x da barra, rótulo (x, topo do texto), emoji (x, y, tamanho, arquivo)
  static const List<_Linha> _linhas = [
    _Linha(Emocao.ansioso, 403, 90, 93.7, 376.9, 52, 405, 33.5, 'ansioso'),
    _Linha(Emocao.cansado, 474, 90, 93.2, 449.9, 53, 477, 31.5, 'cansado'),
    _Linha(Emocao.bravo, 540, 92, 90.2, 519.9, 50.5, 540.5, 32.5, 'bravo'),
    _Linha(Emocao.triste, 599, 90, 92.2, 579.9, 51, 602, 30.5, 'triste'),
    _Linha(Emocao.feliz, 661, 90, 94.2, 640.9, 50, 661.5, 32.5, 'feliz'),
  ];

  @override
  Widget build(BuildContext context) {
    final humor = context.watch<HumorProvider>();
    final marcou = humor.registros.isNotEmpty;

    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        // Cabeçalho: azul até 169, faixa clara até 181, sombra 0 4 4
        Positioned(
          left: 0, top: 0, width: larguraFigma, height: 181,
          child: Container(
            decoration: const BoxDecoration(
              color: EducareCores.azulClaro,
              boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4))],
            ),
            alignment: Alignment.topCenter,
            child: Container(height: 169, color: EducareCores.azulPrimario),
          ),
        ),
        Positioned(
          left: 22.4, top: 70.7,
          child: Text('Bem-vindo ${humor.nomeAluno}!',
              style: GoogleFonts.nunito(fontSize: 40, fontWeight: FontWeight.w900, color: EducareCores.branco,
                  letterSpacing: -0.05)),
        ),
        // Pergunta (2 linhas) + mascote
        Positioned(
          left: 42.3, top: 233.6, width: 225,
          // Figma: ~40 px entre as linhas (height 1.337, medido)
          child: Text('Como está se sentindo hoje?',
              style: GoogleFonts.nunito(fontSize: 30, fontWeight: FontWeight.w900, color: EducareCores.textoPergunta,
                  height: 1.337, letterSpacing: -0.3)),
        ),
        Positioned(
          left: 279, top: 221.5, width: 90,
          child: Pulsar(
            ligado: marcou && aoContinuar != null,
            child: Apertavel(
              aoTocar: aoContinuar,
              child: Image.asset('assets/images/figma/humor_mascote.png', semanticLabel: 'Mascote do Educare'),
            ),
          ),
        ),
        // Cartão branco: 330 × 343, cantos 15, sombra 0 4 4
        Positioned(
          left: 36, top: 367, width: 330, height: 343,
          child: Container(
            decoration: BoxDecoration(
              color: EducareCores.branco,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4))],
            ),
          ),
        ),
        for (final l in _linhas) ...[
          Positioned(
            left: l.rotuloX, top: l.rotuloY,
            child: Text(l.emocao.nome,
                style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: l.emocao.cor,
                    letterSpacing: -0.15)),
          ),
          Positioned(
            left: l.emojiX, top: l.emojiY, width: l.emojiTam, height: l.emojiTam,
            child: Image.asset('assets/images/figma/humor_emoji_${l.arquivo}.png', semanticLabel: l.emocao.nome),
          ),
          Positioned(
            left: l.barraX, top: l.barraY,
            child: BarraEmocao(
              emocao: l.emocao,
              nivel: humor.nivel(l.emocao),
              aoTocarNivel: (nivel) => humor.marcarNivel(l.emocao, nivel),
            ),
          ),
        ],
        // Narração ao abrir (gravações da equipe)
        const Positioned(left: 0, top: 0, child: FalaAoAbrir(['falas/humor_bemvindo', 'falas/humor_deslize'])),
        // Fora do Figma (ver aoContinuar): só aparece depois de marcar o humor
        if (marcou && aoContinuar != null)
          Positioned(left: 63, top: 760, child: Entrada(de: const Offset(0, 40), child: BotaoAvancar(aoTocar: aoContinuar))),
      ],
    );
  }
}

class _Linha {
  final Emocao emocao;
  final double barraY, barraX, rotuloX, rotuloY, emojiX, emojiY, emojiTam;
  final String arquivo;
  const _Linha(this.emocao, this.barraY, this.barraX, this.rotuloX, this.rotuloY,
      this.emojiX, this.emojiY, this.emojiTam, this.arquivo);
}
