import 'dart:async';
import 'package:flutter/foundation.dart';
import '../modules/ble/services/ble_service.dart';

/// Porta de entrada única dos botões do controle (CONTRATO_BLE.md v3).
/// Os apertos vêm do controle de verdade (BLE) OU do simulador do modo dev; as telas não sabem a diferença.
class ControleEducare extends ChangeNotifier {
  ControleEducare({BleService? ble}) : _ble = ble ?? BleService() {
    _subs.add(
      _ble.vowelNotificationStream.listen(
        (v) => _receber(v.toUpperCase(), simulado: false),
      ),
    );
    _subs.add(
      _ble.botaoRespostaStream.listen(
        (b) => _receber(b.toUpperCase(), simulado: false),
      ),
    );
    _subs.add(
      _ble.connectionStateStream.listen((ok) {
        _conectado = ok;
        // Contrato v3: ao reconectar, reenviar o último LED: (senão o passo 5 fica com os botões apagados)
        if (ok && _ultimoLed != null) _ble.enviarComando(_ultimoLed!);
        notifyListeners();
      }),
    );
    // Etapas da conexão no histórico do 🐞 (para diagnosticar à distância pelo print)
    _subs.add(_ble.eventos.listen((m) => _registrar('BT: $m')));
    _conectado = _ble.isConnected;
  }

  final BleService _ble;
  final List<StreamSubscription> _subs = [];
  final _botoes = StreamController<String>.broadcast();
  bool _conectado = false;
  String? _ultimoLed;

  /// Últimas 200 mensagens, com hora (painel dev): "← A" recebido, "→ LED:A" enviado, "BT: …" conexão.
  final List<String> historico = [];

  /// Cada aperto: A, E, I, O, U, CERTO ou ERRADO.
  Stream<String> get botoes => _botoes.stream;
  bool get conectado => _conectado;

  static const mensagensValidas = {'A', 'E', 'I', 'O', 'U', 'CERTO', 'ERRADO'};

  /// Usado pelo simulador do modo dev.
  void simularAperto(String botao) => _receber(botao, simulado: true);

  void _receber(String botao, {required bool simulado}) {
    // Contrato: mensagem desconhecida é ignorada
    if (!mensagensValidas.contains(botao)) return;
    _registrar('← $botao${simulado ? ' (simulado)' : ''}');
    _botoes.add(botao);
  }

  /// Envia LED:..., LED:OFF, ACERTOU ou ERROU. Sem controle conectado, só registra (nunca trava a atividade).
  Future<void> enviar(String comando) async {
    if (comando.startsWith('LED:')) _ultimoLed = comando;
    _registrar('→ $comando${_conectado ? '' : ' (sem controle)'}');
    if (_conectado && !await _ble.enviarComando(comando)) _registrar('✗ $comando não chegou ao controle');
  }

  /// Botão "Desconectar" do 🐞: solta o controle (para testar de novo do zero).
  Future<void> desconectar() async {
    _registrar('BT: desconectando pelo app');
    await _ble.disconnect();
  }

  /// Nome do controle conectado (ex.: EDUCARE-01), ou null.
  String? get nomeControle {
    final d = _ble.connectedDevice;
    if (d == null) return null;
    return d.platformName.isEmpty ? d.remoteId.str : d.platformName;
  }

  void limparHistorico() {
    historico.clear();
    notifyListeners();
  }

  void _registrar(String linha) {
    final h = DateTime.now();
    String dois(int n) => n.toString().padLeft(2, '0');
    historico.insert(0, '${dois(h.hour)}:${dois(h.minute)}:${dois(h.second)}  $linha');
    if (historico.length > 200) historico.removeLast();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _botoes.close();
    super.dispose();
  }
}
