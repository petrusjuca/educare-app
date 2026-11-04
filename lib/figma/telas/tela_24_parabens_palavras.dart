import 'package:flutter/material.dart';
import '../widgets/molde_resposta.dart';

/// Tela 24 — "Parabéns!" da Trilha das palavras (pedagogia/design/telas_figma/24_parabens_palavras.png).
/// Comparada com a 12_parabens.png (SSIM 0,934): arcos, balão, textos e botão têm os mesmos pixels;
/// só o mascote com os confetes está 3 px mais à direita e 2 px mais abaixo. Por isso usa o mesmo
/// molde da Tela12Parabens (TelaResposta), com os mesmos números, e o recorte próprio do mascote.
class Tela24ParabensPalavras extends StatelessWidget {
  final VoidCallback? aoAvancar;

  const Tela24ParabensPalavras({super.key, this.aoAvancar});

  @override
  Widget build(BuildContext context) {
    return TelaResposta(
      corBalao: const Color(0xFFB9D9B1),
      corTexto: const Color(0xFF5E7049),
      titulo: 'Parabéns!',
      mensagem: 'Resposta correta!\nContinue assim, você está\nindo muito bem',
      centroTitulo: 200.3,
      centrosLinhas: const [203.3, 205.8, 202.9],
      topoMensagem: 170.2,
      // Recorte x 27–371, y 291–643 do PNG 24
      imagem: 'assets/images/figma/t24_mascote.png',
      topoImagem: 291,
      alturaImagem: 353,
      deslocamento: const Offset(3, 2), // mascote e fundo da 24: 3 px à direita e 2 px abaixo da 12
      aoAvancar: aoAvancar,
      comemorar: true,
    );
  }
}
