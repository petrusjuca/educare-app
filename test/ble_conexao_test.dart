import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:educare_app/modules/ble/services/ble_service.dart';

/// Bug de 04/11: dois pedidos de conexão ao mesmo tempo se sabotavam e nenhum conectava.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('segundo pedido de conexão espera o primeiro (nunca 2 ao mesmo tempo)', () async {
    final ble = BleService();
    final eventos = <String>[];
    final sub = ble.eventos.listen(eventos.add);
    final controle = BluetoothDevice.fromId('00:11:22:33:44:55');

    final primeiro = ble.connectToDevice(controle);
    final segundo = ble.connectToDevice(controle); // ex.: toque duplo, ou o "Conectar" do 🐞
    expect(identical(primeiro, segundo), isTrue);

    await primeiro; // aqui não há Bluetooth: falha, mas uma vez só
    await Future<void>.delayed(Duration.zero);
    expect(eventos.where((e) => e.contains('já está conectando')).length, 1);

    // Terminada a primeira, um pedido novo pode começar
    final terceiro = ble.connectToDevice(controle);
    expect(identical(primeiro, terceiro), isFalse);
    await terceiro;
    await sub.cancel();
  });
}
