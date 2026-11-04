import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../figma/telas/tela_10_conhecendo.dart';
import '../figma/telas/tela_11_reconheca_controle.dart';
import '../figma/telas/tela_12_parabens.dart';
import '../figma/telas/tela_13_descobrir.dart';
import '../figma/telas/tela_14_atencao_incorreta.dart';
import '../figma/telas/tela_15_exercitar.dart';
import '../figma/telas/tela_17_conferir.dart';
import 'controle_educare.dart';
import 'trilha_vogais.dart';

/// Mostra o passo atual da Trilha das Vogais e liga os apertos do controle às regras (TrilhaVogais).
/// Passos na ordem do PDF da Juliane: 1 (tela 10), 2 (tela 13), 3 (tela 11), 4 (tela 15), 5 (tela 17).
class FluxoTrilhaPage extends StatefulWidget {
  const FluxoTrilhaPage({super.key});

  @override
  State<FluxoTrilhaPage> createState() => _FluxoTrilhaPageState();
}

class _FluxoTrilhaPageState extends State<FluxoTrilhaPage> {
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();
    final trilha = context.read<TrilhaVogais>();
    _sub = context.read<ControleEducare>().botoes.listen(trilha.aperto);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TrilhaVogais>();
    if (t.passo > 5) {
      // Vogal concluída: volta para o mapa (quando a tela 09 existir) ou para a tela anterior
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }
    // Tela de resposta por cima do passo (acerto → Parabéns; erro → Atenção)
    if (t.resposta == 'parabens') {
      return Tela12Parabens(aoAvancar: t.avancar);
    }
    if (t.resposta == 'atencao') {
      return Tela14AtencaoIncorreta(aoAvancar: t.avancar);
    }

    final controle = context.read<ControleEducare>();
    void voltar() => Navigator.of(context).maybePop();
    return switch (t.passo) {
      1 => Tela10Conhecendo(
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
      ),
      // Ordem do PDF: a tela 13 é o passo 2 e a 11 é o passo 3 (no Figma estão trocadas)
      2 => Tela13Descobrir(
        numeroPasso: 2,
        selo: '2 de 5',
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
      ),
      3 => Tela11ReconhecaControle(
        numeroPasso: 3,
        selo: '3 de 5',
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
      ),
      4 => Tela15Exercitar(
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
      ),
      // Tocar no cartão = mesmo que apertar a vogal no controle (útil sem o controle; decisão do Figma em aberto)
      5 => Tela17Conferir(
        vogal: t.vogal,
        par: [t.vogal, TrilhaVogais.pares[t.vogal]!],
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        aoTocarLetra: controle.simularAperto,
      ),
      _ => _PassoAindaSemTela(passo: t.passo, aoAvancar: t.avancar),
    };
  }
}

/// Provisório até as telas dos passos 2–5 ficarem prontas.
class _PassoAindaSemTela extends StatelessWidget {
  final int passo;
  final VoidCallback aoAvancar;
  const _PassoAindaSemTela({required this.passo, required this.aoAvancar});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Passo $passo — tela em construção'),
          TextButton(onPressed: aoAvancar, child: const Text('AVANÇAR')),
        ],
      ),
    ),
  );
}
