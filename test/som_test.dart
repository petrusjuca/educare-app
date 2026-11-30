import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:educare_app/core/services/audio_service.dart';

/// Chaves de som: lê o que ficou salvo e salva cada mudança.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('narração desligada continua desligada ao abrir de novo; silenciar tudo salva as 3', () async {
    SharedPreferences.setMockInitialValues({'som_narracao': false});
    final a = AudioService();
    await a.carregar();
    expect(a.narracao.value, isFalse);
    expect(a.vozConteudo.value, isTrue);

    a.silenciarTudo(true);
    expect(a.tudoMudo, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('som_efeitos'), isFalse);
    expect(prefs.getBool('som_voz_conteudo'), isFalse);
  });
}
