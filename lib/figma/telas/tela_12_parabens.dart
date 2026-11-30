import 'package:flutter/material.dart';
import '../widgets/molde_resposta.dart';

/// Tela 12 — "Parabéns! Resposta correta!" (pedagogia/design/telas_figma/12_parabens.png).
/// Serve também para a 16 (16_parabens_b.png: pixels idênticos à 12) e a 18 (18_parabens_c.png:
/// igual, só o mascote com os confetes está 3 px mais para a direita e 3 px mais para baixo).
class Tela12Parabens extends StatelessWidget {
  final String titulo;

  /// Uma linha por "\n" (a 1ª sai mais grossa).
  final String mensagem;
  final VoidCallback? aoAvancar;

  const Tela12Parabens({
    super.key,
    this.titulo = 'Parabéns!',
    this.mensagem = 'Resposta correta!\nContinue assim, você está\nindo muito bem',
    this.aoAvancar,
  });

  @override
  Widget build(BuildContext context) {
    return TelaResposta(
      corBalao: const Color(0xFFB9D9B1),
      corTexto: const Color(0xFF5E7049),
      titulo: titulo,
      mensagem: mensagem,
      centroTitulo: 200.3,
      centrosLinhas: const [203.3, 205.8, 202.9],
      topoMensagem: 170.2,
      imagem: 'assets/images/figma/t12_mascote_feliz.png',
      topoImagem: 289,
      alturaImagem: 355,
      aoAvancar: aoAvancar,
      comemorar: true,
    );
  }
}
