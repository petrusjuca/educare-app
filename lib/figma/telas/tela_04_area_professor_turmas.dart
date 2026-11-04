import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_entrada.dart';

// Cores medidas no PNG que ainda não estão no EducareCores
const _corNome = Color(0xFF193746); // nome do aluno e "N alunos"
const _corCinzaBorda = Color(0xFFE4E4E3); // borda do painel, dos cartõezinhos e linha divisória
const _corBordaCartao = Color(0xFF93C0D4); // borda fina do cartão da turma
const _corSelo = Color(0xFF2E6486); // selo com o número de alunos (branco 14 % sobre o azul escuro)

/// Tela 04 — Área do professor com as turmas (pedagogia/design/telas_figma/04_area_professor_turmas.png,
/// 402 × 1620, rola na vertical). Só a seta de "Ver turma" é recorte; o resto é desenhado com as medidas do PNG.
class Tela04AreaProfessorTurmas extends StatelessWidget {
  /// Os três pontinhos do canto de cima.
  final VoidCallback? aoMenu;

  /// "Ver turma ›" de um cartão; recebe o número da turma (1 a 4).
  final ValueChanged<int>? aoVerTurma;

  const Tela04AreaProfessorTurmas({super.key, this.aoMenu, this.aoVerTurma});

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      altura: 1620,
      fundo: EducareCores.fundo,
      children: [
        // Cabeçalho: azul até 175, faixa clara até 188
        const FundoCabecalhoEntrada(topo: -20, fimFrente: 175, fimTras: 188),
        // Três pontinhos brancos (6,4 px, a cada 9,4 px)
        Positioned(
          left: 354, top: 36, width: 34, height: 22,
          child: GestureDetector(
            onTap: aoMenu,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              children: [
                for (final x in const [359.9, 369.3, 378.8])
                  Positioned(
                    left: x - 354, top: 44 - 36, width: 6.4, height: 6.4,
                    child: const DecoratedBox(
                        decoration: BoxDecoration(color: EducareCores.branco, shape: BoxShape.circle)),
                  ),
              ],
            ),
          ),
        ),
        // "Área Professor": maiúscula 19,8 px → 28,1; linha de base 103,1
        Positioned(
          left: 24.1, top: 74.7,
          child: Text('Área Professor',
              style: GoogleFonts.nunito(
                  fontSize: 28.1, fontWeight: FontWeight.w800, color: EducareCores.branco, shadows: sombraTextoEntrada)),
        ),
        // Subtítulo em 2 linhas (linhas de base 131,9 e 150,9); a 2ª começa ~1,9 px mais à direita no PNG
        Positioned(
          left: 22.0, top: 117.8,
          child: Text('Acesse o desempenho e as atividades', style: _estiloSubtitulo),
        ),
        Positioned(
          left: 23.9, top: 136.8,
          child: Text('de cada turma.', style: _estiloSubtitulo),
        ),
        // "Suas turmas": "S" de 226,1 a 241,2 → 20,9; linha de base 241,0
        Positioned(
          left: 28.2, top: 219.9,
          child: Text('Suas turmas',
              style: GoogleFonts.nunito(
                  fontSize: 20.9, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro, shadows: sombraTextoEntrada)),
        ),
        // Linha de base 260,0
        Positioned(
          left: 28.3, top: 247.9,
          child: Text('Selecione uma turma para acompanhar seus alunos.',
              style: GoogleFonts.nunito(
                  fontSize: 12, fontWeight: FontWeight.w400, color: EducareCores.azulEscuro, shadows: sombraTextoEntrada)),
        ),
        for (final turma in _turmas) ..._cartao(turma),
      ],
    );
  }

  static final _estiloSubtitulo = GoogleFonts.nunito(
      fontSize: 14, fontWeight: FontWeight.w700, color: EducareCores.branco, shadows: sombraTextoEntrada);

  /// Cartão de uma turma: 370 × 282 em x 16, cantos 20, sombra 0 4 4. Medidas relativas ao topo [t].
  List<Widget> _cartao(_Turma turma) {
    final t = turma.topo;
    return [
      // Corpo com a borda fina azul clara
      Positioned(
        left: 16, top: t, width: 370, height: 282,
        child: Container(
          decoration: BoxDecoration(
            color: turma.corCorpo,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _corBordaCartao),
            boxShadow: sombraCaixaEntrada,
          ),
        ),
      ),
      // Faixa azul escura de cima (58 de altura)
      Positioned(
        left: 16, top: t, width: 370, height: 58,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: EducareCores.azulEscuro,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
      ),
      // "Turma N": maiúscula 14,7 px → 20,8; linha de base t + 32,9
      Positioned(
        left: 33.9, top: t + 11.9,
        child: Text('Turma ${turma.numero}',
            style: GoogleFonts.nunito(fontSize: 20.8, fontWeight: FontWeight.w800, color: EducareCores.branco)),
      ),
      // Selo 52 × 32 com o total de alunos (linha de base do número: topo do selo + 19,9)
      Positioned(
        left: 316, top: t + 13, width: 52, height: 32,
        child: Container(
          decoration: BoxDecoration(color: _corSelo, borderRadius: BorderRadius.circular(16)),
          child: Stack(
            children: [
              Positioned(
                left: 0, right: 0, top: 7.8,
                child: Text('${turma.total}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800, color: EducareCores.branco)),
              ),
            ],
          ),
        ),
      ),
      // Painel cinza claro onde ficam os alunos: 350 × 152, cantos 17, borda 1 #E4E4E3
      Positioned(
        left: 26, top: t + 70, width: 350, height: 152,
        child: Container(
          decoration: BoxDecoration(
            color: EducareCores.fundo,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _corCinzaBorda),
          ),
        ),
      ),
      for (final aluno in turma.alunos) _aluno(aluno),
      // Linha divisória
      Positioned(left: 32, top: t + 234, width: 338, height: 1, child: const ColoredBox(color: _corCinzaBorda)),
      // "N alunos": algarismo 7,8 px → 10,9; linha de base t + 255,0
      Positioned(
        left: 36, top: t + 244,
        child: Text('${turma.total} alunos',
            style: GoogleFonts.nunito(fontSize: 10.9, fontWeight: FontWeight.w600, color: _corNome)),
      ),
      // "Ver turma" ("V" 8,5 px → 11,9; linha de base t + 253,9) + seta recortada
      Positioned(
        left: 288, top: t + 238, width: 84, height: 22,
        child: GestureDetector(
          onTap: aoVerTurma == null ? null : () => aoVerTurma!(turma.numero),
          behavior: HitTestBehavior.opaque,
          child: Stack(
            children: [
              Positioned(
                left: 291.1 - 288, top: 3.9,
                child: Text('Ver turma',
                    style: GoogleFonts.nunito(fontSize: 11.9, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro)),
              ),
              Positioned(
                left: 363 - 288, top: 9, width: 6, height: 10,
                child: Image.asset('assets/images/figma/t04_seta_ver.png'),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  /// Cartãozinho de um aluno: 78 × 64, cantos 14, borda 1 #E4E4E3; avatar 28 × 28 a (25, 7).
  Widget _aluno(_Aluno a) {
    return Positioned(
      left: a.x, top: a.y, width: 78, height: 64,
      child: Container(
        decoration: BoxDecoration(
          color: EducareCores.branco,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _corCinzaBorda),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // O Container já desconta 1 px de borda: posições abaixo são a partir de (1, 1)
            Positioned(
              left: 25 - 1, top: 7 - 1, width: 28, height: 28,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: a.cor.fundo,
                  shape: BoxShape.circle,
                  border: Border.all(color: a.cor.borda),
                ),
              ),
            ),
            // Inicial: maiúscula 7,0 px → 9,9; linha de base 24,9 px abaixo do topo do cartãozinho
            Positioned(
              left: 25 - 1, top: 14.9 - 1, width: 28,
              child: Text(a.letra,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 9.9, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro)),
            ),
            // Nome: maiúscula 6,0 px → 8,6 (a largura confirma); linha de base 48,6 px abaixo do topo
            Positioned(
              left: 0 - 1, top: 39.9 - 1, width: 78,
              child: Text(a.nome,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 8.6, fontWeight: FontWeight.w700, color: _corNome)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cor do avatar: fundo e borda de 1 px (medidas no PNG).
class _CorAvatar {
  final Color fundo;
  final Color borda;
  const _CorAvatar(this.fundo, this.borda);
}

const _amarelo = _CorAvatar(Color(0xFFFFC300), Color(0xFFBC9C58));
const _verde = _CorAvatar(Color(0xFF93D49D), Color(0xFF58BC58));
const _azul = _CorAvatar(Color(0xFF93C0D4), Color(0xFF589DBC));
const _roxo = _CorAvatar(Color(0xFFCA93D4), Color(0xFFBA58BC));
const _anil = _CorAvatar(Color(0xFF9395D4), Color(0xFF5862BC));
const _salmao = _CorAvatar(Color(0xFFD4A093), Color(0xFFBC8D58));
const _lima = _CorAvatar(Color(0xFFB5D493), Color(0xFFADBC58));
const _turquesa = _CorAvatar(Color(0xFF93D4C7), Color(0xFF70B4C1));

class _Aluno {
  final String nome;
  final String letra;
  final _CorAvatar cor;
  final double x, y; // canto do cartãozinho na tela
  const _Aluno(this.nome, this.letra, this.cor, this.x, this.y);
}

class _Turma {
  final int numero;
  final int total;
  final double topo;
  final Color corCorpo;
  final List<_Aluno> alunos;
  const _Turma(this.numero, this.total, this.topo, this.corCorpo, this.alunos);
}

// exemplo do Figma: turmas, totais, nomes, iniciais e cores exatamente como no PNG
// (no Figma, "Ana" está com a inicial "J" e o corpo do cartão da Turma 1 é #F3F2EE; os outros são brancos).
// As posições dos cartõezinhos mudam um pouco de turma para turma no PNG; ficam como medidas.
const _turmas = [
  _Turma(1, 8, 286, Color(0xFFF3F2EE), [
    _Aluno('Pedro', 'P', _amarelo, 34, 364),
    _Aluno('Carlos', 'C', _verde, 120, 364),
    _Aluno('Miguel', 'M', _azul, 206, 364),
    _Aluno('Milena', 'M', _roxo, 292, 364),
    _Aluno('Sofia', 'S', _anil, 34, 436),
    _Aluno('Samuel', 'S', _salmao, 120, 436),
    _Aluno('Theo', 'T', _lima, 206, 436),
    _Aluno('Gabriel', 'G', _turquesa, 292, 436),
  ]),
  _Turma(2, 10, 590, EducareCores.branco, [
    _Aluno('Marcos', 'M', _azul, 32, 667),
    _Aluno('Maria', 'M', _roxo, 116, 667),
    _Aluno('Paulo', 'P', _amarelo, 205, 667),
    _Aluno('Caio', 'C', _verde, 292, 667),
    _Aluno('Saulo', 'S', _salmao, 34, 740),
    _Aluno('Tiago', 'T', _lima, 118, 740),
    _Aluno('Gustavo', 'G', _turquesa, 207, 740),
    _Aluno('Sara', 'S', _anil, 293, 740),
  ]),
  _Turma(3, 15, 906, EducareCores.branco, [
    _Aluno('Nicole', 'N', _anil, 34, 988),
    _Aluno('José', 'J', _salmao, 120, 988),
    _Aluno('Gustavo', 'G', _lima, 206, 988),
    _Aluno('Felipe', 'F', _turquesa, 292, 988),
    _Aluno('Mario', 'M', _amarelo, 36, 1058),
    _Aluno('Alex', 'A', _verde, 122, 1058),
    _Aluno('Luiz', 'L', _azul, 208, 1058),
    _Aluno('Julia', 'J', _roxo, 294, 1058),
  ]),
  _Turma(4, 7, 1225, EducareCores.branco, [
    _Aluno('Luisa', 'L', _azul, 37, 1303),
    _Aluno('Joana', 'J', _roxo, 123, 1303),
    _Aluno('Marcio', 'M', _amarelo, 206, 1303),
    _Aluno('Ana', 'J', _verde, 292, 1303),
    _Aluno('Gabriela', 'G', _lima, 37, 1375),
    _Aluno('Fernanda', 'F', _turquesa, 123, 1375),
    _Aluno('Noah', 'N', _anil, 206, 1375),
    _Aluno('João', 'J', _salmao, 292, 1375),
  ]),
];
