import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';
import '../../core/widgets/figma_frame.dart';
import '../../core/widgets/mascote_vivo.dart';
import 'molde_trilha.dart';

/// Peças das telas de resposta (Figma 12/16/18 "Parabéns!" e 14 "Atenção!") e o título de passo
/// das telas 15 e 17. Coordenadas na moldura do Figma (402 × 874), medidas no PNG com tool/figma.

/// Sombra 0 4 4 preto 25% (a mesma do molde_trilha: balões, cartões e botões).
const sombraFigma = [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Azul de fundo das telas de resposta (medido no PNG; ainda não está no DESIGN_TOKENS.md).
const corFundoResposta = Color(0xFF9DC4D6);

/// Molde das telas de resposta: arcos em cima e embaixo, balão com título e mensagem,
/// ilustração (recorte do PNG, com o fundo branco irregular) e botão AVANÇAR.
class TelaResposta extends StatelessWidget {
  final Color corBalao;
  final Color corTexto;
  final String titulo;

  /// Linhas separadas por "\n". A 1ª sai mais grossa (w900) e as outras w800, como no Figma.
  final String mensagem;

  /// Centro (x, na tela) do título e de cada linha: no Figma cada linha ficou 1–4 px fora do centro do balão.
  final double centroTitulo;
  final List<double> centrosLinhas;

  /// Topo da caixa de texto da 1ª linha da mensagem (as outras descem 27 px cada).
  final double topoMensagem;

  /// Recorte do PNG (x 27, largura 345) com o mascote e o fundo branco irregular.
  final String imagem;
  final double topoImagem;
  final double alturaImagem;

  final VoidCallback? aoAvancar;

  /// Desloca fundo, sombra e mascote (a tela 24 está 3 px à direita e 2 px abaixo da 12).
  final Offset deslocamento;

  /// Parabéns: chuva de confetes e o mascote pula. Atenção: o balão balança ("ops!").
  final bool comemorar;
  final bool tremer;

  const TelaResposta({
    super.key,
    required this.corBalao,
    required this.corTexto,
    required this.titulo,
    required this.mensagem,
    required this.centroTitulo,
    required this.centrosLinhas,
    required this.topoMensagem,
    required this.imagem,
    required this.topoImagem,
    required this.alturaImagem,
    this.aoAvancar,
    this.comemorar = false,
    this.tremer = false,
    this.deslocamento = Offset.zero,
  });

  // Caixas no Figma (telas 12 e 14): fundo branco, sombra e mascote (medidas nas peças exportadas)
  static const _fundo = Rect.fromLTWH(26, 301, 347, 347);
  static const _sombraFeliz = Rect.fromLTWH(96, 549, 202, 63);
  static const _sombraConfuso = Rect.fromLTWH(100, 521, 202, 63);
  static const _mascoteFeliz = Rect.fromLTWH(0, 241, 338, 366);
  static const _mascoteConfuso = Rect.fromLTWH(24, 284, 360, 360);

  Widget _mascote() {
    // Telas sem peças separadas (outro uso do molde): o recorte do PNG, parado
    if (!comemorar && !tremer) {
      return Positioned(left: 27, top: topoImagem, width: 345, height: alturaImagem,
          child: Image.asset(imagem, fit: BoxFit.fill));
    }
    final d = deslocamento;
    final fundo = _fundo.shift(d);
    final sombra = (comemorar ? _sombraFeliz : _sombraConfuso).shift(d);
    final mascote = (comemorar ? _mascoteFeliz : _mascoteConfuso).shift(d);
    final tudo = fundo.expandToInclude(sombra).expandToInclude(mascote);
    Rect rel(Rect r) => r.shift(-tudo.topLeft);
    return Positioned.fromRect(
      rect: tudo,
      child: Entrada(
        atraso: const Duration(milliseconds: 200),
        de: Offset(0, comemorar ? 80 : 30),
        escalaInicial: comemorar ? 0.6 : 0.9,
        duracao: const Duration(milliseconds: 700),
        curva: comemorar ? Curves.elasticOut : Curves.easeOutBack,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fromRect(rect: rel(fundo),
              child: Image.asset('assets/images/figma/resposta_fundo.png', fit: BoxFit.fill)),
          Positioned.fill(
            child: MascoteVivo(
              imagem: comemorar ? 'assets/images/figma/mascote_feliz.png' : 'assets/images/figma/mascote_confuso.png',
              caixa: rel(mascote),
              sombra: 'assets/images/figma/resposta_sombra.png',
              caixaSombra: rel(sombra),
              jeito: comemorar ? JeitoMascote.feliz : JeitoMascote.confuso,
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final linhas = mensagem.split('\n');
    return FigmaFrame(
      entrada: false, // animação própria, abaixo
      fundo: corFundoResposta,
      children: [
        // Arcos: recortes do PNG 12 (a 14 tem os mesmos pixels), y 0–64 e 792–873
        Positioned(left: 0, top: 0, width: larguraFigma, height: 65,
            child: Image.asset('assets/images/figma/t12_arco_cima.png', fit: BoxFit.fill)),
        Positioned(left: 0, top: 791, width: larguraFigma, height: 83,
            child: Image.asset('assets/images/figma/t12_arco_baixo.png', fit: BoxFit.fill)),
        // Balão + título + mensagem: um bloco só, que cai do alto com um pulinho (e balança na Atenção)
        Positioned(
          left: 0, top: 0, width: larguraFigma, height: 290,
          child: Entrada(
            de: const Offset(0, -40),
            escalaInicial: 0.7,
            duracao: const Duration(milliseconds: 600),
            child: _tremerSe(
              Stack(clipBehavior: Clip.none, children: [
                // Balão: x 37–368, y 111–263, cantos 37, sombra 0 4 4
                Positioned(
                  left: 37, top: 111,
                  child: Container(
                    width: 331,
                    height: 152,
                    decoration: BoxDecoration(color: corBalao, borderRadius: BorderRadius.circular(37), boxShadow: sombraFigma),
                  ),
                ),
                // Título: base da linha em y 155.3 (Nunito 900, 34.3)
                _linha(titulo, centroTitulo, 120.6, 34.3, FontWeight.w900),
                for (var i = 0; i < linhas.length; i++)
                  _linha(linhas[i], i < centrosLinhas.length ? centrosLinhas[i] : 202.5, topoMensagem + 27 * i, 19.1,
                      i == 0 ? FontWeight.w900 : FontWeight.w800),
              ]),
            ),
          ),
        ),
        // Fundo branco + mascote vivo (peças do Figma). Sobe pulando ao abrir.
        _mascote(),
        Positioned(left: 67, top: 701,
            child: Entrada(atraso: const Duration(milliseconds: 450), child: BotaoAvancar(aoTocar: aoAvancar))),
        if (comemorar) const Positioned.fill(child: Confetes()),
        Positioned(left: 0, top: 0, child: SomAoAbrir(comemorar ? 'parabens' : 'erro')),
      ],
    );
  }

  Widget _tremerSe(Widget w) => tremer ? Tremer(atraso: const Duration(milliseconds: 550), child: w) : w;

  /// Uma linha de texto centrada em [centro] (caixa de 340 px, sem quebra).
  Widget _linha(String texto, double centro, double topo, double tamanho, FontWeight peso) {
    return Positioned(
      left: centro - 170, top: topo, width: 340,
      child: Text(texto,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          style: GoogleFonts.nunito(fontSize: tamanho, fontWeight: peso, color: corTexto)),
    );
  }
}

/// Variação do TituloPasso (molde_trilha), com as MESMAS medidas, para as telas 15 e 17:
/// - o subtítulo usa a quebra de linha do texto ("\n") e não tem largura fixa: na 15 a 1ª linha
///   ("Escute, pressione e repita") mede ~224 px e quebraria no lugar errado na caixa de 225 do molde;
/// - o título pode mudar de lugar e o círculo pode subir sem mover o número (na 17 o título fica
///   ao lado do círculo, sem subtítulo, e o círculo está 1 px acima).
/// Posicione em top 158 (topo do círculo da tela 10).
class TituloPassoLivre extends StatelessWidget {
  final int numero;
  final String titulo;
  final String? subtitulo;
  final Offset posTitulo; // caixa do título em relação ao topo do círculo
  final double ajusteCirculo; // desloca só o círculo azul

  const TituloPassoLivre({
    super.key,
    required this.numero,
    required this.titulo,
    this.subtitulo,
    this.posTitulo = const Offset(104.5, -5.3),
    this.ajusteCirculo = 0,
  });

  @override
  Widget build(BuildContext context) {
    final sub = subtitulo;
    return SizedBox(
      width: 402,
      height: 90,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 46, top: ajusteCirculo, width: 47, height: 47,
            child: const DecoratedBox(
                decoration: BoxDecoration(color: EducareCores.azulPrimario, shape: BoxShape.circle)),
          ),
          Positioned(
            left: 46, top: 0, width: 47, height: 47,
            child: Center(
              child: Text('$numero',
                  style: GoogleFonts.nunito(fontSize: 25, fontWeight: FontWeight.w900, color: EducareCores.branco)),
            ),
          ),
          Positioned(
            left: posTitulo.dx, top: posTitulo.dy,
            child: Text(titulo,
                softWrap: false,
                style: GoogleFonts.nunito(fontSize: 22.4, fontWeight: FontWeight.w900, color: EducareCores.azulPrimario)),
          ),
          if (sub != null)
            Positioned(
              left: 104.5, top: 24.4,
              child: Text(sub,
                  softWrap: false,
                  style: GoogleFonts.nunito(
                      fontSize: 18.2, fontWeight: FontWeight.w800, color: EducareCores.azulEscuro, height: 1.43)),
            ),
        ],
      ),
    );
  }
}
