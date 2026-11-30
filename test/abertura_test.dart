import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:educare_app/figma/telas/tela_01_abertura.dart';

/// Abertura: anima e segue sozinha para a próxima tela, uma vez só, em ~2,5 s.
void main() {
  testWidgets('abertura chama aoTerminar uma vez, depois de 2,5 s', (tester) async {
    var fim = 0;
    await tester.pumpWidget(MaterialApp(home: Tela01Abertura(aoTerminar: () => fim++)));
    await tester.pump(); // 1º quadro: a animação começa aqui
    await tester.pump(const Duration(milliseconds: 2400));
    expect(fim, 0);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(fim, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(fim, 1);
  });

  testWidgets('reduzir movimento: rosto parado e mesmo tempo', (tester) async {
    var fim = 0;
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(home: Tela01Abertura(aoTerminar: () => fim++)),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2600));
    expect(fim, 1);
  });
}
