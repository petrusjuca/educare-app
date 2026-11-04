import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/services/audio_service.dart';
import '../core/widgets/animacoes.dart';
import '../core/widgets/mascote_vivo.dart';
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
    _sub = context.read<ControleEducare>().botoes.listen((botao) {
      // Passo 4 conta acertos sem trocar de tela: o som mostra se acertou ou errou
      final noPasso4 = trilha.passo == 4 && trilha.resposta == null;
      final antes = trilha.acertosPasso4;
      trilha.aperto(botao);
      if (noPasso4 && trilha.resposta == null && 'AEIOU'.contains(botao) && botao.length == 1) {
        final acertou = trilha.acertosPasso4 > antes;
        _voz.efeito(acertou ? 'acerto' : 'erro');
        MascoteVivo.reagir(acertou ? ReacaoMascote.pulo : ReacaoMascote.tremida);
      }
    });
  }

  final _voz = AudioService();

  @override
  void dispose() {
    _sub?.cancel();
    _voz.parar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TrilhaVogais>();
    if (t.passo > 5) {
      // Vogal concluída: volta para o mapa
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    return PopScope(
      // Botão "voltar" do Android = seta "‹" da tela
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar(t);
      },
      child: TrocaDePasso(child: _tela(t)),
    );
  }

  /// Seta "‹": volta 1 passo (ou fecha o Parabéns/Atenção); no passo 1 volta para o mapa.
  void _voltar(TrilhaVogais t) {
    if (!t.voltar()) Navigator.of(context).pop();
  }

  String? _narrada;

  /// Narração (gravações da equipe) de cada tela, uma vez ao abrir. As frases que citam a
  /// vogal ("…a vogal A") só existem para o A: nas outras vogais toca só a parte geral.
  void _narrar(TrilhaVogais t, String chave) {
    if (chave == _narrada) return;
    _narrada = chave;
    final a = t.vogal == 'A';
    final falas = switch ((t.resposta, t.passo)) {
      ('parabens', _) => ['falas/parabens_resposta'],
      ('atencao', _) => ['falas/atencao'],
      (_, 1) => ['falas/passo1', 'vogais/${t.vogal}'],
      (_, 2) => ['falas/passo2_titulo', if (a) 'falas/passo2_vogal_A'],
      (_, 3) => ['falas/passo3', 'falas/pressione'],
      (_, 4) => ['falas/passo4_titulo', if (a) 'falas/passo4_vogal_A'],
      (_, 5) => ['falas/pressione'],
      _ => <String>[],
    };
    if (falas.isEmpty) return;
    // Depois do quadro (e do "Avançar!", se estiver falando); Parabéns/Atenção: depois da musiquinha
    final atraso = Duration(milliseconds: t.resposta == null ? 350 : 900);
    Future.delayed(atraso, () {
      if (mounted && _narrada == chave) _voz.falar(falas, esperarAtual: true);
    });
  }

  /// A tela do momento. A Key muda a cada passo/resposta: é ela que dispara a animação de troca.
  Widget _tela(TrilhaVogais t) {
    final chave = ValueKey('${t.vogal}-${t.passo}-${t.resposta}');
    _narrar(t, chave.value);
    // Tela de resposta por cima do passo (acerto → Parabéns; erro → Atenção)
    if (t.resposta == 'parabens') {
      return Tela12Parabens(key: chave, aoAvancar: t.avancar);
    }
    if (t.resposta == 'atencao') {
      return Tela14AtencaoIncorreta(key: chave, aoAvancar: t.avancar);
    }

    final controle = context.read<ControleEducare>();
    void voltar() => _voltar(t);
    void som() => _voz.playVowel(t.vogal);
    return switch (t.passo) {
      1 => Tela10Conhecendo(
        key: chave,
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        aoTocarSom: som,
      ),
      // Ordem do PDF: a tela 13 é o passo 2 e a 11 é o passo 3 (no Figma estão trocadas)
      2 => Tela13Descobrir(
        key: chave,
        numeroPasso: 2,
        selo: '2 de 5',
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        // Gravações "A de abelha" / "A de avião"; nas outras vogais ainda não há: toca a vogal
        aoTocarPalavra: (p) => t.vogal == 'A'
            ? _voz.falar([p == 'abelha' ? 'falas/A_de_abelha' : 'falas/A_de_aviao'])
            : som(),
      ),
      3 => Tela11ReconhecaControle(
        key: chave,
        numeroPasso: 3,
        selo: '3 de 5',
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        aoTocarSom: som,
      ),
      4 => Tela15Exercitar(
        key: chave,
        vogal: t.vogal,
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        aoTocarSom: som,
      ),
      // Tocar no cartão = mesmo que apertar a vogal no controle (útil sem o controle; decisão do Figma em aberto)
      5 => Tela17Conferir(
        key: chave,
        vogal: t.vogal,
        par: [t.vogal, TrilhaVogais.pares[t.vogal]!],
        aoAvancar: t.avancar,
        aoVoltar: voltar,
        aoTocarLetra: controle.simularAperto,
      ),
      _ => _PassoAindaSemTela(key: chave, passo: t.passo, aoAvancar: t.avancar),
    };
  }
}

/// Provisório até as telas dos passos 2–5 ficarem prontas.
class _PassoAindaSemTela extends StatelessWidget {
  final int passo;
  final VoidCallback aoAvancar;
  const _PassoAindaSemTela({super.key, required this.passo, required this.aoAvancar});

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
