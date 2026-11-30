import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// Initialize FlutterBluePlus with license
void initFlutterBluePlus() {
  FlutterBluePlus.setLogLevel(LogLevel.verbose, color: true);
}

// Define a mapping between BluetoothConnectionState and BluetoothDeviceState
extension ConnectionStateToDeviceState on BluetoothConnectionState {
  BluetoothDeviceState toDeviceState() {
    switch (this) {
      case BluetoothConnectionState.connected:
        return BluetoothDeviceState.connected;
      case BluetoothConnectionState.disconnected:
        return BluetoothDeviceState.disconnected;
      default:
        return BluetoothDeviceState.disconnected;
    }
  }
}

class BleService {
  // Singleton pattern
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  // Contrato BLE v2 — fonte da verdade: EDUCARE/CONTRATO_BLE.md
  static const String TARGET_DEVICE_NAME = "EDUCARE";
  static const String SERVICE_UUID =
      "6E400001-B5A3-F393-E0A9-E50E24DCCA9E"; // Nordic UART
  static const String CHARACTERISTIC_UUID =
      "6E400003-B5A3-F393-E0A9-E50E24DCCA9E"; // TX: dispositivo → app (notify)
  static const String RX_CHARACTERISTIC_UUID =
      "6E400002-B5A3-F393-E0A9-E50E24DCCA9E"; // RX: app → dispositivo (write)

  // BLE state
  final FlutterBluePlus _flutterBlue = FlutterBluePlus();
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _vowelCharacteristic;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription? _connectionSubscription;
  StreamSubscription? _characteristicSubscription;
  final List<StreamSubscription> _serviceSubscriptions = [];
  final Map<String, BluetoothCharacteristic> _monitoredCharacteristics = {};
  Timer? _periodicReadTimer;

  // Stream controllers
  final _deviceStateController =
      StreamController<BluetoothDeviceState>.broadcast();
  final _vowelNotificationController = StreamController<String>.broadcast();
  final _botaoRespostaController =
      StreamController<String>.broadcast(); // CERTO / ERRADO
  final _scanResultsController = StreamController<List<ScanResult>>.broadcast();
  final _connectionStateController = StreamController<bool>.broadcast();
  final _bleDataController = StreamController<Map<String, dynamic>>.broadcast();

  // Streams
  Stream<BluetoothDeviceState> get deviceStateStream =>
      _deviceStateController.stream;
  Stream<String> get vowelNotificationStream =>
      _vowelNotificationController.stream;
  Stream<String> get botaoRespostaStream => _botaoRespostaController.stream;
  Stream<List<ScanResult>> get scanResultsStream =>
      _scanResultsController.stream;
  Stream<bool> get connectionStateStream => _connectionStateController.stream;
  Stream<Map<String, dynamic>> get bleDataStream => _bleDataController.stream;

  // Getters
  bool get isConnected => _connectedDevice != null;

  /// Etapas da conexão, para a tela de conectar e o histórico do 🐞 (diagnóstico à distância).
  final _eventosController = StreamController<String>.broadcast();
  Stream<String> get eventos => _eventosController.stream;
  void _evento(String m) {
    debugPrint('[BLE] $m');
    _eventosController.add(m);
  }

  /// Motivo da última falha de conexão (mostrado na tela de conectar).
  String? ultimoErro;
  StreamSubscription<List<ScanResult>>? _scanResultsSub;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  // Start scanning for BLE devices
  Future<void> startScan() async {
    // Bluetooth desligado: avisa a tela (antes saía em silêncio e a tela ficava "Procurando..." para sempre)
    var state = await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on) {
      throw Exception(
        'Bluetooth desligado. Ligue o Bluetooth e a Localização do aparelho.',
      );
    }

    // Já está procurando: não reinicia. O Android bloqueia EM SILÊNCIO quem inicia mais de
    // 5 buscas em 30 s (a busca "roda" mas não acha nada) — era a demora para o EDUCARE aparecer.
    final jaProcurando = FlutterBluePlus.isScanningNow;

    // Um ouvinte só (antes cada busca somava mais um)
    await _scanResultsSub?.cancel();
    _scanResultsSub = FlutterBluePlus.onScanResults.listen((results) {
      final ordenados = [...results]
        ..sort((a, b) => (ehEducare(b) ? 1 : 0) - (ehEducare(a) ? 1 : 0));
      _scanResultsController.add(ordenados);
    });

