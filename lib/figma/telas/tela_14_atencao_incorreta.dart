import 'package:flutter/material.dart';
import '../widgets/molde_resposta.dart';

/// Tela 14 — "Atenção! Resposta incorreta!" (pedagogia/design/telas_figma/14_atencao_incorreta.png).
/// Mesmo molde da 12 (arcos, balão, botão); muda a cor do balão, o texto e o mascote confuso.
class Tela14AtencaoIncorreta extends StatelessWidget {
  final String titulo;

  /// Uma linha por "\n" (a 1ª sai mais grossa).
  final String mensagem;
  final VoidCallback? aoAvancar;

  const Tela14AtencaoIncorreta({
    super.key,
    this.titulo = 'Atenção!',
    this.mensagem = 'Resposta incorreta!\nVamos revisar e\ntentar outra vez?',
    this.aoAvancar,
  });

  @override
  Widget build(BuildContext context) {
    return TelaResposta(
      corBalao: const Color(0xFFEDCB87),
      corTexto: const Color(0xFF8A5C00),
      titulo: titulo,
      mensagem: mensagem,
      centroTitulo: 204.2,
      centrosLinhas: const [198.4, 200.9, 200.8],
      topoMensagem: 167.25,
      imagem: 'assets/images/figma/t14_mascote_confuso.png',
      topoImagem: 301,
      alturaImagem: 343,
      aoAvancar: aoAvancar,
      tremer: true,
    );
  }
}
