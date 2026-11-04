import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_aluno.dart';

/// Tela 08 — Relatório individual (pedagogia/design/telas_figma/08_relatorio_individual.png, 556 × 2000,
/// escala 1,3831 → 402 × 1446). Tela alta: rola sozinha dentro do FigmaFrame.
/// Todo o texto é o do Figma (exemplo). O campo "Edite aqui..." é um TextField de verdade.
class Tela08RelatorioIndividual extends StatelessWidget {
  final VoidCallback? aoVoltarParaAluno;
  final VoidCallback? aoIniciarTrilha;
  final VoidCallback? aoPersonalizar;

  /// Texto do relatório do professor (opcional; sem ele o campo começa vazio).
  final TextEditingController? controleRelatorio;
  final ValueChanged<String>? aoEditarRelatorio;

  const Tela08RelatorioIndividual({
    super.key,
    this.aoVoltarParaAluno,
    this.aoIniciarTrilha,
    this.aoPersonalizar,
    this.controleRelatorio,
    this.aoEditarRelatorio,
  });

  // Cores medidas no PNG (não estão no DESIGN_TOKENS.md)
  static const _verde = Color(0xFFC5E29F);
  static const _verdeTexto = Color(0xFF57703B);
  static const _laranja = Color(0xFFEECC87);
  static const _laranjaTexto = Color(0xFF835800);
  static const _azulCartao = Color(0xFFB0D2E0);
  static const _azulTexto = Color(0xFF16385A);

  // Itens dos cartões: título Nunito 800 12 (entrelinha 15,9) e descrição Nunito 400 10,1 (entrelinha 14,0)
  static TextStyle _tituloItem(Color cor) => nunitoAluno(12, FontWeight.w800, cor, altura: 1.325);
  static TextStyle _corpoItem(Color cor) => nunitoAluno(10.1, FontWeight.w400, cor, altura: 1.383);

  Widget _txt(double x, double y, String texto, TextStyle estilo, {double? largura, TextAlign? alinhar}) =>
      Positioned(left: x, top: y, width: largura, child: Text(texto, style: estilo, textAlign: alinhar));

