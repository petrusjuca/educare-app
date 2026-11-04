import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_turma.dart';

/// Tela 06 — Turma: escolher o aluno (pedagogia/design/telas_figma/06_turma1_alunos.png).
/// O PNG tem 626 × 2000 (escala 1,5572); todas as medidas aqui já estão na escala 402.
/// No Figma os cartões 4 a 8 estão 3,85 mais à direita que os 3 primeiros: mantido igual.
class Tela06TurmaAlunos extends StatelessWidget {
  final String turma;
  final ValueChanged<int>? aoTocarAluno; // índice em _alunos
  final VoidCallback? aoTrocarTurma;
  final VoidCallback? aoTocarBusca;

  const Tela06TurmaAlunos({super.key, this.turma = 'Turma 1', this.aoTocarAluno, this.aoTrocarTurma, this.aoTocarBusca});

  @override
  Widget build(BuildContext context) {
    final destaque = GoogleFonts.nunito(fontSize: 20.4, fontWeight: FontWeight.w500, color: EducareCores.azulEscuro,
        shadows: sombraTextoTurma(0x13, desfoque: 3));
    return FigmaFrame(
      altura: 1284,
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTurma(titulo: turma, alturaFrente: 171.8, alturaTras: 183.1)),
        // Nunito 500 20,4, linha de base em y 229,3
        Positioned(left: 23.9, top: 208.7, child: Text('Escolha qual aluno deseja acompanhar', style: destaque)),
        // "‹ Trocar turma": seta recortada + texto azul (linha de base 269,1)
        Positioned(
          left: 24.4, top: 248.5, width: 131, height: 28,
          child: GestureDetector(
            onTap: aoTrocarTurma,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              children: [
                Positioned(left: 0, top: 10.9, width: 4.5, height: 8.3,
                    child: Image.asset('assets/images/figma/t06_voltar.png', fit: BoxFit.fill)),
                Positioned(left: 15.3, top: 0,
                    child: Text('Trocar turma', style: destaque.copyWith(color: EducareCores.azulPrimario))),
              ],
            ),
          ),
        ),
        // Campo de busca: 341,7 × 46, cantos 13, sombra 0 4 4
        Positioned(
          left: 24.3, top: 295, width: 341.7, height: 46,
          child: GestureDetector(
            onTap: aoTocarBusca,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: EducareCores.branco, borderRadius: BorderRadius.circular(13), boxShadow: sombraTurma),
              child: Stack(
                children: [
                  Positioned(left: 13.6, top: 16.5, width: 9, height: 9,
                      child: Image.asset('assets/images/figma/t06_lupa.png', fit: BoxFit.fill)),
                  // Nunito 400 13,2, linha de base em y 320
                  Positioned(
                    left: 28.5, top: 11.7,
                    child: Text('Buscar aluno',
                        style: GoogleFonts.nunito(fontSize: 13.2, fontWeight: FontWeight.w400, color: _cinzaTexto)),
                  ),
                ],
              ),
            ),
          ),
        ),
        for (var i = 0; i < _alunos.length; i++)
          Positioned(
            left: _posicoes[i].x, top: _posicoes[i].y, width: 341.6, height: 70,
            child: _CartaoAluno(aluno: _alunos[i], pos: _posicoes[i], aoTocar: () => aoTocarAluno?.call(i)),
          ),
        // Rodapé: Nunito 600 11, linha de base em y 1233
        Positioned(
          left: 45.8, top: 1221.9,
          child: Text('Selecione um aluno para abrir o acompanhamento individual.',
              style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: _cinzaRodape)),
        ),
      ],
    );
  }
}

// Cores medidas no PNG (ainda não estão no DESIGN_TOKENS.md)
const _cinzaTexto = Color(0xFF6B6B6B);
const _cinzaRodape = Color(0xFF686864);
const _nomeAluno = Color(0xFF1E495E);
const _trilhoBarra = Color(0xFFE3E4DF);

// exemplo do Figma (no último cartão a inicial é "G", como no PNG)
const _alunos = [
  _Aluno('Pedro Leonardo', 'P', 82, EducareCores.bom, Color(0xFFFFC400), Color(0xFFCAAA53)),
  _Aluno('Carlos Rocha', 'C', 71, EducareCores.atencao, Color(0xFF92D49E), Color(0xFF79BE7C)),
  _Aluno('Miguel Lucas', 'M', 54, EducareCores.ruim, Color(0xFF94C1D4), Color(0xFF75A6BB)),
  _Aluno('Milena Lima', 'M', 82, EducareCores.bom, Color(0xFFC994D4), Color(0xFFAF70B2)),
  _Aluno('Sofia Vergara', 'S', 71, EducareCores.atencao, Color(0xFF9495D4), Color(0xFF6E72AF)),
  _Aluno('Samuel Mendes', 'S', 54, EducareCores.ruim, Color(0xFFD5A094), Color(0xFFBE967A)),
  _Aluno('Theo Sousa', 'T', 71, EducareCores.atencao, Color(0xFFB6D694), Color(0xFFAEC179)),
  _Aluno('Pedro Feitosa', 'G', 54, EducareCores.ruim, Color(0xFF92D4C7), Color(0xFF84BCBC)),
];

