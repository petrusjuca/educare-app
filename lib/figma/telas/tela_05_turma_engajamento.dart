import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_turma.dart';

/// Tela 05 — Turma: engajamento e progresso das trilhas
/// (pedagogia/design/telas_figma/05_turma1_engajamento_trilhas.png, 402 × 1284, escala 1).
/// Todas as posições são as medidas no PNG. A rosca é desenhada com os ângulos do Figma
/// (lá ela não é proporcional a 6 ativos / 2 inativos).
class Tela05TurmaEngajamento extends StatelessWidget {
  final String turma;
  final ValueChanged<int>? aoTocarTrilha; // índice em _trilhas
  final VoidCallback? aoAbrirRelatorios;

  const Tela05TurmaEngajamento({super.key, this.turma = 'Turma 1', this.aoTocarTrilha, this.aoAbrirRelatorios});

  @override
  Widget build(BuildContext context) {
    final tituloSecao = GoogleFonts.nunito(
        fontSize: 24, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro, shadows: sombraTextoTurma(0x19));
    final legenda = GoogleFonts.nunito(
        fontSize: 16.1, fontWeight: FontWeight.w800, color: _cinzaLegenda, shadows: sombraTextoTurma(0x0C));
    return FigmaFrame(
      altura: 1284,
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTurma(titulo: turma, alturaFrente: 170.4, alturaTras: 184)),

        // --- Engajamento na Plataforma ---
        Positioned(left: 20, top: 224, width: 11, height: 24,
            child: Image.asset('assets/images/figma/t05_marcador.png')),
        Positioned(left: 34.5, top: 219.3, child: Text('Engajamento na Plataforma', style: tituloSecao)),
        // Legenda: quadrados 22 × 22, cantos 3
        Positioned(left: 35, top: 317.5, width: 22, height: 22,
            child: _quadrado(EducareCores.azulPrimario)),
        Positioned(left: 35, top: 355.5, width: 22, height: 22,
            child: _quadrado(EducareCores.azulEscuro)),
        Positioned(left: 63, top: 317.5, child: Text('$_ativos Alunos Ativos', style: legenda)),
        Positioned(left: 63, top: 355.3, child: Text('$_inativos Alunos Inativos', style: legenda)),
        // Rosca: centro (304,5; 346,9)
        Positioned(left: 225, top: 268, width: 160, height: 160, child: CustomPaint(painter: _Rosca())),
        // Total no meio: Nunito 900 20, centro da tinta em x 298
        Positioned(
          left: 278, top: 333.3, width: 40,
          child: Text('${_ativos + _inativos}',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                  fontSize: 20, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro,
                  shadows: sombraTextoTurma(0x3D))),
        ),

