import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/audio_service.dart';

/// Animações do app (peças reaproveitáveis).
/// Regra: toda animação TERMINA no desenho do Figma (posição, tamanho e cor finais = Figma).
/// Com "reduzir movimento" ligado no tablet, nada se mexe.

bool semMovimento(BuildContext context) => MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Botão que afunda quando o dedo encosta e volta com um pulinho ao soltar.
/// Área de toque pode ser maior que o desenho ([folga]) — dedo de criança.
class Apertavel extends StatefulWidget {
  final Widget child;
  final VoidCallback? aoTocar;
  final double folga;
  final String? descricao;

  const Apertavel({super.key, required this.child, this.aoTocar, this.folga = 0, this.descricao});

  @override
  State<Apertavel> createState() => _ApertavelState();
}

class _ApertavelState extends State<Apertavel> {
  bool _apertado = false;

  void _apertar(bool v) {
    if (widget.aoTocar == null || _apertado == v) return;
    setState(() => _apertado = v);
  }

  @override
  Widget build(BuildContext context) {
    final desenho = AnimatedScale(
      scale: _apertado ? 0.92 : 1,
      duration: Duration(milliseconds: _apertado ? 80 : 260),
      curve: _apertado ? Curves.easeOut : Curves.elasticOut,
      child: widget.child,
    );
    return Semantics(
      button: widget.aoTocar != null,
      label: widget.descricao,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _apertar(true),
        onTapUp: (_) => _apertar(false),
        onTapCancel: () => _apertar(false),
        onTap: widget.aoTocar == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                AudioService().efeito('toque');
                widget.aoTocar!();
              },
        child: widget.folga == 0
            ? desenho
            // A folga aumenta a área de toque sem mexer no desenho (Transform não muda o layout).
            : Padding(padding: EdgeInsets.all(widget.folga), child: desenho),
      ),
    );
  }
}

/// Entrada de uma peça: aparece deslizando de [de] (em px) e crescendo um pouco, depois de [atraso].
/// Termina exatamente no lugar e tamanho originais.
class Entrada extends StatefulWidget {
  final Widget child;
  final Duration atraso;
  final Duration duracao;
  final Offset de;
  final double escalaInicial;
  final Curve curva;

  const Entrada({
    super.key,
    required this.child,
    this.atraso = Duration.zero,
    this.duracao = const Duration(milliseconds: 450),
    this.de = const Offset(0, 24),
    this.escalaInicial = 0.96,
    this.curva = Curves.easeOutBack,
  });

  @override
  State<Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<Entrada> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duracao);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (semMovimento(context)) {
        _c.value = 1;
      } else {
        Future.delayed(widget.atraso, () {
          if (mounted) _c.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = widget.curva.transform(_c.value);
        return Opacity(
          opacity: Curves.easeOut.transform(_c.value),
          child: Transform.translate(
            offset: widget.de * (1 - t),
            child: Transform.scale(scale: widget.escalaInicial + (1 - widget.escalaInicial) * t, child: child),
          ),
        );
      },
    );
  }
}

/// Pulsa devagar sem parar ("me toque!"). Cresce no máximo [amplitude] (4 %) e volta ao tamanho do Figma.
class Pulsar extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration periodo;
  final bool ligado;

  const Pulsar({
    super.key,
    required this.child,
    this.amplitude = 0.05,
    this.periodo = const Duration(milliseconds: 1300),
    this.ligado = true,
  });

  @override
  State<Pulsar> createState() => _PulsarState();
}

class _PulsarState extends State<Pulsar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.periodo);

  void _atualizar() {
    if (widget.ligado && !semMovimento(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atualizar();
  }

  @override
  void didUpdateWidget(Pulsar old) {
    super.didUpdateWidget(old);
    _atualizar();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      // seno ao quadrado: começa e termina no tamanho do Figma, sem tranco
      builder: (context, child) =>
          Transform.scale(scale: 1 + widget.amplitude * math.pow(math.sin(math.pi * _c.value), 2), child: child),
    );
  }
}

/// Balança para os lados uma vez ao aparecer ("ops!"). Termina parado no lugar.
class Tremer extends StatefulWidget {
  final Widget child;
  final Duration atraso;
  const Tremer({super.key, required this.child, this.atraso = const Duration(milliseconds: 250)});

  @override
  State<Tremer> createState() => _TremerState();
}

class _TremerState extends State<Tremer> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !semMovimento(context)) {
        Future.delayed(widget.atraso, () {
          if (mounted) _c.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      // 3 ondas que vão diminuindo
      builder: (context, child) => Transform.translate(
        offset: Offset(10 * math.sin(_c.value * math.pi * 6) * (1 - _c.value), 0),
        child: child,
      ),
    );
  }
}

