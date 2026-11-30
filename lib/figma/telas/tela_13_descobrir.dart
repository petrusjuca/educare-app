import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_trilha.dart';

/// Tela 13 — Passo "Vamos descobrir" (pedagogia/design/telas_figma/13_vogal3_descobrir.png).
/// Balão e botão são iguais aos da tela 10. Diferenças medidas no PNG em relação à tela 10:
/// cabeçalho 1 px mais alto, título 1 px à esquerda e subtítulo 6 px mais abaixo.
/// Os desenhos (abelha, avião) são recortes do PNG: só existem para a vogal A.
class Tela13Descobrir extends StatelessWidget {
  /// Número do passo no círculo azul (no PNG: 3; na navegação do PDF vira 2).
  final int numeroPasso;

  /// Selo do cabeçalho (no PNG: "3 de 5").
  final String selo;
  final String vogal;
  final String palavra1; // cartão de cima (abelha)
  final String palavra2; // cartão de baixo (avião)
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;

  /// Toque num cartão: recebe a palavra (ex.: para tocar o som dela).
  final ValueChanged<String>? aoTocarPalavra;

  const Tela13Descobrir({
    super.key,
    this.numeroPasso = 3,
    this.selo = '3 de 5',
    this.vogal = 'A',
    this.palavra1 = 'abelha',
    this.palavra2 = 'avião',
    this.aoAvancar,
    this.aoVoltar,
    this.aoTocarPalavra,
  });

  @override
  Widget build(BuildContext context) {
    final v = vogal.toUpperCase();
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0, child: _CabecalhoTela13(selo: selo, aoVoltar: aoVoltar)),
        // Título 1 px à esquerda da tela 10; o subtítulo vem à parte porque está 6 px mais abaixo
        Positioned(left: -1, top: 158,
            child: TituloPasso(numero: numeroPasso, titulo: 'Vamos descobrir', subtitulo: '')),
        Positioned(
          left: 103.5, top: 188.4, width: 225,
          child: Text('Veja onde encontramos a\nvogal $v',
              style: GoogleFonts.nunito(
                  fontSize: 18.2, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro, height: 1.43)),
        ),
        // Cartões: 319 × 132, x 41; textos centrados em x 274,8 e 271,7 (medido no PNG)
        Positioned(
          left: 41, top: 256,
          child: _CartaoPalavra(
            imagem: 'assets/images/figma/t13_abelha.png',
            imagemX: 77 - 41, imagemY: 273 - 256, imagemLargura: 113,
            texto: '$v de\n$palavra1',
            centroTexto: 274.8 - 41, topoTexto: 269.0 - 256,
            aoTocar: aoTocarPalavra == null ? null : () => aoTocarPalavra!(palavra1),
          ),
        ),
        Positioned(
          left: 41, top: 431,
          child: _CartaoPalavra(
            imagem: 'assets/images/figma/t13_aviao.png',
            imagemX: 82 - 41, imagemY: 447 - 431, imagemLargura: 97,
            texto: '$v de\n$palavra2',
            centroTexto: 271.7 - 41, topoTexto: 446.0 - 431,
            aoTocar: aoTocarPalavra == null ? null : () => aoTocarPalavra!(palavra2),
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

/// Cabeçalho da tela 13: no PNG o fundo e o título estão 1 px acima da tela 10, mas a seta e o
/// selo não. Usa o CabecalhoTrilha 1 px acima e, por cima, mostra só a seta e o selo de uma
/// segunda cópia na posição normal (janelas recortadas).
class _CabecalhoTela13 extends StatelessWidget {
  final String selo;
  final VoidCallback? aoVoltar;

  const _CabecalhoTela13({required this.selo, this.aoVoltar});

  // Caixas da seta e do selo dentro do CabecalhoTrilha
  static const _janelas = [Rect.fromLTWH(18, 50, 22, 30), Rect.fromLTWH(334, 24, 44, 24)];

  @override
  Widget build(BuildContext context) {
    final cabecalho = CabecalhoTrilha(titulo: 'Trilha das vogais', selo: selo, aoVoltar: aoVoltar);
    return SizedBox(
      width: 402,
      height: 112,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: -1, child: cabecalho),
          for (final j in _janelas)
            Positioned.fromRect(
              rect: j,
              child: ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [Positioned(left: -j.left, top: -j.top, child: cabecalho)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Sombra do Figma 0 4 4 (25 % preto). Figma blur 4 = desvio 2; no Flutter desvio = raio × 0,577 + 0,5
const _sombra = [BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4))];

/// Cartão "A de abelha": 319 × 132, cantos 44, desenho à esquerda, risco no meio e texto à direita.
class _CartaoPalavra extends StatelessWidget {
  final String imagem;
  final double imagemX, imagemY, imagemLargura;
  final String texto;
  final double centroTexto, topoTexto;
  final VoidCallback? aoTocar;

  const _CartaoPalavra({
    required this.imagem,
    required this.imagemX,
    required this.imagemY,
    required this.imagemLargura,
    required this.texto,
    required this.centroTexto,
    required this.topoTexto,
    this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: Container(
        width: 319,
        height: 132,
        decoration: BoxDecoration(
            color: const Color(0xFFEBDEE6), borderRadius: BorderRadius.circular(44), boxShadow: _sombra),
        child: Stack(
          children: [
            Positioned(left: imagemX, top: imagemY, width: imagemLargura, child: Image.asset(imagem)),
            // Risco vertical: x 200–202 da tela, 101 de altura
            Positioned(left: 159, top: 15.6, width: 2, height: 101.2,
                child: Container(color: const Color(0xFFD2CED9))),
            // Nunito 800 de 32 (maiúscula medida: 23 px); 44 px entre as linhas
            Positioned(
              left: centroTexto - 70, top: topoTexto, width: 140,
              child: Text(texto,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                      fontSize: 32, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro, height: 1.375)),
            ),
          ],
        ),
      ),
    );
  }
}
