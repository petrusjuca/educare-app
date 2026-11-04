import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';
import '../../core/widgets/figma_frame.dart';
import '../../core/widgets/mascote_vivo.dart';

/// Tela 09 — Mapa da Trilha das vogais (pedagogia/design/telas_figma/09_trilha_vogais_mapa.png, 402 × 1498).
///
/// O mapa rola. A barra Perfil/Atividades/Configurações fica FIXA no rodapé: no PNG ela está
/// a 12 px da borda de baixo da primeira tela (y 794–862 de 874), no meio do caminho, o que só
/// faz sentido para um elemento "fixo ao rolar". O PNG sem a barra (referencias/03_app_telas)
/// tem o caminho remendado por baixo dela, outro sinal de que a barra flutua sobre o mapa.
class Tela09TrilhaVogais extends StatelessWidget {
  final VoidCallback? aoVoltar;
  final VoidCallback? aoAbrirMenu;

  /// Toque num cartão "Letra X": recebe 'A', 'E', 'I', 'O' ou 'U'.
  final ValueChanged<String>? aoTocarLetra;
  final VoidCallback? aoTocarPerfil;
  final VoidCallback? aoTocarAtividades;
  final VoidCallback? aoTocarConfiguracoes;

  /// Toque numa pecinha colorida do topo ('A'…'U') ou no título "VOGAIS" ('AEIOU').
  final ValueChanged<String>? aoTocarVogalTopo;

  /// Letra que a criança deve fazer agora: o cartão dela pulsa devagar ("me toque!").
  final String? letraAtual;

  const Tela09TrilhaVogais({
    super.key,
    this.aoVoltar,
    this.aoAbrirMenu,
    this.aoTocarLetra,
    this.aoTocarPerfil,
    this.aoTocarAtividades,
    this.aoTocarConfiguracoes,
    this.letraAtual,
    this.aoTocarVogalTopo,
  });