        // --- Progresso das Trilhas ---
        Positioned(left: 19, top: 466, width: 11, height: 24,
            child: Image.asset('assets/images/figma/t05_marcador.png')),
        Positioned(left: 34.5, top: 465.3, child: Text('Progresso das Trilhas', style: tituloSecao)),
        // Balão verde 233 × 97, cantos 23, sombra 0 4 4
        Positioned(
          left: 90, top: 529, width: 233, height: 97,
          child: DecoratedBox(
              decoration: BoxDecoration(
                  color: _verdeBalao, borderRadius: BorderRadius.circular(23), boxShadow: sombraTurma)),
        ),
        // 3 linhas centradas, 20 entre as linhas; primeira linha de base em y 562,1
        Positioned(
          left: 90, top: 547.3, width: 233,
          child: Text(_mensagem,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                  fontSize: 15, fontWeight: FontWeight.w700, color: _verdeTexto, height: 1.3333,
                  shadows: sombraTextoTurma(0x11))),
        ),
        // Cartão de fora: 366 × 494, cantos 22, borda 1 azulada, sombra leve
        Positioned(
          left: 18, top: 649, width: 366, height: 494,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _fundoCartao,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _bordaCartao),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 4))],
            ),
          ),
        ),
        for (var i = 0; i < _trilhas.length; i++)
          Positioned(
            left: 26, top: _posicoes[i].topo, width: 342, height: _posicoes[i].altura,
            child: _CartaoTrilha(trilha: _trilhas[i], pos: _posicoes[i], aoTocar: () => aoTocarTrilha?.call(i)),
          ),

        // Botão "Relatórios individuais": 272 × 57, cantos 28,5, sombra 0 4 4
        Positioned(
          left: 52, top: 1182, width: 272, height: 57,
          child: GestureDetector(
            onTap: aoAbrirRelatorios,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: EducareCores.azulEscuro, borderRadius: BorderRadius.circular(28.5), boxShadow: sombraTurma),
              child: Stack(
                children: [
                  // Nunito 700 18, linha de base em y 1215
                  Positioned(
                    left: 22.7, top: 14.8,
                    child: Text('Relatórios individuais',
                        style: GoogleFonts.nunito(
                            fontSize: 18, fontWeight: FontWeight.w700, color: EducareCores.branco)),
                  ),
                  Positioned(left: 220, top: 14, width: 30, height: 30,
                      child: Image.asset('assets/images/figma/t05_seta_relatorios.png')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _quadrado(Color cor) =>
      DecoratedBox(decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3)));
}

// Cores medidas no PNG (ainda não estão no DESIGN_TOKENS.md)
const _cinzaLegenda = Color(0xFF5E5D5C);
const _verdeBalao = Color(0xFFC5E1A0);
const _verdeTexto = Color(0xFF5E7049);
const _fundoCartao = Color(0xFFFCFBF7);
const _bordaCartao = Color(0xFFE8EEF3);
const _tituloTrilha = Color(0xFF123158);
const _subtituloTrilha = Color(0xFF5C7491);
const _trilhoBarra = Color(0xFFEEF2F6);

// exemplo do Figma
const _ativos = 6;
const _inativos = 2;
const _mensagem = 'Que bom! todos os alunos\nestão com o apredizado\ndentro do esperado';

// exemplo do Figma
const _trilhas = [
  _Trilha('Trilha das vogais', 1, 5, 72, Color(0xFF589DBC), Color(0xFF589DBC), 'vogais'),
  _Trilha('Trilha do alfabeto', 2, 4, 41, Color(0xFFBC7B58), Color(0xFFBC7B58), 'alfabeto'),
  // No Figma a barra desta trilha está em 58,5 %, mas o texto diz 10 %
  _Trilha('Trilha da formação de sílabas', 3, 6, 10, Color(0xFF93D4C7), Color(0xFF71B4C1), 'silabas', barra: 0.585),
  _Trilha('Trilha da formação de palavras 1', 1, 5, 72, Color(0xFFFFC300), Color(0xFFBC9C58), 'palavras1'),
  _Trilha('Trilha da formação de palavras 2', 2, 4, 41, Color(0xFFADBC58), Color(0xFFB7C56D), 'palavras2'),
  _Trilha('Trilha das palavras', 3, 6, 10, Color(0xFFBA58BC), Color(0xFFC06EC5), 'palavras'),
];

/// Posições medidas no PNG (o espaçamento do Figma não é regular):
/// topo e altura do cartão, topo do círculo, topo da seta "›" e o recorte do ícone
/// (posição em relação ao canto do círculo, tamanho).
const _posicoes = [
  _Pos(669, 70, 679, 703, 11, 12, 22, 22),
  _Pos(748, 70, 759, 781, 12, 12, 20, 21),
  _Pos(827, 69, 839, 859, 10, 10, 22, 21),
  _Pos(906, 69, 917, 932, 15, 10, 14, 21),
  _Pos(984, 70, 995, 1015, 12, 13, 18, 18),
  _Pos(1062, 70, 1075, 1095, 12, 15, 20, 15),
];

class _Trilha {
  final String nome;
  final int unidade;
  final int atividades;
  final int progresso; // %
  final Color corCirculo;
  final Color corBarra;
  final String icone; // assets/images/figma/t05_icone_<icone>.png
  final double? barra; // fração desenhada, só quando o Figma difere do %

  const _Trilha(this.nome, this.unidade, this.atividades, this.progresso, this.corCirculo, this.corBarra, this.icone,
      {this.barra});
}

class _Pos {
  final double topo, altura, topoCirculo, topoSeta;
  final double iconeX, iconeY, iconeL, iconeA;
  const _Pos(this.topo, this.altura, this.topoCirculo, this.topoSeta, this.iconeX, this.iconeY, this.iconeL,
      this.iconeA);
}

/// Cartão de uma trilha (342 de largura, cantos 18, borda 1, sombra azulada).
/// Dentro dele as posições são da tela menos o canto do cartão (26, topo).
class _CartaoTrilha extends StatelessWidget {
  final _Trilha trilha;
  final _Pos pos;
  final VoidCallback? aoTocar;

  const _CartaoTrilha({required this.trilha, required this.pos, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final c = pos.topoCirculo - pos.topo; // topo do círculo dentro do cartão
    return Apertavel(
      aoTocar: aoTocar,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _fundoCartao,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _bordaCartao),
          boxShadow: const [BoxShadow(color: Color(0x1C123158), blurRadius: 6, offset: Offset(0, 4))],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Círculo 44 × 44 em x 36 + ícone recortado
            Positioned(left: 10, top: c, width: 44, height: 44,
                child: DecoratedBox(decoration: BoxDecoration(color: trilha.corCirculo, shape: BoxShape.circle))),
            Positioned(
              left: 10 + pos.iconeX, top: c + pos.iconeY, width: pos.iconeL, height: pos.iconeA,
              child: Image.asset('assets/images/figma/t05_icone_${trilha.icone}.png'),
            ),
            // Nome: Nunito 700 12 (linha de base = círculo + 9,9)
            Positioned(
              left: 66, top: c - 2.3,
              child: Text(trilha.nome,
                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: _tituloTrilha)),
            ),
            // "Unidade 1 • 5 atividades": Nunito 400 10 (linha de base = círculo + 26)
            Positioned(
              left: 66, top: c + 15.9,
              child: Text('Unidade ${trilha.unidade} • ${trilha.atividades} atividades',
                  style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w400, color: _subtituloTrilha)),
            ),
            // Barra 168 × 9 em x 92
            Positioned(
              left: 66, top: c + 35,
              child: BarraTurma(
                  largura: 168, altura: 9, fracao: trilha.barra ?? trilha.progresso / 100,
                  corTrilho: _trilhoBarra, corBarra: trilha.corBarra),
            ),
            // "72%": Nunito 800 11 (linha de base = círculo + 43)
            Positioned(
              left: 240.4, top: c + 31.9,
              child: Text('${trilha.progresso}%',
                  style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w800, color: _tituloTrilha)),
            ),
            Positioned(left: 322, top: pos.topoSeta - pos.topo, width: 6, height: 10,
                child: Image.asset('assets/images/figma/t05_seta_trilha.png')),
          ],
        ),
      ),
    );
  }
}

