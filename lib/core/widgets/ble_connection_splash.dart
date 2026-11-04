import 'dart:async';
import 'package:flutter/material.dart';
import 'animacoes.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../modules/ble/services/ble_service.dart';

/// Tela splash que força a conexão BLE antes de entrar no app
class BleConnectionSplash extends StatefulWidget {
  final Widget nextScreen;

  const BleConnectionSplash({super.key, required this.nextScreen});

  @override
  State<BleConnectionSplash> createState() => _BleConnectionSplashState();
}

class _BleConnectionSplashState extends State<BleConnectionSplash> {
  late BleService _bleService;
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  bool _isConnecting = false;
  StreamSubscription? _scanSubscription;
  StreamSubscription? _connectionSubscription;
  String _statusMessage = 'Iniciando busca de dispositivos...';

  @override
  void initState() {
    super.initState();
    _bleService = BleService();
    _setupBleListeners();
    _startScan();
  }

  StreamSubscription<String>? _eventosSub;

  void _setupBleListeners() {
    // Mostra cada etapa da conexão na tela
    _eventosSub = _bleService.eventos.listen((m) {
      if (mounted && _isConnecting) setState(() => _statusMessage = m);
    });
    // Listener para resultados de scan
    _scanSubscription = _bleService.scanResultsStream.listen((results) {
      if (mounted) {
        setState(() {
          _scanResults = results;
          if (!_statusMessage.startsWith('Falha') && !_statusMessage.startsWith('Não conectou') &&
              !_statusMessage.startsWith('Erro')) {
            _statusMessage = results.isEmpty
                ? 'Procurando o controle EDUCARE...'
                : 'Toque no EDUCARE para conectar.';
          }
        });
      }
    });

    // Listener para mudanças de conexão
    _connectionSubscription = _bleService.connectionStateStream.listen((
      connected,
    ) {
      if (mounted && connected) {
        setState(() {
          _isConnecting = false;
          _statusMessage = 'Conectado com sucesso! 🎉';
        });

        // Navega para a tela principal após 2 segundos
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              RotaEducare(builder: (_) => widget.nextScreen),
            );
          }
        });
      }
    });
  }

  void _startScan() async {
    if (mounted) {
      setState(() {
        _isScanning = true;
        _statusMessage = 'Procurando por ESP32...';
      });
    }

    try {
      await _bleService.startScan();
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Erro ao iniciar busca: $e';
        });
      }
    }
  }

  Future<void> _connectToDevice(ScanResult result) async {
    if (mounted) {
      setState(() {
        _isConnecting = true;
        _statusMessage = 'Conectando a ${BleService.nomeDe(result)}...';
      });
    }

    try {
      final success = await _bleService.connectToDevice(result.device);

      if (!success) {
        if (mounted) {
          setState(() {
            _isConnecting = false;
            final motivo = _bleService.ultimoErro ?? '';
            _statusMessage =
                // Depois de 3 tentativas, o Bluetooth do tablet costuma estar travado (erro 133/147):
                // só desligar e ligar (ou reiniciar o tablet) libera. O app não pode fazer isso sozinho.
                'Não conectou. Desligue e ligue o Bluetooth do tablet,\n'
                'aperte o botão EN da placa e toque de novo no EDUCARE.\n'
                'Se continuar, reinicie o tablet.'
                '${motivo.isEmpty ? '' : '\n(${motivo.length > 90 ? motivo.substring(0, 90) : motivo})'}';
          });
        }
        _bleService
            .startScan(); // volta a procurar sem apagar a mensagem de falha
      }
      // Se sucesso, o listener já navega automaticamente
    } catch (e) {
      debugPrint('Erro ao conectar: $e');
      if (mounted) {
        setState(() {
          _isConnecting = false;
          final msg = e.toString();
          _statusMessage =
              'Erro: ${msg.length > 90 ? msg.substring(0, 90) : msg}';
        });
      }
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _eventosSub?.cancel();
    _bleService.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2196F3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  Icon(Icons.bluetooth, size: 64, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    'Conectar ESP32',
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Lista de dispositivos
            Expanded(
              child: _scanResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isScanning)
                            const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                          else
                            const Icon(
                              Icons.bluetooth_disabled,
                              size: 48,
                              color: Colors.white70,
                            ),
                          const SizedBox(height: 16),
                          Text(
                            _isScanning
                                ? 'Procurando...'
                                : 'Nenhum dispositivo encontrado',
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _scanResults.length,
                      itemBuilder: (context, index) {
                        final result = _scanResults[index];
                        // Nome anunciado agora (não o que o Android guardou) e EDUCARE reconhecido pelo serviço
                        final nome = BleService.nomeDe(result);
                        final isEducare = BleService.ehEducare(result);
                        final deviceName = nome.isNotEmpty
                            ? nome
                            : (isEducare
                                  ? 'EDUCARE'
                                  : 'Dispositivo desconhecido');
                        final signalStrength = result.rssi;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isEducare
                                  ? const Color(0xFF4CAF50)
                                  : Colors.grey[300]!,
                              width: 2,
                            ),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.bluetooth,
                              color: isEducare
                                  ? const Color(0xFF4CAF50)
                                  : Colors.grey,
                            ),
                            title: Text(
                              deviceName,
                              style: GoogleFonts.fredoka(
                                fontWeight: FontWeight.w600,
                                color: isEducare
                                    ? const Color(0xFF4CAF50)
                                    : Colors.black,
                              ),
                            ),
                            subtitle: Text(
                              'Sinal: $signalStrength dBm${isEducare ? ' ✓ EDUCARE' : ''}',
                              style: GoogleFonts.fredoka(fontSize: 12),
                            ),
                            trailing: _isConnecting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : ElevatedButton(
                                    onPressed: () => _connectToDevice(result),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isEducare
                                          ? const Color(0xFF4CAF50)
                                          : Colors.grey,
                                    ),
                                    child: Text(
                                      'Conectar',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                            onTap: _isConnecting
                                ? null
                                : () => _connectToDevice(result),
                          ),
                        );
                      },
                    ),
            ),

            // Footer com opção de pular (apenas para debug)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    RotaEducare(builder: (_) => widget.nextScreen),
                  );
                },
                child: Text(
                  'Continuar sem conectar (debug)',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