  static const double _altura = 1498;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EducareCores.fundo,
      body: LayoutBuilder(
        builder: (context, tela) {
          // Mesma escala da FigmaFrame, para a barra ficar do mesmo tamanho do mapa
          final escala = (tela.maxWidth / larguraFigma).clamp(0.0, tela.maxHeight / alturaFigma).toDouble();
          final esquerda = (tela.maxWidth - larguraFigma * escala) / 2;
          return Stack(
            children: [
              Positioned.fill(
                child: FigmaFrame(altura: _altura, fundo: EducareCores.fundo, children: _mapa()),
              ),
              // Barra fixa: x 12, 378 × 68, 12 px acima da borda de baixo da tela
              Positioned(
                left: esquerda + 12 * escala,
                bottom: 12 * escala,
                width: 378 * escala,
                height: 68 * escala,
                child: FittedBox(
                  child: _BarraInferior(
                    aoTocarPerfil: aoTocarPerfil,
                    aoTocarAtividades: aoTocarAtividades,
                    aoTocarConfiguracoes: aoTocarConfiguracoes,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _mapa() {
    return [
      // --- Cabeçalho (rola junto com o mapa) ---
      Positioned(left: 0, top: 0, width: 402, height: 200, child: CustomPaint(painter: _FundoCabecalho())),
      Positioned(left: 16, top: 17,
          child: _BotaoRedondo(cor: const Color(0xFF76AFC8), icone: _Seta(), aoTocar: aoVoltar)),
      Positioned(left: 345, top: 17,
          child: _BotaoRedondo(cor: const Color(0xFF81B4CB), icone: _Menu(), aoTocar: aoAbrirMenu)),
      // "VOGAIS": maiúscula de 26 px → Nunito 900 de 36,3; sombra igual à do título do CabecalhoTrilha
      Positioned(
        left: 30.6, top: 74.7,
        child: Text('VOGAIS',
            style: GoogleFonts.nunito(fontSize: 36.3, fontWeight: FontWeight.w900, color: EducareCores.branco,
                shadows: const [Shadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2))])),
      ),
      for (final p in _pecas) ...[
        Positioned(
          left: p.cx - 17, top: p.cy - 17, width: 34, height: 34,
          child: Transform.rotate(
            angle: p.graus * math.pi / 180,
            child: Container(
                decoration:
                    BoxDecoration(color: p.cor, borderRadius: BorderRadius.circular(8.5), boxShadow: _sombra4)),
          ),
        ),
        // A letra não gira junto com a peça (medido no PNG)
        Positioned(
          left: p.lx - 15, top: p.ly - 15.25, width: 30, height: 30,
          child: Center(
            child: Text(p.letra,
                style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w900, color: EducareCores.branco)),
          ),
        ),
      ],
      // Áreas de toque (invisíveis) das pecinhas e do título: falam a vogal / as 5 vogais
      if (aoTocarVogalTopo != null) ...[
        Positioned(left: 28, top: 76, width: 170, height: 50,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => aoTocarVogalTopo!('AEIOU'))),
        for (final p in _pecas)
          Positioned(left: p.cx - 22, top: p.cy - 22, width: 44, height: 44,
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => aoTocarVogalTopo!(p.letra))),
      ],
      // --- Caminho (recorte com fundo transparente; fica por baixo dos cartões) ---
      Positioned(left: 117, top: 278, width: 190,
          child: Image.asset('assets/images/figma/t09_caminho.png')),
      // --- Desenhos (recortes com a sombra oval de cada um) ---
      for (final d in _desenhos)
        Positioned(left: d.x, top: d.y, width: d.largura, child: Image.asset('assets/images/figma/${d.arquivo}')),
      // Mascotes vivos (peças do Figma com fundo transparente)
      MascoteVivo.posicionado(
        imagem: 'assets/images/figma/mascote_mapa_feliz.png',
        mascote: const Rect.fromLTWH(274, 256, 108, 108),
        sombra: 'assets/images/figma/mascote_mapa_feliz_sombra.png',
        sombraEm: const Rect.fromLTWH(309, 343, 64, 24),
      ),
      MascoteVivo.posicionado(
        imagem: 'assets/images/figma/mascote_mapa_triste.png',
        mascote: const Rect.fromLTWH(275, 1169, 126, 126),
        sombra: 'assets/images/figma/mascote_mapa_triste_sombra.png',
        sombraEm: const Rect.fromLTWH(296, 1249, 86, 33),
        jeito: JeitoMascote.confuso,
      ),
      // --- Cartões das letras ---
      for (final c in _cartoes)
        Positioned(
          left: c.x, top: c.y,
          child: Pulsar(
            ligado: c.letra == letraAtual,
            amplitude: 0.06,
            child: _CartaoLetra(c, aoTocar: aoTocarLetra == null ? null : () => aoTocarLetra!(c.letra)),
          ),
        ),
    ];
  }
}

// Sombras do Figma. Figma blur B = desvio B/2; no Flutter desvio = blurRadius × 0,577 + 0,5.
// 0 4 4 (25 % preto): botões e peças do cabeçalho.
const _sombra4 = [BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4))];
// 0 5 10 (12 % de #173B66): cartões e barra inferior (medido no PNG).
const _sombraCartao = [BoxShadow(color: Color(0x1F173B66), blurRadius: 7.8, offset: Offset(0, 5))];