/// Chuva de confetes por cima da tela (some sozinha depois de ~2,6 s; não aceita toques).
class Confetes extends StatefulWidget {
  const Confetes({super.key});

  @override
  State<Confetes> createState() => _ConfetesState();
}

class _ConfetesState extends State<Confetes> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  final _pecas = <_Confete>[];

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    // Cores das vogais do mapa + amarelo
    const cores = [Color(0xFFF5A623), Color(0xFFE85D75), Color(0xFF4CAF7A), Color(0xFF3D8BD9), Color(0xFF9B6BD6), Color(0xFFFFD54F)];
    for (var i = 0; i < 70; i++) {
      _pecas.add(_Confete(
        x: r.nextDouble(),
        atraso: r.nextDouble() * 0.35,
        velocidade: 0.8 + r.nextDouble() * 0.6,
        onda: 10 + r.nextDouble() * 25,
        giro: r.nextDouble() * 10,
        tamanho: 6 + r.nextDouble() * 6,
        cor: cores[r.nextInt(cores.length)],
      ));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !semMovimento(context)) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _c.isAnimating
            ? CustomPaint(painter: _PintaConfetes(_pecas, _c.value), size: Size.infinite)
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _Confete {
  final double x, atraso, velocidade, onda, giro, tamanho;
  final Color cor;
  _Confete({
    required this.x,
    required this.atraso,
    required this.velocidade,
    required this.onda,
    required this.giro,
    required this.tamanho,
    required this.cor,
  });
}

class _PintaConfetes extends CustomPainter {
  final List<_Confete> pecas;
  final double t;
  _PintaConfetes(this.pecas, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    for (final c in pecas) {
      final tt = ((t - c.atraso) / (1 - c.atraso)).clamp(0.0, 1.0);
      if (tt <= 0) continue;
      final y = -20 + tt * c.velocidade * (size.height + 40);
      final x = c.x * size.width + math.sin(tt * 8 + c.giro) * c.onda;
      // some no último quarto
      p.color = c.cor.withValues(alpha: tt > 0.75 ? (1 - tt) * 4 : 1);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tt * c.giro);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: c.tamanho, height: c.tamanho * 0.55), const Radius.circular(1.5)),
        p,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PintaConfetes old) => old.t != t;
}

/// Toca um som de interface quando aparece na tela (ex.: 'parabens' na tela de Parabéns).
class SomAoAbrir extends StatefulWidget {
  final String efeito;
  final Duration atraso;
  const SomAoAbrir(this.efeito, {super.key, this.atraso = const Duration(milliseconds: 150)});

  @override
  State<SomAoAbrir> createState() => _SomAoAbrirState();
}

class _SomAoAbrirState extends State<SomAoAbrir> {
  @override
  void initState() {
    super.initState();
    Future.delayed(widget.atraso, () {
      if (mounted) AudioService().efeito(widget.efeito);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Narra gravações da equipe quando aparece na tela (ex.: o "Bem-vindo!" do humor).
class FalaAoAbrir extends StatefulWidget {
  final List<String> falas;
  const FalaAoAbrir(this.falas, {super.key});

  @override
  State<FalaAoAbrir> createState() => _FalaAoAbrirState();
}

class _FalaAoAbrirState extends State<FalaAoAbrir> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) AudioService().falar(widget.falas, esperarAtual: true);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Transição entre telas: a nova sobe um pouco e aparece; a antiga fica parada por baixo.
class RotaEducare<T> extends PageRouteBuilder<T> {
  RotaEducare({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, a1, a2) => builder(context),
          transitionsBuilder: (context, anim, _, child) {
            if (semMovimento(context)) return child;
            final t = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
            return FadeTransition(
              opacity: t,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(t),
                child: child,
              ),
            );
          },
        );
}

/// Troca de conteúdo na mesma tela (passos da trilha, Parabéns/Atenção): a nova entra pela direita
/// aparecendo; a antiga some (o AnimatedSwitcher toca a mesma animação ao contrário).
/// Cada tela trocada precisa de uma Key diferente.
class TrocaDePasso extends StatelessWidget {
  final Widget child;
  const TrocaDePasso({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (semMovimento(context)) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        // A nova fica opaca na 1ª metade (cobre a antiga); a antiga só some na 2ª metade da saída.
        // Assim as duas nunca ficam meio transparentes ao mesmo tempo.
        opacity: CurvedAnimation(parent: anim, curve: const Interval(0, 0.55)),
        child: SlideTransition(
          position: Tween(begin: const Offset(0.15, 0), end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
      layoutBuilder: (atual, anteriores) => Stack(children: [...anteriores, ?atual]),
      child: child,
    );
  }
}
