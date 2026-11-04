import 'package:flutter/material.dart';
import '../../core/widgets/animacoes.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_resposta.dart';
import '../widgets/molde_trilha.dart';

/// Tela 17 — Passo 5 "Vamos conferir! Qual a vogal A?" (pedagogia/design/telas_figma/17_vogal5_conferir.png).
/// Dois cartões (par da discriminação). No Figma os dois são azul-acinzentados com a letra azul-escura:
/// NÃO usam as cores das vogais do MAPA_CORES_BOTOES.md (A rosa #F2B7E1/#D8399E, E amarelo #FFEDAA/#EBBA07).
class Tela17Conferir extends StatelessWidget {
  final String vogal; // a vogal perguntada
  final List<String> par; // letras dos cartões (esquerda, direita)
  final int numero;
  final String selo;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoVoltar;
  final ValueChanged<String>? aoTocarLetra;

  const Tela17Conferir({
    super.key,
    this.vogal = 'A',
    this.par = const ['A', 'E'],
    this.numero = 5,
    this.selo = '5 de 5',
    this.aoAvancar,
    this.aoVoltar,
    this.aoTocarLetra,
  });

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        Positioned(left: 0, top: 0,
            child: CabecalhoTrilha(titulo: 'Trilha das vogais', selo: selo, aoVoltar: aoVoltar)),
        // Título ao lado do círculo (sem subtítulo); o círculo está 1 px acima do da tela 10
        Positioned(left: 0, top: 158,
            child: TituloPassoLivre(
                numero: numero, titulo: 'Vamos conferir!', posTitulo: const Offset(108.5, 8.7), ajusteCirculo: -1)),
        // "Qual a vogal A?": Nunito 800, 29.2, base em y 269
        Positioned(
          left: 200.3 - 170, top: 239.7, width: 340,
          child: Text('Qual a vogal ${vogal.toUpperCase()}?',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.nunito(fontSize: 29.2, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro)),
        ),
        // Cartões 181 × 181 em x 14 e 207, y 319. No Figma a letra do cartão direito está ~5 px à esquerda do centro.
        Positioned(left: 14, top: 319, child: _CartaoLetra(letra: par[0], ajuste: 0.8, aoTocar: aoTocarLetra)),
        Positioned(left: 207, top: 319, child: _CartaoLetra(letra: par[1], ajuste: -5.3, aoTocar: aoTocarLetra)),
        // Risco cinza entre os cartões (x 200–202, y 363.6–464.8)
        const Positioned(left: 200, top: 363.6, width: 2, height: 101.2,
            child: ColoredBox(color: Color(0xFFD8DEDE))),
        const Positioned(
          left: 47, top: 566,
          child: _BalaoAjustado(
            texto: 'Pressione na vogal correspondente no seu EDUCARE',
            cor: Color(0xFFE0BFDC),
            corTexto: Color(0xFF631E64),
          ),
        ),
        Positioned(left: 61, top: 706, child: BotaoAvancar(aoTocar: aoAvancar)),
      ],
    );
  }
}

/// Cartão da letra: 181 × 181, cantos 44, #CADCE0, sombra 0 4 4; letra Nunito 800, 127, azul-escura.
class _CartaoLetra extends StatelessWidget {
  final String letra;
  final double ajuste; // deslocamento x da letra em relação ao centro do cartão (medido no PNG)
  final ValueChanged<String>? aoTocar;

  const _CartaoLetra({required this.letra, required this.ajuste, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final l = letra.toUpperCase();
    return Apertavel(
      aoTocar: aoTocar == null ? null : () => aoTocar!(l),
      child: Container(
        width: 181,
        height: 181,
        decoration: BoxDecoration(
            color: const Color(0xFFCADCE0), borderRadius: BorderRadius.circular(44), boxShadow: sombraFigma),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Topo da caixa em y 323.8 da tela (a letra vai de y 366 a 457)
            Positioned(
              left: ajuste, top: 4.8, width: 181,
              child: Text(l,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 127, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Igual ao BalaoPasso do molde_trilha (308 × 101, cantos 30), mas com o texto 1 px mais alto,
/// como no PNG da 17 (padding de cima 1.4 em vez de 3.4).
class _BalaoAjustado extends StatelessWidget {
  final String texto;
  final Color cor;
  final Color corTexto;

  const _BalaoAjustado({required this.texto, required this.cor, required this.corTexto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 308,
      height: 101,
      decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(30), boxShadow: sombraFigma),
      alignment: Alignment.center,
      padding: const EdgeInsets.only(left: 24, right: 24, top: 1.4),
      child: Text(texto,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(fontSize: 19.1, fontWeight: FontWeight.w800, color: corTexto, height: 1.414)),
    );
  }
}