/// Fundo do cabeçalho: azul até 171,7, faixa clara até 184 (cantos de baixo 15) e o oval claro.
class _FundoCabecalho extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const r = Radius.circular(15);
    final tras = RRect.fromLTRBAndCorners(0, -20, 402, 184, bottomLeft: r, bottomRight: r);
    canvas.drawRRect(tras.shift(const Offset(0, 4)),
        Paint()..color = const Color(0x40000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    canvas.drawRRect(tras, Paint()..color = EducareCores.azulClaro);
    canvas.drawRRect(RRect.fromLTRBAndCorners(0, -20, 402, 171.7, bottomLeft: r, bottomRight: r),
        Paint()..color = EducareCores.azulPrimario);
    // Oval do canto direito: centro (347,5; 42,5), raios 69 × 45,5 (sai da tela; a moldura corta)
    canvas.drawOval(const Rect.fromLTRB(278.5, -3, 416.5, 88), Paint()..color = const Color(0xFF65A3BF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Botão redondo do cabeçalho (40 × 40). A cor já é o branco 18 % misturado com o fundo:
/// assim a sombra não aparece através do botão (no Figma ela não aparece).
class _BotaoRedondo extends StatelessWidget {
  final Color cor;
  final CustomPainter icone;
  final VoidCallback? aoTocar;

  const _BotaoRedondo({required this.cor, required this.icone, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: cor, shape: BoxShape.circle, boxShadow: _sombra4),
        child: CustomPaint(painter: icone),
      ),
    );
  }
}

/// "<" branco (na tela: (40; 30,3) → (33,3; 37) → (40; 43,7); o botão começa em 16, 17).
class _Seta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = EducareCores.branco
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..moveTo(24, 13.3)..lineTo(17.3, 20)..lineTo(24, 26.7), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Três traços brancos (na tela: x 358,3–371,7, y 33, 37 e 41; o botão começa em 345, 17).
class _Menu extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = EducareCores.branco
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final y in const [16.0, 20.0, 24.0]) {
      canvas.drawLine(Offset(14.2, y), Offset(25.8, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peça colorida do cabeçalho: centro da peça, giro (graus, + = horário) e centro da letra.
class _Peca {
  final String letra;
  final Color cor;
  final double cx, cy, graus, lx, ly;
  const _Peca(this.letra, this.cor, this.cx, this.cy, this.graus, this.lx, this.ly);
}

const _pecas = [
  _Peca('A', Color(0xFFFFD95A), 216.0, 130.0, 0, 217.0, 129.0),
  _Peca('E', Color(0xFFFF8A7A), 254.9, 119.9, 7, 254.9, 121.0),
  _Peca('I', Color(0xFF63C98A), 296.1, 128.0, 0, 296.6, 129.5),
  _Peca('O', Color(0xFF8FC7FF), 335.7, 144.8, -7, 336.3, 145.5),
  _Peca('U', Color(0xFFA98BEA), 372.9, 122.9, -5.25, 372.5, 123.5),
];

/// Recorte do PNG e sua posição na tela.
class _Desenho {
  final String arquivo;
  final double x, y, largura;
  const _Desenho(this.arquivo, this.x, this.y, this.largura);
}

const _desenhos = [
  _Desenho('t09_sapo.png', 16, 425, 87),
  _Desenho('t09_abelha.png', 314, 628, 65),
  _Desenho('t09_aviao.png', 26, 924, 96),
];

/// Um cartão "Letra X" (146 × 82): posição, cores e ícone, como no PNG.
/// I e O (bloqueadas) têm tons um pouco diferentes no Figma; o U tem o subtítulo mais à esquerda.
class _Cartao {
  final String letra;
  final double x, y;
  final Color fundo, corTitulo, corSub;
  final double subX;
  final String icone;
  final double iconeX, iconeY, iconeLargura;
  const _Cartao(this.letra, this.x, this.y, this.fundo, this.corTitulo, this.corSub, this.subX, this.icone,
      this.iconeX, this.iconeY, this.iconeLargura);
}

const _azulCartao = Color(0xFFEAF4FF);
const _tituloEscuro = Color(0xFF173B66);
const _subEscuro = Color(0xFF7190AF);

const _cartoes = [
  _Cartao('A', 36, 229, _azulCartao, _tituloEscuro, _subEscuro, 14.5, 't09_check.png', 107, 9, 26),
  _Cartao('E', 200, 419, _azulCartao, _tituloEscuro, _subEscuro, 14.5, 't09_check.png', 107, 9, 26),
  _Cartao('I', 50, 612, Color(0xFFF1F5F7), Color(0xFFB0C0CE), Color(0xFFB0C0CE), 14.5, 't09_cadeado_i.png', 113, 13, 14),
  _Cartao('O', 149, 953, Color(0xFFF1F5F8), Color(0xFFA9BAC9), Color(0xFFA9BAC9), 14.5, 't09_cadeado_o.png', 113, 13, 14),
  _Cartao('U', 94, 1222, Color(0xFFB1D2E0), _tituloEscuro, _subEscuro, 4.5, 't09_trofeu.png', 93, 25, 35),
];

class _CartaoLetra extends StatelessWidget {
  final _Cartao c;
  final VoidCallback? aoTocar;

  const _CartaoLetra(this.c, {this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: Container(
        width: 146,
        height: 82,
        decoration: BoxDecoration(color: c.fundo, borderRadius: BorderRadius.circular(18), boxShadow: _sombraCartao),
        child: Stack(
          children: [
            // "Letra A": maiúscula de 12 px → Nunito 900 de 16,7
            Positioned(
              left: 14, top: 13.4,
              child: Text('Letra ${c.letra}',
                  style: GoogleFonts.nunito(fontSize: 16.7, fontWeight: FontWeight.w900, color: c.corTitulo)),
            ),
            Positioned(
              left: c.subX, top: 40.9,
              child: Text('Som e palavras',
                  style: GoogleFonts.nunito(fontSize: 10.5, fontWeight: FontWeight.w800, color: c.corSub)),
            ),
            Positioned(left: c.iconeX, top: c.iconeY, width: c.iconeLargura,
                child: Image.asset('assets/images/figma/${c.icone}')),
          ],
        ),
      ),
    );
  }
}

/// Barra inferior branca (378 × 68, cantos 18) com Perfil, Atividades (ativa) e Configurações.
class _BarraInferior extends StatelessWidget {
  final VoidCallback? aoTocarPerfil;
  final VoidCallback? aoTocarAtividades;
  final VoidCallback? aoTocarConfiguracoes;

  const _BarraInferior({this.aoTocarPerfil, this.aoTocarAtividades, this.aoTocarConfiguracoes});

  @override
  Widget build(BuildContext context) {
    // Centro de cada aba medido no PNG (relativo à barra): 67,5 · 198 · 310
    return Container(
      width: 378,
      height: 68,
      decoration: BoxDecoration(
          color: EducareCores.branco, borderRadius: BorderRadius.circular(18), boxShadow: _sombraCartao),
      child: Stack(
        children: [
          // Fundo da aba ativa: 68 × 36, x 176, y 802 da tela
          Positioned(left: 164, top: 8, width: 68, height: 36,
              child: Container(
                  decoration:
                      BoxDecoration(color: const Color(0xFFE4F1FF), borderRadius: BorderRadius.circular(18)))),
          Positioned(left: 58, top: 16, width: 18, child: Image.asset('assets/images/figma/t09_icone_perfil.png')),
          Positioned(left: 187, top: 18, width: 22,
              child: Image.asset('assets/images/figma/t09_icone_atividades.png')),
          Positioned(left: 302, top: 16, width: 16,
              child: Image.asset('assets/images/figma/t09_icone_configuracoes.png')),
          _rotulo('Perfil', 67.5, const Color(0xFF9FB3C7), FontWeight.w600),
          _rotulo('Atividades', 198, const Color(0xFF4F8DF7), FontWeight.w800),
          _rotulo('Configurações', 310, const Color(0xFF9FB3C7), FontWeight.w600),
          // Áreas de toque (uma por aba)
          _toque(67.5, aoTocarPerfil),
          _toque(198, aoTocarAtividades),
          _toque(310, aoTocarConfiguracoes),
        ],
      ),
    );
  }

  // Rótulo de 10 px centrado na aba (linha de base em y 850 da tela)
  Widget _rotulo(String texto, double centro, Color cor, FontWeight peso) {
    return Positioned(
      left: centro - 50, top: 45.45, width: 100,
      child: Text(texto,
          textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 10, fontWeight: peso, color: cor)),
    );
  }

  Widget _toque(double centro, VoidCallback? aoTocar) {
    return Positioned(
      left: centro - 50, top: 0, width: 100, height: 68,
      child: GestureDetector(onTap: aoTocar, behavior: HitTestBehavior.opaque),
    );
  }
}