/// Rosca de engajamento com os valores do PNG: fatias com raios diferentes e
/// cortes retos em 140,9°, 215,4° e 320,1° (sentido horário a partir das 3 h), sombra 0 4 4.
class _Rosca extends CustomPainter {
  // Centro (304,5; 346,9) na tela; a caixa começa em (225, 268)
  static const _centro = Offset(304.5 - 225, 346.9 - 268);

  // (início°, fim°, raio interno, raio externo, cor)
  static const _fatias = [
    (140.9, 215.4, 59.5, 69.5, Color(0xFFCFCFCF)), // cinza (sem dado no Figma)
    (215.4, 320.1, 39.9, 69.1, EducareCores.azulEscuro), // inativos
    (320.1, 500.9, 34.9, 68.7, EducareCores.azulPrimario), // ativos
  ];

  Path _fatia(double ini, double fim, double ri, double re) {
    const grau = 3.141592653589793 / 180;
    final a = ini * grau;
    final s = (fim - ini) * grau;
    return Path()
      ..arcTo(Rect.fromCircle(center: _centro, radius: re), a, s, true)
      ..arcTo(Rect.fromCircle(center: _centro, radius: ri), a + s, -s, false)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sombra = Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    for (final f in _fatias) {
      canvas.drawPath(_fatia(f.$1, f.$2, f.$3, f.$4).shift(const Offset(0, 4)), sombra);
    }
    for (final f in _fatias) {
      canvas.drawPath(_fatia(f.$1, f.$2, f.$3, f.$4), Paint()..color = f.$5);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