/// Posições medidas no PNG (escala 402): canto do cartão, centro do avatar e centro da inicial.
/// O avatar e a inicial não seguem o mesmo deslocamento dos cartões no Figma.
const _posicoes = [
  _Pos(28.9, 400.1, 64.2, 434.8, 64.2, 434.1),
  _Pos(28.9, 489.9, 64.5, 516.0, 64.5, 514.1),
  _Pos(28.9, 579.9, 64.2, 616.5, 64.2, 616.2),
  _Pos(32.8, 670.2, 64.2, 705.8, 64.2, 706.7),
  _Pos(32.8, 760.3, 64.2, 796.9, 64.2, 796.9),
  _Pos(32.8, 850.2, 64.5, 883.6, 63.9, 884.0),
  _Pos(32.8, 940.1, 68.4, 974.8, 68.1, 974.5),
  _Pos(32.8, 1030.1, 68.4, 1066.0, 68.1, 1064.4),
];

class _Aluno {
  final String nome;
  final String inicial;
  final int progresso; // %
  final Color corBarra;
  final Color corAvatar;
  final Color bordaAvatar;

  const _Aluno(this.nome, this.inicial, this.progresso, this.corBarra, this.corAvatar, this.bordaAvatar);
}

class _Pos {
  final double x, y; // canto do cartão
  final double avatarX, avatarY; // centro do círculo
  final double letraX, letraY; // centro da inicial
  const _Pos(this.x, this.y, this.avatarX, this.avatarY, this.letraX, this.letraY);
}

/// Cartão branco de um aluno: 341,6 × 70, cantos 18, sombra 0 4 4.
/// Dentro dele as posições são da tela menos o canto do cartão.
class _CartaoAluno extends StatelessWidget {
  final _Aluno aluno;
  final _Pos pos;
  final VoidCallback? aoTocar;

  const _CartaoAluno({required this.aluno, required this.pos, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final cinza = GoogleFonts.nunito(fontWeight: FontWeight.w500, color: _cinzaTexto);
    return GestureDetector(
      onTap: aoTocar,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: EducareCores.branco, borderRadius: BorderRadius.circular(18), boxShadow: sombraTurma),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Avatar: círculo 37 com borda 1 mais escura
            Positioned(
              left: pos.avatarX - pos.x - 18.5, top: pos.avatarY - pos.y - 18.5, width: 37, height: 37,
              child: DecoratedBox(
                decoration: BoxDecoration(
                    color: aluno.corAvatar, shape: BoxShape.circle, border: Border.all(color: aluno.bordaAvatar)),
              ),
            ),
            // Inicial: Nunito 800 10,2; topo da caixa = centro da maiúscula − 6,7
            Positioned(
              left: pos.letraX - pos.x - 10, top: pos.letraY - pos.y - 6.7, width: 20,
              child: Text(aluno.inicial,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 10.2, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro)),
            ),
            // Nome: Nunito 700 14 (linha de base = cartão + 25,1)
            Positioned(
              left: 69.6, top: 10.9,
              child: Text(aluno.nome,
                  style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: _nomeAluno)),
            ),
            // "Progresso": Nunito 500 9,8 (linha de base = cartão + 41,9)
            Positioned(left: 69.8, top: 32, child: Text('Progresso', style: cinza.copyWith(fontSize: 9.8))),
            // Barra 105 × 6,5
            Positioned(
              left: 69.8, top: 52,
              child: BarraTurma(
                  largura: 105, altura: 6.5, fracao: aluno.progresso / 100,
                  corTrilho: _trilhoBarra, corBarra: aluno.corBarra),
            ),
            // "82%": Nunito 500 10 (linha de base = cartão + 57,2)
            Positioned(left: 183.7, top: 47.1, child: Text('${aluno.progresso}%', style: cinza.copyWith(fontSize: 10))),
            Positioned(left: 300.5, top: 30.2, width: 5.8, height: 10.9,
                child: Image.asset('assets/images/figma/t06_seta_aluno.png', fit: BoxFit.fill)),
          ],
        ),
      ),
    );
  }
}
