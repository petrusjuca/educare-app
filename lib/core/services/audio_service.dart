import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Toca as gravações da equipe (assets/audio/): vogais, sílabas e palavras.
///
/// Arquivos com o nome em MAIÚSCULAS: vogais/A.mp3 … U.mp3, vogais/AEIOU.mp3,
/// silabas/SA.mp3, PO.mp3, palavras/SAPO.mp3. Falta um arquivo? Não toca nada (sem erro na tela).
/// Uma voz nova corta a anterior: a criança pode apertar várias vezes seguidas.
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _voz = AudioPlayer();

  /// Sons de interface num tocador separado (não cortam a voz), modo de baixo atraso.
  late final AudioPlayer _efeito = AudioPlayer()
    ..setPlayerMode(PlayerMode.lowLatency).catchError((_) {})
    ..setVolume(0.5).catchError((_) {});

  /// Chaves de som (tela Configurações e painel 🐞). Ficam salvas no aparelho.
  /// narracao = falas das telas ("Conhecendo a vogal…", "Avançar!");
  /// vozConteudo = som das vogais, sílabas e palavras; efeitos = toque, acerto, erro, Parabéns.
  final narracao = ValueNotifier<bool>(true);
  final vozConteudo = ValueNotifier<bool>(true);
  final efeitos = ValueNotifier<bool>(true);

  List<ValueNotifier<bool>> get _chaves => [narracao, vozConteudo, efeitos];
  static const _nomes = ['som_narracao', 'som_voz_conteudo', 'som_efeitos'];

  /// Lê as escolhas salvas (chamado no main) e passa a salvar cada mudança.
  Future<void> carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (var i = 0; i < _chaves.length; i++) {
        _chaves[i].value = prefs.getBool(_nomes[i]) ?? true;
        final nome = _nomes[i], chave = _chaves[i];
        chave.addListener(() {
          prefs.setBool(nome, chave.value);
          if (!chave.value) parar();
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Preferências de som não carregaram: $e');
    }
  }

  /// Tudo mudo / tudo ligado.
  void silenciarTudo(bool mudo) {
    for (final c in _chaves) {
      c.value = !mudo;
    }
  }

  bool get tudoMudo => _chaves.every((c) => !c.value);

  /// Este arquivo pode tocar com as chaves atuais?
  bool _pode(String arquivo) =>
      arquivo.startsWith('falas/') ? narracao.value : vozConteudo.value;

  /// Cada fala nova ganha um número; uma sequência para quando aparece outra mais nova.
  int _geracao = 0;
  bool _falando = false;

  /// O audioplayers já procura dentro de "assets/": o caminho aqui começa em "audio/".
  Future<void> _tocar(String pasta, String nome) => falar(['$pasta/${nome.toUpperCase()}']);

  /// Fala uma sequência de gravações (caminhos dentro de assets/audio, sem ".mp3"),
  /// ex.: ['falas/passo1', 'vogais/A']. Corta o que estiver falando, a não ser que
  /// [esperarAtual] seja true: aí espera a fala atual terminar (ex.: o "Avançar!").
  Future<void> falar(List<String> arquivos, {bool esperarAtual = false}) async {
    final minha = ++_geracao;
    try {
      if (esperarAtual && _falando) {
        await _voz.onPlayerComplete.first.timeout(const Duration(seconds: 3), onTimeout: () {});
      } else {
        await _voz.stop();
      }
      for (final a in arquivos) {
        if (minha != _geracao) return; // outra fala começou
        if (!_pode(a)) continue;
        _falando = true;
        final fim = _voz.onPlayerComplete.first;
        await _voz.play(AssetSource('audio/$a.mp3'));
        await fim.timeout(const Duration(seconds: 20), onTimeout: () {});
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Áudio não tocou ($arquivos): $e');
    } finally {
      if (minha == _geracao) _falando = false;
    }
  }

  /// Som da vogal (A, E, I, O, U) ou "AEIOU" (as 5 seguidas).
  Future<void> playVowel(String vogal) => _tocar('vogais', vogal);

  /// Som da sílaba (ex.: SA, PO).
  Future<void> playSyllable(String silaba) => _tocar('silabas', silaba);

  /// Palavra inteira (ex.: SAPO).
  Future<void> playWord(String palavra) => _tocar('palavras', palavra);

  /// Som de interface (assets/audio/efeitos, gerados por tool/gerar_efeitos.py):
  /// 'toque', 'acerto', 'erro', 'parabens'.
  Future<void> efeito(String nome) async {
    if (!efeitos.value) return;
    try {
      await _efeito.stop();
      await _efeito.play(AssetSource('audio/efeitos/$nome.wav'));
    } catch (e) {
      if (kDebugMode) debugPrint('Efeito não tocou ($nome): $e');
    }
  }

  /// Para a voz (ao sair de uma tela).
  Future<void> parar() async {
    _geracao++;
    _falando = false;
    try {
      await _voz.stop();
    } catch (_) {}
  }

  void dispose() {
    _voz.dispose();
    _efeito.dispose();
  }
}
