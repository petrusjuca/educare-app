import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/animacoes.dart';

/// Peças das telas da Trilha das palavras (Figma 20–23), medidas no PNG com tool/figma.
/// Coordenadas na moldura do Figma (402 × 874).

/// Sombra 0 4 4 preto 25% (a mesma do molde_trilha).
const _sombra = [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Cores medidas no PNG que ainda não estão no DESIGN_TOKENS.md.
class CoresPalavras {
  CoresPalavras._();
  static const Color balaoVerde = Color(0xFFB9D9B0); // balão da tela 20
  static const Color textoVerde = Color(0xFF5E7049);
  static const Color painelFigura = Color(0xFFC8DADF); // fundo do desenho (sapo)
}

/// Cabeçalho das telas 21–23: igual ao CabecalhoTrilha, mas a faixa e o título estão
/// [ajuste] px mais acima (no Figma, −1); a seta "‹" e o selo ficam no mesmo lugar.
class CabecalhoPalavras extends StatelessWidget {
  final String titulo;
  final String selo; // ex.: "1 de 3"
  final VoidCallback? aoVoltar;
  final double ajuste;

  const CabecalhoPalavras({super.key, required this.titulo, required this.selo, this.aoVoltar, this.ajuste = -1});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 402,
      height: 112,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _FundoCabecalho(ajuste))),
          Positioned(
            // Área de toque 50 × 54 (dedo de criança); a seta desenhada continua em 18, 50 (22 × 30)
            left: 4, top: 38, width: 50, height: 54,
            child: Apertavel(
              aoTocar: aoVoltar,
              descricao: 'Voltar',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: CustomPaint(painter: _Seta()),
              ),
            ),
          ),
          Positioned(
            left: 42.8, top: 47.8 + ajuste,
            child: Text(titulo,
                style: GoogleFonts.nunito(fontSize: 23.6, fontWeight: FontWeight.w900, color: EducareCores.branco,
                    shadows: const [Shadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2))])),
          ),
          Positioned(
            left: 334, top: 24, width: 44, height: 24,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFF7BADC4), borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: Text(selo,
                  style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w800, color: EducareCores.branco)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FundoCabecalho extends CustomPainter {
  final double ajuste;
  _FundoCabecalho(this.ajuste);

  @override
  void paint(Canvas canvas, Size size) {
    // Mesmo desenho do molde_trilha (faixa clara até 103.5, azul até 91), deslocado em y
    const r = Radius.circular(15);
    final tras = RRect.fromLTRBAndCorners(0, -20, 402, 103.5 + ajuste, bottomLeft: r, bottomRight: r);
    canvas.drawRRect(tras.shift(const Offset(0, 4)),
        Paint()..color = const Color(0x40000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    canvas.drawRRect(tras, Paint()..color = EducareCores.azulClaro);
    canvas.drawRRect(RRect.fromLTRBAndCorners(0, -20, 402, 91 + ajuste, bottomLeft: r, bottomRight: r),
        Paint()..color = EducareCores.azulPrimario);
  }

  @override
  bool shouldRepaint(covariant _FundoCabecalho old) => old.ajuste != ajuste;
}

class _Seta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = EducareCores.branco
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(Path()..moveTo(12, 8.5)..lineTo(7.5, 14.5)..lineTo(12, 20.5), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Barra de progresso do jogo (Figma 21: x 84, y 124): trilho 280 × 16 (meio px abaixo do
/// preenchimento), preenchimento azul de [preenchido] px e listra clara de [listra] px a 8 px da ponta.
class BarraProgressoPalavras extends StatelessWidget {
  final double preenchido;
  final double listra;
  const BarraProgressoPalavras({super.key, required this.preenchido, required this.listra});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 16.5,
      child: Stack(
        children: [
          Positioned(left: 0, top: 0.5, width: 280, height: 16, child: _pilula(EducareCores.trilhoProgresso, 8)),
          if (preenchido > 0)
            Positioned(left: 0, top: 0, width: preenchido, height: 16, child: _pilula(EducareCores.progresso, 8)),
          if (listra > 0)
            Positioned(left: 8, top: 3, width: listra, height: 5, child: _pilula(EducareCores.listraProgresso, 2.5)),
        ],
      ),
    );
  }

  Widget _pilula(Color cor, double raio) =>
      DecoratedBox(decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(raio)));
}

/// Palavra com lacunas ("S _ P _", "S A P _", "S A P O"). Posicione em top 200, left 0.
/// Cada lacuna tem um traço 49 × 9; a letra aparece em cima dele quando já foi completada.
class PalavraLacunas extends StatelessWidget {
  final String palavra;
  final List<int> lacunas; // posições que a criança completa
  final int preenchidas; // quantas lacunas (na ordem) já estão completas
  final FontWeight peso;

  const PalavraLacunas({
    super.key,
    required this.palavra,
    required this.lacunas,
    required this.preenchidas,
    this.peso = FontWeight.w900,
  });

  // Centro de cada letra medido no Figma (só existe "SAPO"); outras palavras: passo médio de 62,5
  static const _centrosSapo = [99.4, 162.0, 227.8, 287.0];

  List<double> _centros() {
    if (palavra.length == _centrosSapo.length) return _centrosSapo;
    final n = palavra.length;
    return [for (var i = 0; i < n; i++) 194.05 + (i - (n - 1) / 2) * 62.5];
  }

  @override
  Widget build(BuildContext context) {
    final estilo = GoogleFonts.nunito(fontSize: 52.6, fontWeight: peso, color: EducareCores.azulEscuro);
    final centros = _centros();
    return SizedBox(
      width: 402,
      height: 70,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < palavra.length; i++) ...[
            // traço: x 137.5–186.4, y 260.5–269.5 (na tela)
            if (lacunas.contains(i))
              Positioned(
                left: centros[i] - 24.5, top: 60.5, width: 49, height: 9,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: EducareCores.azulEscuro, borderRadius: BorderRadius.circular(4.5))),
              ),
            // letra: base em y 258.4, topo da caixa = base − 1,011 × fonte
            if (!lacunas.contains(i) || lacunas.indexOf(i) < preenchidas)
              Positioned(
                left: centros[i] - 40, top: 5.2, width: 80,
                child: Text(palavra[i], textAlign: TextAlign.center, style: estilo),
              ),
          ],
        ],
      ),
    );
  }
}

