import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/services/audio_service.dart';
import '../core/widgets/animacoes.dart';
import '../core/widgets/mascote_vivo.dart';
import '../figma/telas/tela_20_palavras_controle.dart';
import '../figma/telas/tela_21_palavra_lacunas.dart';
import '../figma/telas/tela_24_parabens_palavras.dart';
import 'controle_educare.dart';

/// Trilha das palavras (Figma 20–24): reconheça no controle → completa "S _ P _" → Parabéns.
/// Apertar a vogal certa preenche a próxima lacuna (ACERTOU); a errada manda ERROU.
/// O Figma não diz o que acontece ao completar: aqui segue para o Parabéns depois de 1,2 s.
class FluxoPalavrasPage extends StatefulWidget {
  const FluxoPalavrasPage({super.key});

  @override
  State<FluxoPalavrasPage> createState() => _FluxoPalavrasPageState();
}

class _FluxoPalavrasPageState extends State<FluxoPalavrasPage> {
  static const palavra = 'SAPO'; // exemplo do Figma
  static const lacunas = [1, 3]; // posições das vogais (A e O)

  String _etapa = 'controle'; // controle (20) → jogo (21–23) → parabens (24)
  int _preenchidas = 0;
  StreamSubscription<String>? _sub;
  late final ControleEducare _controle;
  final _voz = AudioService();

  /// Sílaba que fica completa quando a lacuna [i] é preenchida (SAPO: SA, PO).
  static String _silaba(int i) => palavra.substring(i * 2, i * 2 + 2);

  @override
  void initState() {
    super.initState();
    _controle = context.read<ControleEducare>();
    // Depois do 1º quadro: enviar avisa outras telas (histórico), e isso não pode acontecer no meio da montagem
    WidgetsBinding.instance.addPostFrameCallback((_) => _controle.enviar('LED:OFF'));
    _falarEtapa();
    _sub = _controle.botoes.listen(_aperto);
  }

  void _aperto(String botao) {
    if (_etapa != 'jogo' || _preenchidas >= lacunas.length) return;
    if (!'AEIOU'.contains(botao) || botao.length != 1) return;
    final esperada = palavra[lacunas[_preenchidas]];
    if (botao == esperada) {
      _controle.enviar('ACERTOU');
      _voz.playSyllable(_silaba(_preenchidas)); // completou SA… e depois PO
      MascoteVivo.reagir(ReacaoMascote.pulo);
      setState(() => _preenchidas++);
      if (_preenchidas == lacunas.length) {
        // Depois da sílaba, a palavra inteira; depois o Parabéns
        Timer(const Duration(milliseconds: 900), () {
          if (mounted) _voz.playWord(palavra);
        });
        Timer(const Duration(milliseconds: 2400), () {
          if (!mounted) return;
          setState(() => _etapa = 'parabens');
          _falarEtapa();
        });
      }
    } else {
      _controle.enviar('ERROU');
      _voz.efeito('erro');
      MascoteVivo.reagir(ReacaoMascote.tremida);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _voz.parar();
    super.dispose();
  }

  /// Narração ao entrar em cada etapa (gravações da equipe).
  void _falarEtapa() {
    final falas = switch (_etapa) {
      'controle' => ['falas/palavras_instrucao'],
      'parabens' => ['falas/parabens'],
      _ => <String>[],
    };
    if (falas.isEmpty) return;
    final etapa = _etapa;
    Future.delayed(Duration(milliseconds: etapa == 'parabens' ? 900 : 350), () {
      if (mounted && _etapa == etapa) _voz.falar(falas, esperarAtual: true);
    });
  }

  /// Seta "‹"/"←" e botão voltar do Android: do jogo volta para a explicação; dela, sai da trilha.
  void _voltar() {
    if (_etapa == 'jogo') {
      setState(() {
        _etapa = 'controle';
        _preenchidas = 0;
      });
      _falarEtapa();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _voltar();
      },
      child: TrocaDePasso(child: _tela()),
    );
  }

  Widget _tela() {
    final chave = ValueKey('$_etapa-$_preenchidas');
    return switch (_etapa) {
      'controle' => Tela20PalavrasControle(
        key: chave,
        aoAvancar: () => setState(() => _etapa = 'jogo'),
        aoVoltar: _voltar,
        aoTocarSom: () => _voz.playVowel('A'), // a tela mostra "Som A"
      ),
      // Mesma chave para 0, 1 e 2 letras: a palavra completa na mesma tela, sem trocar
      'jogo' => TelaPalavraLacunas(
        key: const ValueKey('jogo'),
        palavra: palavra,
        preenchidas: _preenchidas,
        aoVoltar: _voltar,
        aoTocarSom: () => _voz.playWord(palavra),
        // Tocar no card = mesmo que apertar no controle (teste sem hardware)
        aoTocarVogal: _controle.simularAperto,
      ),
      _ => Tela24ParabensPalavras(key: chave, aoAvancar: () => Navigator.of(context).pop()),
    };
  }
}
