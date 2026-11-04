import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  @override
  void initState() {
    super.initState();
    _controle = context.read<ControleEducare>();
    _controle.enviar('LED:OFF');
    _sub = _controle.botoes.listen(_aperto);
  }

  void _aperto(String botao) {
    if (_etapa != 'jogo' || _preenchidas >= lacunas.length) return;
    if (!'AEIOU'.contains(botao) || botao.length != 1) return;
    final esperada = palavra[lacunas[_preenchidas]];
    if (botao == esperada) {
      _controle.enviar('ACERTOU');
      setState(() => _preenchidas++);
      if (_preenchidas == lacunas.length) {
        Timer(const Duration(milliseconds: 1200), () {
          if (mounted) setState(() => _etapa = 'parabens');
        });
      }
    } else {
      _controle.enviar('ERROU');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void voltar() => Navigator.of(context).maybePop();
    return switch (_etapa) {
      'controle' => Tela20PalavrasControle(
        aoAvancar: () => setState(() => _etapa = 'jogo'),
        aoVoltar: voltar,
      ),
      'jogo' => TelaPalavraLacunas(
        palavra: palavra,
        preenchidas: _preenchidas,
        aoVoltar: voltar,
        // Tocar no card = mesmo que apertar no controle (teste sem hardware)
        aoTocarVogal: _controle.simularAperto,
      ),
      _ => Tela24ParabensPalavras(aoAvancar: voltar),
    };
  }
}