/// Painel arredondado com o desenho da palavra (Figma 21: x 33, y 289, 335 × 226, cantos 68,5).
/// O desenho é recorte do PNG e fica em (43, 19) dentro do painel.
class PainelFigura extends StatelessWidget {
  final String imagem;
  final double largura; // largura do recorte
  const PainelFigura({super.key, required this.imagem, this.largura = 230});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335,
      height: 226,
      decoration: BoxDecoration(color: CoresPalavras.painelFigura, borderRadius: BorderRadius.circular(68.5)),
      child: Stack(
        children: [
          Positioned(left: 43, top: 19, width: largura, child: Image.asset(imagem)),
        ],
      ),
    );
  }
}

/// Botão "Som" pequeno (Figma 21: x 290, y 498, 74 × 36, cantos 10). O texto tem a mesma
/// fonte e o mesmo encaixe do BotaoSom do molde_trilha; o ícone é recorte do PNG.
class BotaoSomPequeno extends StatelessWidget {
  final VoidCallback? aoTocar;
  const BotaoSomPequeno({super.key, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: Container(
        width: 74,
        height: 36,
        decoration: BoxDecoration(color: EducareCores.fundo, borderRadius: BorderRadius.circular(10), boxShadow: _sombra),
        child: Stack(
          children: [
            Positioned(left: 7, top: 9, width: 18, height: 18,
                child: Image.asset('assets/images/figma/t21_icone_som.png')),
            Positioned(
              left: 28.4, top: 5.6,
              child: Text('Som',
                  style: GoogleFonts.nunito(fontSize: 14.3, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão de vogal de dupla camada (Figma 21–23): camada escura 82,9 × 81,6 na cor da letra e,
/// por cima, a clara 77,9 × 70,4 a 2,5 px da borda (embaixo sobra a "base" escura). Cantos 15.
/// [centroLetra] e [topoLetra]: posição da letra dentro do cartão (no Figma cada uma é diferente).
class CartaoVogal extends StatelessWidget {
  final String vogal;
  final double centroLetra;
  final double topoLetra;
  final VoidCallback? aoTocar;

  const CartaoVogal({
    super.key,
    required this.vogal,
    this.centroLetra = 41.45,
    this.topoLetra = 2,
    this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final cor = EducareCores.vogais[vogal]!;
    return Apertavel(
      aoTocar: aoTocar,
      child: SizedBox(
        width: 82.9,
        height: 81.6,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
                child: DecoratedBox(
                    decoration: BoxDecoration(color: cor.letra, borderRadius: BorderRadius.circular(15)))),
            Positioned(
              left: 2.5, top: 2.5, width: 77.9, height: 70.4,
              child: DecoratedBox(
                  decoration: BoxDecoration(color: cor.fundo, borderRadius: BorderRadius.circular(15))),
            ),
            Positioned(
              left: centroLetra - 40, top: topoLetra, width: 80,
              child: Text(vogal,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 54.3, fontWeight: FontWeight.w900, color: cor.texto)),
            ),
          ],
        ),
      ),
    );
  }
}

/// As 5 vogais em cruz (E em cima, A esquerda, O centro, I direita, U embaixo), nas posições
/// do Figma 21–23. Use com Positioned.fill: as coordenadas são as da tela.
class CruzVogais extends StatelessWidget {
  final ValueChanged<String>? aoTocarVogal;
  const CruzVogais({super.key, this.aoTocarVogal});

  // vogal: (x, y do cartão, centro e topo da letra dentro do cartão) — o I está 3,5 px acima
  static const _pos = {
    'E': (158.1, 529.0, 41.96, 1.1),
    'A': (57.0, 641.6, 39.56, 2.0),
    'O': (158.1, 641.6, 41.46, 2.36),
    'I': (265.5, 638.1, 42.06, 5.5),
    'U': (158.1, 754.4, 41.4, 4.56),
  };

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final e in _pos.entries)
          Positioned(
            left: e.value.$1, top: e.value.$2,
            child: CartaoVogal(
              vogal: e.key,
              centroLetra: e.value.$3,
              topoLetra: e.value.$4,
              aoTocar: aoTocarVogal == null ? null : () => aoTocarVogal!(e.key),
            ),
          ),
      ],
    );
  }
}

/// Balão verde de instrução (Figma 20: x 32, y 622, 337 × 115, cantos 40, sombra 0 4 4).
/// Mesmo texto do BalaoPasso (Nunito 800, 19,1, entrelinha 1,414); centro do texto 2 px à direita.
class BalaoPalavras extends StatelessWidget {
  final String texto; // quebras de linha com "\n", como no Figma
  const BalaoPalavras({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 337,
      height: 115,
      decoration: BoxDecoration(color: CoresPalavras.balaoVerde, borderRadius: BorderRadius.circular(40), boxShadow: _sombra),
      child: Stack(
        children: [
          Positioned(
            left: 3.8, right: 0, top: 18.7,
            child: Text(texto,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                    fontSize: 19.1, fontWeight: FontWeight.w800, color: CoresPalavras.textoVerde, height: 1.414)),
          ),
        ],
      ),
    );
  }
}