  @override
  Widget build(BuildContext context) {
    final tituloVerde = _tituloItem(_verdeTexto);
    final corpoVerde = _corpoItem(_verdeTexto);
    final tituloLaranja = _tituloItem(_laranjaTexto);
    final corpoLaranja = _corpoItem(_laranjaTexto);
    final cabecalhoCartao = nunitoAluno(14.2, FontWeight.w800, _verdeTexto);
    final corpoRecomendacao = nunitoAluno(14.2, FontWeight.w400, _azulTexto, altura: 1.345);
    final tituloRecomendacao = nunitoAluno(16.1, FontWeight.w700, _azulTexto);

    return FigmaFrame(
      altura: 1446,
      fundo: EducareCores.fundo,
      children: [
        const Positioned(left: 0, top: 0, child: CabecalhoAluno(titulo: 'Relatório individual')),
        // exemplo do Figma
        _txt(20, 200.5, 'Relatório de Pedro Leonardo',
            nunitoAluno(21.4, FontWeight.w800, const Color(0xFF0F4766), sombras: sombraTextoAluno)),

        // --- Cartões verde (163,6 × 386,6) e laranja (163,9 × 435), cantos 20, com divisória fina no meio ---
        const Positioned(
            left: 16.9, top: 264, child: CartaoAluno(largura: 163.6, altura: 386.6, cor: _verde, raio: 20)),
        const Positioned(
            left: 219.1, top: 264, child: CartaoAluno(largura: 163.9, altura: 435, cor: _laranja, raio: 20)),
        Positioned(left: 199.9, top: 268.2, width: 1, height: 451.2, child: Container(color: const Color(0xFFC3D0CE))),

        // Habilidades desenvolvidas (título centralizado em x 91,6) — exemplo do Figma
        _txt(31.6, 268.4, 'Habilidades\ndesenvolvidas', cabecalhoCartao, largura: 120, alinhar: TextAlign.center),
        _txt(30.8, 319.4, 'Reconhecimento\nde letras', tituloVerde),
        _txt(31.6, 356.3, 'Identifica e diferencia\nvogais e consoantes.', corpoVerde),
        _txt(31.1, 398.9, 'Consciência fonológica', tituloVerde),
        _txt(31.6, 415.6, 'Reconhece os sons\nassociados às letras.', corpoVerde),
        _txt(30.8, 463.2, 'Associação entre\nimagem e palavra', tituloVerde),
        _txt(31.6, 503.1, 'Relaciona imagens\naos nomes\ncorrespondentes.', corpoVerde),
        _txt(32.2, 557.9, 'Atenção e raciocínio', tituloVerde),
        _txt(31.9, 582.6, 'Compreende os\ncomandos e identifica\npadrões nas atividades.', corpoVerde),

        // Dificuldades apresentadas (título alinhado à esquerda, como no Figma) — exemplo do Figma
        _txt(254.6, 268.4, 'Dificuldades\napresentadas', cabecalhoCartao.copyWith(color: _laranjaTexto)),
        _txt(232.8, 317.9, 'Combinação de\nletras em sílabas', tituloLaranja),
        _txt(233.2, 351.2, 'Apresenta dificuldade\npara combinar\nconsoantes e vogais,\ncomo formar BA, BE e BI.',
            corpoLaranja),
        _txt(233.2, 411.9, 'Associação entre\nsílaba e som', tituloLaranja),
        _txt(233.2, 444.5, 'Apresenta dificuldade para\nreconhecer o som\nproduzido pela combinação\nde duas letras.',
            corpoLaranja),
        _txt(233.3, 513.8, 'Identificação de\nsílabas em palavras', tituloLaranja),
        _txt(231.9, 549.3,
            'Precisa de apoio para\nidentificar as partes sonoras\nde palavras simples, como\nBO-LA e CA-SA.',
            corpoLaranja),
        _txt(233.3, 615.1, 'Formação de palavras', tituloLaranja),
        _txt(233.2, 633.2, 'Apresenta dificuldade\npara juntar sílabas e\nformar palavras\ncompletas sem auxílio.',
            corpoLaranja),

        // --- Recomendações do EDUCARE: 342,3 × 267,8, cantos 20 ---
        // ATENÇÃO: o app não analisa nada; texto de exemplo do Figma, decidir com a Juliane
        const Positioned(
            left: 33.8, top: 732.5, child: CartaoAluno(largura: 342.3, altura: 267.8, cor: _azulCartao, raio: 20)),
        _txt(47.9, 744.4, 'Recomendações do EDUCARE', tituloRecomendacao),
        _txt(
            48,
            765.9,
            'O aluno apresenta bom desempenho nas trilhas\n'
            'de vogais e consoantes, demonstrando domínio no\n'
            'reconhecimento das letras. Entretanto, ainda\n'
            'apresenta dificuldades na trilha de sílabas,\n'
            'especialmente na combinação de letras para\n'
            'formar sílabas e palavras.',
            corpoRecomendacao),
        _txt(47.9, 887.5, 'Recomendado:', tituloRecomendacao),
        _txt(
            45.1,
            909.1,
            'Reforçar as atividades de formação de\n'
            'sílabas por meio de recursos visuais, sonoros\n'
            'e interativos, respeitando o ritmo de\n'
            'aprendizagem do aluno.',
            corpoRecomendacao),

        // --- Relatório feito pelo professor: 342,6 × 85,8, cantos 20; campo editável ---
        const Positioned(
            left: 29.6, top: 1033.3, child: CartaoAluno(largura: 342.6, altura: 85.8, cor: _azulCartao, raio: 20)),
        _txt(43.7, 1044.9, 'Relatório feito pelo professor', nunitoAluno(14.2, FontWeight.w900, _azulTexto)),
        Positioned(
          left: 43.9, top: 1069.2, width: 314,
          child: TextField(
            controller: controleRelatorio,
            onChanged: aoEditarRelatorio,
            minLines: 1,
            maxLines: 3,
            cursorColor: _azulTexto,
            style: nunitoAluno(10.2, FontWeight.w400, _azulTexto),
            // Sem borda, sem fundo e sem recuo: o tema do app (campo cinza com borda azul) não vale aqui
            decoration: InputDecoration(
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              hintText: 'Edite aqui...',
              hintStyle: nunitoAluno(10.2, FontWeight.w400, const Color(0xFF1C3D5A)),
            ),
          ),
        ),

        // --- Cartão creme "Relatório concluído!": 341,9 × 123, cantos 35 ---
        const Positioned(
            left: 30, top: 1152.2, child: CartaoAluno(largura: 341.9, altura: 123, cor: CoresAluno.creme, raio: 35)),
        _txt(65.9, 1172, 'Relatório concluído!', nunitoAluno(16.1, FontWeight.w900, const Color(0xFF3A88AB))),
        Positioned(
          left: 81.7, top: 1214, width: 28.9, height: 28.9,
          child: IconeBotaoAluno(
              arquivo: 't08_seta_voltar.png', aoTocar: aoVoltarParaAluno, descricao: 'Voltar para aluno'),
        ),
        Positioned(
          left: 126, top: 1211.1,
          child: BotaoChipAluno(texto: 'VOLTAR PARA ALUNO', aoTocar: aoVoltarParaAluno),
        ),

        // --- Botão e link do fim ---
        Positioned(left: 63.1, top: 1323.1, child: BotaoIniciarTrilha(aoTocar: aoIniciarTrilha)),
        Positioned(left: 128.9, top: 1389.9, child: LinkPersonalizar(aoTocar: aoPersonalizar)),
      ],
    );
  }
}
