import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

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

  /// O audioplayers já procura dentro de "assets/": o caminho aqui começa em "audio/".
  Future<void> _tocar(String pasta, String nome) async {
    final arquivo = 'audio/$pasta/${nome.toUpperCase()}.mp3';
    try {
      await _voz.stop();
      await _voz.play(AssetSource(arquivo));
    } catch (e) {
      if (kDebugMode) debugPrint('Áudio não tocou ($arquivo): $e');
    }
  }

  /// Som da vogal (A, E, I, O, U) ou "AEIOU" (as 5 seguidas).
  Future<void> playVowel(String vogal) => _tocar('vogais', vogal);

  /// Som da sílaba (ex.: SA, PO).
  Future<void> playSyllable(String silaba) => _tocar('silabas', silaba);

  /// Palavra inteira (ex.: SAPO).
  Future<void> playWord(String palavra) => _tocar('palavras', palavra);

  /// Para a voz (ao sair de uma tela).
  Future<void> parar() => _voz.stop();

  void dispose() {
    _voz.dispose();
  }
}
