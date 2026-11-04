import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_aluno.dart';

/// Tela 07 — Aluno com gráficos (pedagogia/design/telas_figma/07_aluno_pedro_graficos.png, 487 × 2000,
/// escala 1,2114 → 402 × 1651). Tela alta: rola sozinha dentro do FigmaFrame.
/// Os 3 gráficos (tempo diário, avanço por trilha, humor da semana) são RECORTES do PNG por enquanto:
/// os dados são de exemplo do Figma. Trocar por gráficos de verdade quando houver dados reais.
class Tela07AlunoGraficos extends StatelessWidget {
  final VoidCallback? aoVerRelatorio;
  final VoidCallback? aoIniciarTrilha;
  final VoidCallback? aoPersonalizar;

  /// Toque no seletor "Essa semana".
  final VoidCallback? aoEscolherPeriodo;

  const Tela07AlunoGraficos({
    super.key,
    this.aoVerRelatorio,
    this.aoIniciarTrilha,
    this.aoPersonalizar,
    this.aoEscolherPeriodo,
  });

  static const _branco = EducareCores.branco;

  Widget _img(String arquivo, double x, double y, double l, double a, {String? descricao}) => Positioned(
        left: x, top: y, width: l, height: a,
        child: Image.asset('assets/images/figma/$arquivo', fit: BoxFit.fill, semanticLabel: descricao),
      );

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      altura: 1651,
      fundo: EducareCores.fundo,
      children: [
        // exemplo do Figma
        const Positioned(left: 0, top: 0, child: CabecalhoAluno(titulo: 'Pedro Leonardo')),
        // Ícone de capelo ao lado do nome
        _img('t07_icone_aluno.png', 248.5, 120.5, 28.1, 28.1),

        // --- Cartão "Tempo diário (em minutos)": 330,4 × 278,5, cantos 15 ---
        const Positioned(
            left: 35.4, top: 215, child: CartaoAluno(largura: 330.4, altura: 278.5, cor: _branco, raio: 15)),
        Positioned(
          left: 65.9, top: 231.6,
          child: Text('Tempo diário (em minutos)', style: nunitoAluno(15.2, FontWeight.w800, CoresAluno.titulo)),
        ),
        // Gráfico de barras (recorte; o seletor "Essa semana" foi apagado do recorte e é desenhado abaixo)
        _img('t07_grafico_tempo.png', 62.7, 274.9, 268.3, 198.9, descricao: 'Gráfico do tempo diário da semana'),
        // Seletor "Essa semana ⌄" com linha embaixo
        Positioned(
          left: 242.6, top: 279.7,
          child: Text('Essa semana', style: nunitoAluno(10, FontWeight.w400, const Color(0xFF969696))),
        ),
        _img('t07_seta_baixo.png', 315.3, 283.1, 10.7, 7.4),
        Positioned(left: 236.1, top: 297.2, width: 102.3, height: 0.8, child: Container(color: const Color(0xFFE7E7E7))),
        Positioned(
          left: 236.1, top: 279, width: 102.3, height: 20,
          child: GestureDetector(onTap: aoEscolherPeriodo, behavior: HitTestBehavior.opaque),
        ),

        // Legenda "- - - - Média" (fora do cartão)
        _img('t07_legenda_media.png', 48.7, 507.7, 34.7, 6.6),
        Positioned(
          left: 90.7, top: 504.2,
          child: Text('Média', style: nunitoAluno(10, FontWeight.w400, const Color(0xFF8A8884))),
        ),

        // --- Dois cartões pequenos: 160,2 × 86,1, cantos 20 ---
        const Positioned(
            left: 31.5, top: 528.3, child: CartaoAluno(largura: 160.2, altura: 86.1, cor: _branco, raio: 20)),
        const Positioned(
            left: 211.6, top: 528.3, child: CartaoAluno(largura: 160.2, altura: 86.1, cor: _branco, raio: 20)),
        Positioned(
          left: 45.4, top: 540.1,
          child: Text('Tempo médio de uso', style: nunitoAluno(12.1, FontWeight.w800, CoresAluno.cinzaRotulo)),
        ),
        Positioned(
          left: 45.2, top: 562.2,
          // exemplo do Figma
          child: Text('45 min', style: nunitoAluno(25.3, FontWeight.w900, EducareCores.bom)),
        ),
        Positioned(
          left: 227.8, top: 536.1,
          child: Text('Tempo médio de\nresposta', style: nunitoAluno(12.1, FontWeight.w800, CoresAluno.cinzaRotulo)),
        ),
        Positioned(
          left: 221.2, top: 568.8,
          // exemplo do Figma
          child: Text('1 min e 30s', style: nunitoAluno(25.3, FontWeight.w900, const Color(0xFF5A99B4))),
        ),

        // --- Cartão "Avanço em cada trilha": 373,1 × 232,9, cantos 40 ---
        const Positioned(
            left: 15.1, top: 658, child: CartaoAluno(largura: 373.1, altura: 232.9, cor: _branco, raio: 40)),
        Positioned(
          left: 45, top: 674.8,
          child: Text('Avanço em cada trilha', style: nunitoAluno(15.2, FontWeight.w800, CoresAluno.titulo)),
        ),
        // Barras por trilha + nomes + eixo 00–100 (recorte)
        _img('t07_grafico_trilhas.png', 40.4, 708.3, 332.7, 162.6, descricao: 'Gráfico do avanço em cada trilha'),

        // --- Cartão "Variações de humor durante a semana": 350,7 × 351,5, cantos 26 ---
        const Positioned(
            left: 25.1, top: 926.3, child: CartaoAluno(largura: 350.7, altura: 351.5, cor: _branco, raio: 26)),
        Positioned(
          left: 46, top: 938.8,
          child: Text('Variações de humor durante a semana',
              style: nunitoAluno(15.2, FontWeight.w800, CoresAluno.titulo)),
        ),
        // Emojis do eixo (de cima para baixo: feliz, triste, bravo, cansado, ansioso)
        _img('t07_emoji_feliz.png', 57.8, 980.7, 31.4, 31.4, descricao: 'feliz'),
        _img('t07_emoji_triste.png', 58.6, 1035.1, 29.7, 30.5, descricao: 'triste'),
        _img('t07_emoji_bravo.png', 57, 1089.6, 30.5, 30.5, descricao: 'bravo'),
        _img('t07_emoji_cansado.png', 54.5, 1147.4, 32.2, 32.2, descricao: 'cansado'),
        _img('t07_emoji_ansioso.png', 52.8, 1208.5, 34.7, 36.3, descricao: 'ansioso'),
        // Grade + linha do humor + dias (recorte)
        _img('t07_grafico_humor.png', 94.9, 984, 241, 279, descricao: 'Gráfico do humor da semana'),

        // --- Cartão creme "Atenção necessária!": 342,2 × 122,9, cantos 35 ---
        const Positioned(
            left: 30.9, top: 1315.4,
            child: CartaoAluno(largura: 342.2, altura: 122.9, cor: CoresAluno.creme, raio: 35)),
        Positioned(
          left: 67.3, top: 1335.1,
          // ATENÇÃO: o app não analisa nada; texto de exemplo do Figma, decidir com a Juliane
          child: Text.rich(TextSpan(children: [
            TextSpan(text: 'Atenção ', style: nunitoAluno(16.1, FontWeight.w800, const Color(0xFFC5A71F))),
            TextSpan(text: 'necessária!', style: nunitoAluno(16.1, FontWeight.w800, const Color(0xFF4189AB))),
          ])),
        ),
        Positioned(
          left: 66.8, top: 1360.8,
          // ATENÇÃO: o app não analisa nada; texto de exemplo do Figma, decidir com a Juliane
          child: Text('Trilha 3 está abaixo do esperado.',
              style: nunitoAluno(14.3, FontWeight.w400, const Color(0xFF6D6A61))),
        ),
        Positioned(
          left: 127.1, top: 1390.4,
          child: BotaoChipAluno(texto: 'VER RELATÓRIO INDIVIDUAL', aoTocar: aoVerRelatorio),
        ),
        Positioned(
          left: 298.8, top: 1391.7, width: 32.2, height: 31.4,
          child: IconeBotaoAluno(
              arquivo: 't07_seta_circulo.png', aoTocar: aoVerRelatorio, descricao: 'Ver relatório individual'),
        ),

        // --- Botão e link do fim ---
        Positioned(left: 63.9, top: 1506.4, child: BotaoIniciarTrilha(aoTocar: aoIniciarTrilha)),
        Positioned(left: 130, top: 1573.2, child: LinkPersonalizar(aoTocar: aoPersonalizar)),
      ],
    );
  }
}
