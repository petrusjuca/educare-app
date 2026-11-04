import 'package:flutter/foundation.dart';
import 'controle_educare.dart';

/// Regras da Trilha das Vogais (pedagogia/TRILHA_VOGAIS_ESPEC_TECNICA.md; em conflito vale o PDF da Juliane).
/// Ordem dos passos = PDF: 1 apresentação, 2 contextualização, 3 reconhecimento tátil, 4 fixação, 5 discriminação.
class TrilhaVogais extends ChangeNotifier {
  TrilhaVogais(this.controle);

  final ControleEducare controle;

  static const vogais = ['A', 'E', 'I', 'O', 'U'];

  /// Par do exercício de discriminação (passo 5), da ESPEC.
  static const pares = {'A': 'E', 'E': 'I', 'I': 'O', 'O': 'U', 'U': 'A'};

  /// "Acertos satisfatórios" do passo 4 (ESPEC: começar com 3; ajustar com as professoras).
  static const acertosParaAvancar = 3;

  String vogal = 'A';
  int passo = 1; // 1 a 5
  int acertosPasso4 = 0;
  final Set<String> concluidas = {};

  /// Tela de resposta aberta por cima do passo: 'parabens', 'atencao' ou null.
  String? resposta;

  bool liberada(String v) =>
      v == 'A' ||
      concluidas.contains(vogais[vogais.indexOf(v) - 1]) ||
      concluidas.contains(v);

  void iniciarVogal(String v) {
    vogal = v;
    passo = 1;
    acertosPasso4 = 0;
    resposta = null;
    controle.enviar('LED:OFF');
    notifyListeners();
  }

  /// Botão AVANÇAR da tela atual.
  void avancar() {
    if (resposta != null) {
      // Parabéns → segue; Atenção → tenta de novo o mesmo passo
      final eraParabens = resposta == 'parabens';
      resposta = null;
      if (eraParabens) _proximoPasso();
      notifyListeners();
      return;
    }
    // Passos 1 e 2 avançam pelo botão; 3, 4 e 5 avançam pelo controle (mas o AVANÇAR também segue, para a professora)
    _proximoPasso();
    notifyListeners();
  }

  void _proximoPasso() {
    if (passo < 5) {
      passo++;
      acertosPasso4 = 0;
      _acenderLeds();
    } else {
      concluidas.add(vogal);
      controle.enviar('LED:OFF');
      passo = 6; // 6 = vogal concluída (volta ao mapa)
    }
  }

  void _acenderLeds() {
    if (passo == 3 || passo == 4) controle.enviar('LED:$vogal');
    if (passo == 5) controle.enviar('LED:$vogal,${pares[vogal]}');
    if (passo < 3) controle.enviar('LED:OFF');
  }

  /// Um aperto no controle (ou no simulador). CERTO/ERRADO não são usados na Trilha das Vogais (CONTRATO v3).
  void aperto(String botao) {
    if (resposta != null || passo < 3 || passo > 5) return;
    if (!TrilhaVogais.vogais.contains(botao)) return;
    final certo = botao == vogal;
    // No passo 5 só os 2 botões acesos contam
    if (passo == 5 && botao != vogal && botao != pares[vogal]) {
      return;
    }
    if (certo) {
      controle.enviar('ACERTOU');
      if (passo == 4) {
        acertosPasso4++;
        if (acertosPasso4 < acertosParaAvancar) {
          notifyListeners();
          return;
        }
      }
      resposta = 'parabens';
    } else {
      controle.enviar('ERROU');
      if (passo == 4) {
        notifyListeners();
        return;
      }
      resposta = 'atencao';
    }
    notifyListeners();
  }

  // ---------- Atalhos do modo dev ----------
  /// Primeira vogal ainda não concluída (null quando todas foram feitas).
  String? get proximaVogal {
    for (final v in const ['A', 'E', 'I', 'O', 'U']) {
      if (!concluidas.contains(v)) return v;
    }
    return null;
  }

  /// Seta "‹" de um passo: volta 1 passo. Devolve false no passo 1 (aí quem chamou sai da trilha).
  bool voltar() {
    if (resposta != null) {
      resposta = null; // fecha o Parabéns/Atenção e fica no passo
    } else if (passo > 1 && passo <= 5) {
      passo--;
    } else {
      return false;
    }
    acertosPasso4 = 0;
    _acenderLeds();
    notifyListeners();
    return true;
  }

  void devIrParaPasso(int n) {
    passo = n.clamp(1, 5);
    resposta = null;
    acertosPasso4 = 0;
    _acenderLeds();
    notifyListeners();
  }

  void devMostrarResposta(String? r) {
    resposta = r;
    notifyListeners();
  }

  void devConcluirVogal() {
    concluidas.add(vogal);
    passo = 6;
    resposta = null;
    controle.enviar('LED:OFF');
    notifyListeners();
  }

  void devZerar() {
    concluidas.clear();
    iniciarVogal('A');
  }
}
