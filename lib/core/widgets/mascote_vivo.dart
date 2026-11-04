import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import 'animacoes.dart';

/// Jeito do mascote parado: respira (padrão), pula de alegria ou balança a cabeça confuso.
enum JeitoMascote { respira, feliz, confuso }

/// Reações que qualquer tela pode pedir (ex.: acerto no controle). Todos os mascotes na tela reagem.
enum ReacaoMascote { pulo, tremida }

/// O mascote do Educare, vivo. A imagem é a do Figma (fundo transparente); a sombra fica no chão
/// e encolhe quando ele sobe. Em repouso, tudo fica exatamente na posição do Figma.
///
/// Use [MascoteVivo.posicionado] dentro da FigmaFrame, com as caixas medidas no Figma.
class MascoteVivo extends StatefulWidget {
  final String imagem;
  final String? sombra;

  /// Caixas no Figma: do mascote e da sombra (relativas ao canto do próprio widget).
  final Rect caixa;
  final Rect? caixaSombra;
  final JeitoMascote jeito;

  /// Tocar no mascote: ele pula (e faz o som de toque).
  final bool tocavel;

  const MascoteVivo({
    super.key,
    required this.imagem,
    required this.caixa,
    this.sombra,
    this.caixaSombra,
    this.jeito = JeitoMascote.respira,
    this.tocavel = true,
  });

  static final _reacoes = StreamController<ReacaoMascote>.broadcast();

  /// Pede uma reação a todos os mascotes na tela.
  static void reagir(ReacaoMascote r) => _reacoes.add(r);

  /// Posiciona na FigmaFrame: [mascote] e [sombraEm] em coordenadas da tela do Figma.
  static Positioned posicionado({
    Key? key,
    required String imagem,
    required Rect mascote,
    String? sombra,
    Rect? sombraEm,
    JeitoMascote jeito = JeitoMascote.respira,
    bool tocavel = true,
  }) {
    final tudo = sombraEm == null ? mascote : mascote.expandToInclude(sombraEm);
    return Positioned(
      left: tudo.left,
      top: tudo.top,
      width: tudo.width,
      height: tudo.height,
      child: MascoteVivo(
        key: key,
        imagem: imagem,
        caixa: mascote.shift(-tudo.topLeft),
        sombra: sombra,
        caixaSombra: sombraEm?.shift(-tudo.topLeft),
        jeito: jeito,
        tocavel: tocavel,
      ),
    );
  }

  @override
  State<MascoteVivo> createState() => _MascoteVivoState();
}

class _MascoteVivoState extends State<MascoteVivo> with TickerProviderStateMixin {
  // Movimento contínuo (respirar / pular de alegria / balançar)
  late final AnimationController _laco = AnimationController(vsync: this, duration: _periodo);
  // Reação curta (pulo ou tremida), por cima do movimento contínuo
  late final AnimationController _reacao =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  ReacaoMascote _tipo = ReacaoMascote.pulo;
  StreamSubscription<ReacaoMascote>? _sub;
  // Sorteio para os mascotes não respirarem todos juntos
  final double _fase = math.Random().nextDouble();

  Duration get _periodo => switch (widget.jeito) {
    JeitoMascote.respira => const Duration(milliseconds: 2600),
    JeitoMascote.feliz => const Duration(milliseconds: 900),
    JeitoMascote.confuso => const Duration(milliseconds: 2200),
  };

  @override
  void initState() {
    super.initState();
    _sub = MascoteVivo._reacoes.stream.listen(_fazer);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (semMovimento(context)) {
      _laco.stop();
      _laco.value = 0;
    } else if (!_laco.isAnimating) {
      _laco.value = _fase;
      _laco.repeat();
    }
  }

  void _fazer(ReacaoMascote r) {
    if (!mounted || semMovimento(context)) return;
    _tipo = r;
    _reacao.forward(from: 0);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _laco.dispose();
    _reacao.dispose();
    super.dispose();
  }

  /// Altura do pulo (px, para cima) e "amassado" (1 = normal) no momento atual.
  ({double subida, double estica, double giro, double lado}) _pose() {
    final t = _laco.value;
    var subida = 0.0, estica = 1.0, giro = 0.0, lado = 0.0;
    switch (widget.jeito) {
      case JeitoMascote.respira:
        // estica 3 % para cima e afina um pouco: parece respirar
        estica = 1 + 0.03 * math.pow(math.sin(math.pi * t), 2);
      case JeitoMascote.feliz:
        // pulinhos: sobe e desce; amassa ao tocar o chão
        final s = math.sin(math.pi * t);
        subida = 14 * s;
        estica = s < 0.15 ? 0.93 + 0.47 * s : 1 + 0.04 * s;
      case JeitoMascote.confuso:
        // inclina a cabeça para um lado e para o outro, devagar
        giro = 0.07 * math.sin(2 * math.pi * t);
    }
    final r = _reacao.value;
    if (_reacao.isAnimating || (r > 0 && r < 1)) {
      if (_tipo == ReacaoMascote.pulo) {
        final s = math.sin(math.pi * r);
        subida += 26 * s;
        estica *= r < 0.12 ? 0.88 : 1 + 0.06 * s;
      } else {
        lado = 7 * math.sin(r * math.pi * 6) * (1 - r);
        giro += 0.05 * math.sin(r * math.pi * 6) * (1 - r);
      }
    }
    return (subida: subida, estica: estica, giro: giro, lado: lado);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.caixa;
    final cs = widget.caixaSombra;
    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onTap: widget.tocavel
          ? () {
              AudioService().efeito('toque');
              _fazer(ReacaoMascote.pulo);
            }
          : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_laco, _reacao]),
        builder: (context, _) {
          final p = _pose();
          // A sombra encolhe e clareia quando ele sobe
          final longe = (p.subida / 40).clamp(0.0, 1.0);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.sombra != null && cs != null)
                Positioned.fromRect(
                  rect: cs,
                  child: Opacity(
                    opacity: 1 - 0.45 * longe,
                    child: Transform.scale(
                      scale: 1 - 0.3 * longe,
                      child: Image.asset(widget.sombra!, fit: BoxFit.fill),
                    ),
                  ),
                ),
              Positioned.fromRect(
                rect: c,
                child: Transform.translate(
                  offset: Offset(p.lado, -p.subida),
                  child: Transform(
                    // estica/amassa a partir dos pés; gira a partir do centro de baixo
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..rotateZ(p.giro)
                      ..scaleByDouble(1 / math.sqrt(p.estica), p.estica, 1, 1),
                    child: Image.asset(widget.imagem, fit: BoxFit.fill, semanticLabel: 'Mascote do Educare'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Mascote pequeno dos cartões dos passos (Figma "Group 2929": mascote 50 × 41,4 + sombra 54 × 27).
/// [x], [y]: canto do grupo (a sombra começa nele); [escala]: na tela 15 o grupo é 11 % maior.
Positioned mascotePequeno(double x, double y, {double escala = 1}) => MascoteVivo.posicionado(
  imagem: 'assets/images/figma/mascote_pequeno.png',
  mascote: Rect.fromLTWH(x + 2 * escala, y, 50 * escala, 41.43 * escala),
  sombra: 'assets/images/figma/mascote_pequeno_sombra.png',
  sombraEm: Rect.fromLTWH(x, y + 23 * escala, 54 * escala, 27 * escala),
);
