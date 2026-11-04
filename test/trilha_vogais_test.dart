import 'package:flutter_test/flutter_test.dart';
import 'package:educare_app/app/controle_educare.dart';
import 'package:educare_app/app/trilha_vogais.dart';

/// Regras da Trilha das Vogais (TRILHA_VOGAIS_ESPEC_TECNICA.md + PDF da Juliane), sem controle conectado.
void main() {
  late ControleEducare controle;
  late TrilhaVogais trilha;

  setUp(() {
    controle = ControleEducare();
    trilha = TrilhaVogais(controle);
  });

  test('passos 1 e 2 avançam pelo botão AVANÇAR; apertos são ignorados', () {
    trilha.iniciarVogal('A');
    trilha.aperto('A');
    expect(trilha.passo, 1);
    expect(trilha.resposta, isNull);
    trilha.avancar();
    expect(trilha.passo, 2);
    trilha.avancar();
    expect(trilha.passo, 3);
    expect(controle.historico.first, contains('LED:A'));
  });

  test('passo 3: vogal certa → Parabéns; errada → Atenção e repete o passo', () {
    trilha.iniciarVogal('E');
    trilha.devIrParaPasso(3);
    trilha.aperto('I');
    expect(trilha.resposta, 'atencao');
    trilha.avancar(); // AVANÇAR na Atenção: tenta de novo
    expect(trilha.passo, 3);
    trilha.aperto('E');
    expect(trilha.resposta, 'parabens');
    trilha.avancar(); // AVANÇAR no Parabéns: próximo passo
    expect(trilha.passo, 4);
  });

  test('passo 4: precisa de ${TrilhaVogais.acertosParaAvancar} acertos para o Parabéns', () {
    trilha.iniciarVogal('A');
    trilha.devIrParaPasso(4);
    trilha.aperto('A');
    trilha.aperto('A');
    expect(trilha.resposta, isNull);
    expect(trilha.acertosPasso4, 2);
    trilha.aperto('O'); // erro no passo 4: manda ERROU, não muda de tela
    expect(trilha.resposta, isNull);
    expect(controle.historico.first, contains('ERROU'));
    trilha.aperto('A');
    expect(trilha.resposta, 'parabens');
  });

  test('passo 5: acende o par da ESPEC; só os 2 acesos contam; acerto conclui a vogal', () {
    trilha.iniciarVogal('U');
    trilha.devIrParaPasso(5);
    expect(controle.historico.first, contains('LED:U,A')); // par U × A
    trilha.aperto('E'); // botão apagado: ignorado
    expect(trilha.resposta, isNull);
    trilha.aperto('A'); // o par errado
    expect(trilha.resposta, 'atencao');
    trilha.avancar();
    trilha.aperto('U');
    expect(trilha.resposta, 'parabens');
    trilha.avancar();
    expect(trilha.passo, 6); // concluída: volta ao mapa
    expect(trilha.concluidas, contains('U'));
    expect(controle.historico.first, contains('LED:OFF'));
  });

  test('seta voltar: passo anterior; no passo 1 devolve false (sai da trilha)', () {
    trilha.iniciarVogal('A');
    trilha.devIrParaPasso(3);
    expect(trilha.voltar(), isTrue);
    expect(trilha.passo, 2);
    expect(controle.historico.first, contains('LED:OFF')); // passo 2 não usa o controle
    trilha.devIrParaPasso(4);
    trilha.aperto('E'); // erro no passo 4 não abre resposta; vai para o 3 e erra lá
    trilha.devIrParaPasso(3);
    trilha.aperto('E');
    expect(trilha.resposta, 'atencao');
    expect(trilha.voltar(), isTrue); // fecha o Atenção
    expect(trilha.resposta, isNull);
    expect(trilha.passo, 3);
    trilha.devIrParaPasso(1);
    expect(trilha.voltar(), isFalse);
    expect(trilha.passo, 1);
  });

  test('simulador do modo dev chega como aperto do controle', () async {
    final recebidos = <String>[];
    final sub = controle.botoes.listen(recebidos.add);
    controle.simularAperto('A');
    controle.simularAperto('CERTO');
    controle.simularAperto('XYZ'); // mensagem desconhecida: ignorada (contrato)
    await Future<void>.delayed(Duration.zero);
    expect(recebidos, ['A', 'CERTO']);
    await sub.cancel();
  });
}
