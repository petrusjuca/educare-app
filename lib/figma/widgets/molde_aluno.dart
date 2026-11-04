import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';

/// Peças das telas do aluno no painel do professor (Figma 07 "Pedro Leonardo" e 08 "Relatório individual").
/// Medidas nos PNG com tool/figma (07 = escala 1,2114; 08 = escala 1,3831), convertidas para 402 de largura.

/// Sombra 0 4 4 preto 25% (cartões e botões).
const _sombra = [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Sombra dos títulos (cabeçalho e "Relatório de Pedro Leonardo").
const sombraTextoAluno = [Shadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Cores medidas nos PNG 07/08 que ainda não estão no DESIGN_TOKENS.md (pedir ao Luis).
class CoresAluno {
  CoresAluno._();

  static const titulo = Color(0xFF1F485E); // títulos dos cartões e "Personalizar atividade >"
  static const cinzaRotulo = Color(0xFF6A6A6A); // "Tempo médio de uso"
  static const creme = Color(0xFFF4ECD8); // cartão "Atenção necessária!" / "Relatório concluído!"
}

/// Nunito com tamanho, peso e cor (e altura de linha opcional, medida no PNG).
TextStyle nunitoAluno(double tamanho, FontWeight peso, Color cor, {double? altura, List<Shadow>? sombras}) =>
    GoogleFonts.nunito(fontSize: tamanho, fontWeight: peso, color: cor, height: altura, shadows: sombras);

/// Cabeçalho azul com faixa clara embaixo (07 e 08 são iguais): azul até 169,4, faixa até 181,3,
/// cantos de baixo 15, sombra 0 4 4. Título Nunito 900 28 branco, linha de base em 142,1.
class CabecalhoAluno extends StatelessWidget {
  final String titulo;
  const CabecalhoAluno({super.key, required this.titulo});

  @override
  Widget build(BuildContext context) {
    const cantos = BorderRadius.vertical(bottom: Radius.circular(15));
    return SizedBox(
      width: larguraFigma,
      height: 181.3,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: EducareCores.azulClaro, borderRadius: cantos, boxShadow: _sombra),
            ),
          ),
          const Positioned(
            left: 0, top: 0, right: 0, height: 169.4,
            child: DecoratedBox(decoration: BoxDecoration(color: EducareCores.azulPrimario, borderRadius: cantos)),
          ),
          Positioned(
            left: 22.9, top: 113.8,
            child: Text(titulo,
                style: nunitoAluno(28, FontWeight.w900, EducareCores.branco, sombras: sombraTextoAluno)),
          ),
        ],
      ),
    );
  }
}

/// Cartão liso com cantos arredondados e (opcional) a sombra 0 4 4.
class CartaoAluno extends StatelessWidget {
  final double largura;
  final double altura;
  final Color cor;
  final double raio;
  final bool sombra;
  final Widget? child;

  const CartaoAluno({
    super.key,
    required this.largura,
    required this.altura,
    required this.cor,
    required this.raio,
    this.sombra = true,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(raio),
        boxShadow: sombra ? _sombra : null,
      ),
      child: child,
    );
  }
}

/// Botão "pílula" azul dos cartões creme (07 "VER RELATÓRIO INDIVIDUAL", 08 "VOLTAR PARA ALUNO"):
/// 160 × 34, cantos 14, sem sombra; texto Nunito 800 10 branco centralizado (linha de base a 19,65 do topo).
class BotaoChipAluno extends StatelessWidget {
  final String texto;
  final VoidCallback? aoTocar;
  const BotaoChipAluno({super.key, required this.texto, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      child: Container(
        width: 160,
        height: 34,
        decoration: BoxDecoration(color: EducareCores.azulPrimario, borderRadius: BorderRadius.circular(14)),
        child: Stack(
          children: [
            Positioned(
              left: 0, right: 0, top: 9.5,
              child: Text(texto,
                  textAlign: TextAlign.center, style: nunitoAluno(10, FontWeight.w800, EducareCores.branco)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão INICIAR TRILHA (07 e 08): 272 × 57, azul escuro, pílula, sombra 0 4 4.
/// No Figma o texto fica ~4 px à direita do centro: x 68,2 e topo 16,5 dentro do botão.
class BotaoIniciarTrilha extends StatelessWidget {
  final VoidCallback? aoTocar;
  const BotaoIniciarTrilha({super.key, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      child: Container(
        width: 272,
        height: 57,
        decoration: BoxDecoration(
            color: EducareCores.azulEscuro, borderRadius: BorderRadius.circular(28.5), boxShadow: _sombra),
        child: Stack(
          children: [
            Positioned(
              left: 68.2, top: 16.5,
              child: Text('INICIAR TRILHA', style: nunitoAluno(18.2, FontWeight.w900, EducareCores.branco)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Link "Personalizar atividade >" (Nunito 400 14,1) embaixo do botão INICIAR TRILHA.
class LinkPersonalizar extends StatelessWidget {
  final VoidCallback? aoTocar;
  const LinkPersonalizar({super.key, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      behavior: HitTestBehavior.opaque,
      child: Text('Personalizar atividade >', style: nunitoAluno(14.1, FontWeight.w400, CoresAluno.titulo)),
    );
  }
}

/// Ícone recortado do PNG que funciona como botão (setas nos círculos azuis).
class IconeBotaoAluno extends StatelessWidget {
  final String arquivo;
  final VoidCallback? aoTocar;
  final String? descricao;
  const IconeBotaoAluno({super.key, required this.arquivo, this.aoTocar, this.descricao});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      child: Image.asset('assets/images/figma/$arquivo', fit: BoxFit.fill, semanticLabel: descricao),
    );
  }
}