    // Sem tempo limite: procura até conectar ou sair da tela (o controle pode ser ligado depois)
    // removeIfGone: tira da lista quem parou de anunciar há 5 s (antes ficava um EDUCARE "fantasma":
    // visto uma vez, depois conectado a outro aparelho ou reiniciando, e o toque nele não conectava)
    if (!jaProcurando) {
      await FlutterBluePlus.startScan(
        androidUsesFineLocation: true,
        continuousUpdates: true,
        continuousDivisor: 4, // sinal atualizado sem inundar a tela
        removeIfGone: const Duration(seconds: 5),
      );
    }
  }

  /// Nome que o controle está anunciando agora (o firmware manda na resposta de busca).
  /// O platformName é o nome que o Android guardou e pode demorar horas para aparecer.
  static String nomeDe(ScanResult r) {
    final anunciado = r.advertisementData.advName;
    return anunciado.isNotEmpty ? anunciado : r.device.platformName;
  }

  /// É um controle Educare? Pelo nome OU pelo serviço Nordic UART, que vai no anúncio principal.
  static bool ehEducare(ScanResult r) =>
      nomeDe(r).toUpperCase().contains(TARGET_DEVICE_NAME) ||
      r.advertisementData.serviceUuids.contains(Guid(SERVICE_UUID));

  // Stop scanning for BLE devices
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  // Connect to a specific device
  /// Conexão em andamento (só pode haver UMA).
  Future<bool>? _conectando;

  /// Conecta ao controle. Se já há uma conexão em andamento, espera ela em vez de abrir outra:
  /// duas ao mesmo tempo se sabotam (o disconnect() de uma, ao falhar, derruba a outra) e
  /// nenhuma conecta — era o "aparece mas não conecta" de 04/11 (prints com 2 "tentativa 3").
  Future<bool> connectToDevice(BluetoothDevice device) {
    if (_connectedDevice?.remoteId == device.remoteId && isConnected) return Future.value(true);
    final andamento = _conectando;
    if (andamento != null) {
      _evento('já está conectando: esperando a tentativa atual');
      return andamento;
    }
    final nova = _conectar(device).whenComplete(() => _conectando = null);
    _conectando = nova;
    return nova;
  }

  /// Espera o Android dar este aparelho como desconectado (no máximo 3 s).
  /// Sem isso, um aviso de "desconectado" atrasado da tentativa anterior pode chegar logo depois
  /// do connect() novo e ser lido como a resposta dele: falha "instantânea" com 133 (0,22 s em 05/11).
  Future<void> _esperarDesconectado(BluetoothDevice device) async {
    if (device.isConnected) {
      try {
        await device.disconnect();
      } catch (_) {}
    }
    await device.connectionState
        .where((s) => s == BluetoothConnectionState.disconnected)
        .first
        .timeout(const Duration(seconds: 3), onTimeout: () => BluetoothConnectionState.disconnected);
  }

  Future<bool> _conectar(BluetoothDevice device) async {
    // Diagnóstico: cada mudança de estado que o Android avisa, com o motivo (vai para o histórico do 🐞)
    final relogio = Stopwatch()..start();
    StreamSubscription? estados;
    try {
      estados = FlutterBluePlus.events.onConnectionStateChanged
          .where((e) => e.device.remoteId == device.remoteId)
          .listen((e) {
        final m = device.disconnectReason;
        final motivo = (e.connectionState == BluetoothConnectionState.disconnected && m != null)
            ? ' (motivo ${m.code} ${m.description ?? ''})'
            : '';
        _evento('Android: ${e.connectionState.name}$motivo em ${relogio.elapsedMilliseconds} ms');
      });
    } catch (_) {} // sem Bluetooth (testes no computador)
    try {
      await _esperarDesconectado(device);
      // No Android, conectar com a busca ligada costuma falhar (erro 133): para a busca antes
      await FlutterBluePlus.stopScan();
      // Samsung e outros: esperar o rádio sair da busca antes de conectar (evita o erro 133)
      await Future.delayed(const Duration(milliseconds: 1000));
      Object? erro;
      // Só conexão DIRETA (autoConnect: false). O modo automático foi tirado: o plugin não fecha
      // (close) a conexão automática ao falhar, e cada falha prendia uma das poucas vagas de
      // conexão do Bluetooth do Android — até nada mais conectar sem reiniciar o Bluetooth.
      // 2 tentativas de 30 s (o mesmo tempo do nRF Connect, que conectava quando o app desistia
      // com 15 s: em 05/11 a antena perdia muitos pacotes e a conexão demorava a "pegar").
      const tentativas = 2;
      for (var tentativa = 1; tentativa <= tentativas; tentativa++) {
        final inicio = DateTime.now();
        String segundos() => '${DateTime.now().difference(inicio).inMilliseconds / 1000} s';
        try {
          _evento('conectando (tentativa $tentativa de $tentativas)');
          await device.connect(
            license: License.free,
            autoConnect: false,
            mtu:
                null, // sem negociar pacote maior (os comandos do contrato cabem nos 20 bytes padrão)
            timeout: const Duration(seconds: 30),
          );
          erro = null;
          _evento('conectado em ${segundos()}; procurando os serviços do controle');
          break;
        } catch (e) {
          erro = e;
          _evento('tentativa $tentativa falhou depois de ${segundos()}: $e');
          try {
            await device.disconnect(); // o plugin faz disconnect + close (libera a vaga)
          } catch (_) {}
          if (tentativa < tentativas) {
            await _esperarDesconectado(device);
            await Future.delayed(const Duration(seconds: 2)); // deixa chegar qualquer aviso atrasado
          }
        }
      }
      if (erro != null) throw erro;
      ultimoErro = null;
      _connectedDevice = device;

      // Listen for connection state changes
      _connectionSubscription = device.connectionState.listen((state) {
        // Convert BluetoothConnectionState to BluetoothDeviceState
        final deviceState = state == BluetoothConnectionState.connected
            ? BluetoothDeviceState.connected
            : BluetoothDeviceState.disconnected;
        _deviceStateController.add(deviceState);
        _connectionStateController.add(
          state == BluetoothConnectionState.connected,
        );

        if (state == BluetoothConnectionState.disconnected) {
          _evento('desconectado');
          _cleanupConnection();
        }
      });

      // Discover services
      await _discoverServicesAndCharacteristics();

      return true;
    } catch (e) {
      debugPrint('Error connecting to device: $e');
      ultimoErro = e.toString();
      _cleanupConnection();
      return false;
    } finally {
      await estados?.cancel();
    }
  }

  // Discover services and characteristics
  Future<void> _discoverServicesAndCharacteristics() async {
    if (_connectedDevice == null) return;

    try {
      List<BluetoothService> services = await _connectedDevice!
          .discoverServices(timeout: 10);
      _evento('${services.length} serviços encontrados');

      // Serviço do contrato (Nordic UART — ver CONTRATO_BLE.md): TX recebe, RX envia
      for (BluetoothService service in services) {
        if (service.uuid != Guid(SERVICE_UUID)) continue;
        for (BluetoothCharacteristic characteristic
            in service.characteristics) {
          if (characteristic.uuid == Guid(CHARACTERISTIC_UUID)) {
            _vowelCharacteristic = characteristic;
          } else if (characteristic.uuid == Guid(RX_CHARACTERISTIC_UUID)) {
            _writeCharacteristic = characteristic;
          }
        }
      }

      // Firmware fora do contrato (antigo): primeira característica NOTIFY e primeira WRITE
      if (_vowelCharacteristic == null || _writeCharacteristic == null) {
        for (BluetoothService service in services) {
          for (BluetoothCharacteristic c in service.characteristics) {
            if (_vowelCharacteristic == null &&
                (c.properties.notify || c.properties.indicate)) {
              _vowelCharacteristic = c;
            }
            if (_writeCharacteristic == null &&
                (c.properties.write || c.properties.writeWithoutResponse)) {
              _writeCharacteristic = c;
            }
          }
        }
      }
      _evento(
        'recebe (TX): ${_vowelCharacteristic != null ? 'ok' : 'NÃO ACHOU'} · '
        'envia (RX): ${_writeCharacteristic != null ? 'ok' : 'NÃO ACHOU'}',
      );

      // Só a notificação do contrato. NÃO ligar notificação/leitura em tudo (o código antigo fazia isso:
      // apertos chegavam 2 vezes e as leituras periódicas brigavam com os comandos no Android)
      if (_vowelCharacteristic != null) await _setupNotifications();
    } catch (e) {
      _evento('erro ao procurar serviços: $e');
    }
  }

  // Setup notifications for the vowel characteristic
  Future<void> _setupNotifications() async {
    if (_vowelCharacteristic == null) return;

    try {
      // Enable notifications
      await _vowelCharacteristic!.setNotifyValue(true);

      // Listen for notifications
      _characteristicSubscription = _vowelCharacteristic!.onValueReceived
          .listen((value) {
            if (value.isNotEmpty) {
              // Convert the received bytes to a string
              String data = String.fromCharCodes(value);
              debugPrint('Received notification: $data');

              _processarMensagem(data);
            }
          });

      _evento('pronto: ouvindo os botões do controle');
    } catch (e) {
      _evento('erro ao ligar a notificação: $e');
    }
  }

  // Trata uma mensagem recebida do dispositivo (contrato v2 + formatos legados)
  // e alimenta os dois canais que os jogos escutam (vowelNotificationStream e bleDataStream)
  void _processarMensagem(String data) {
    final msg = data.trim();
    if (msg == 'CERTO' || msg == 'ERRADO') {
      _botaoRespostaController.add(msg);
      return;
    }
    final vogal = _extractVowelFromData(msg);
    if (vogal == null) _evento('mensagem desconhecida do controle: "$msg"');
    if (vogal != null) {
      _vowelNotificationController.add(vogal);
      _bleDataController.add({
        'vogal': vogal,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  // Envia comando app → dispositivo: ACERTOU / ERROU / LED:A,E / LED:OFF (contrato v2)
  Future<bool> enviarComando(String comando) async {
    final characteristic = _writeCharacteristic;
    if (characteristic == null) {
      // Sem dispositivo conectado o jogo segue normal (modo simulador); comando é descartado
      _evento('comando "$comando" descartado: controle sem canal de escrita');
      return false;
    }
    try {
      await characteristic.write(
        comando.codeUnits,
        withoutResponse: characteristic.properties.writeWithoutResponse,
      );
      return true;
    } catch (e) {
      _evento('erro ao enviar "$comando": $e');
      return false;
    }
  }

  // Extract vowel data from BLE notification string
  String? _extractVowelFromData(String dataString) {
    // Handle different BLE payload formats from ESP32
    // Format 1: Single character (e.g., "A", "E", "I", "O", "U")
    if (dataString.length == 1 && 'AEIOUaeiou'.contains(dataString)) {
      return dataString.toUpperCase();
    }

    // Format 2: Code format (e.g., "0", "1", "2", "3", "4")
    if (dataString.length == 1 && '01234'.contains(dataString)) {
      const vowelMap = {'0': 'A', '1': 'E', '2': 'I', '3': 'O', '4': 'U'};
      return vowelMap[dataString];
    }

    // Format 3: Button format (e.g., "BTN_A", "BTN_E", etc.)
    if (dataString.startsWith('BTN_') && dataString.length == 5) {
      String vowel = dataString.substring(4);
      if ('AEIOU'.contains(vowel)) {
        return vowel;
      }
    }

    // Format 4: VOGAL format (e.g., "VOGAL:A", "VOGAL:E", etc.)
    if (dataString.startsWith('VOGAL:')) {
      String vowel = dataString.substring(6).trim();
      if ('AEIOU'.contains(vowel)) {
        return vowel;
      }
    }

    // Format 5: JSON-like format (e.g., '{"vowel":"A"}')
    if (dataString.startsWith('{') && dataString.contains('vowel')) {
      try {
        // Simple parsing for vowel field
        int vowelIndex = dataString.indexOf('"vowel"');
        if (vowelIndex != -1) {
          int colonIndex = dataString.indexOf(':', vowelIndex);
          int quoteStart = dataString.indexOf('"', colonIndex);
          int quoteEnd = dataString.indexOf('"', quoteStart + 1);
          if (quoteStart != -1 && quoteEnd != -1) {
            String vowel = dataString.substring(quoteStart + 1, quoteEnd);
            if ('AEIOU'.contains(vowel)) {
              return vowel;
            }
          }
        }
      } catch (e) {
        debugPrint('Error parsing JSON-like vowel data: $e');
      }
    }

    // If no recognized format, return null
    return null;
  }

  // Disconnect from the current device
  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      try {
        await _connectedDevice!.disconnect();
      } catch (e) {
        debugPrint('Error disconnecting: $e');
      }
    }
    _cleanupConnection();
  }

  // Clean up connection resources
  void _cleanupConnection() {
    _connectionSubscription?.cancel();
    _characteristicSubscription?.cancel();

    // Cancel all service subscriptions
    for (var subscription in _serviceSubscriptions) {
      subscription.cancel();
    }
    _serviceSubscriptions.clear();

    // Cancel periodic read timer
    _periodicReadTimer?.cancel();
    _periodicReadTimer = null;

    _connectedDevice = null;
    _vowelCharacteristic = null;
    _writeCharacteristic = null;
    _monitoredCharacteristics.clear();
    _connectionStateController.add(false);

    debugPrint('Connection resources cleaned up');
  }

  // Dispose of resources
  void dispose() {
    _connectionSubscription?.cancel();
    _characteristicSubscription?.cancel();

    // Cancel all service subscriptions
    for (var subscription in _serviceSubscriptions) {
      subscription.cancel();
    }
    _serviceSubscriptions.clear();

    // Cancel periodic read timer
    _periodicReadTimer?.cancel();
    _periodicReadTimer = null;

    _deviceStateController.close();
    _vowelNotificationController.close();
    _botaoRespostaController.close();
    _scanResultsController.close();
    _connectionStateController.close();
    _bleDataController.close();

    debugPrint('BLE service disposed');
  }
}
