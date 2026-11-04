import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:educare_app/app/controle_educare.dart';
import 'package:educare_app/app/fluxo_palavras_page.dart';
import 'package:educare_app/app/rotas.dart';
import 'package:educare_app/app/trilha_vogais.dart';
import 'package:educare_app/figma/telas/tela_09_trilha_vogais.dart';
import 'package:educare_app/figma/telas/tela_10_conhecendo.dart';
import 'package:educare_app/figma/telas/tela_13_descobrir.dart';

/// Setas "‹" de verdade: mapa → vogal → passo 2 → volta ao 1 → volta ao mapa.
/// Dois quadros: no 1º a tela nova é montada fora do palco; no 2º a animação já terminou.
Future<void> quadros(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('seta voltar: passo anterior e, no passo 1, o mapa', (tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final controle = ControleEducare();
    final trilha = TrilhaVogais(controle);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controle),
        ChangeNotifierProvider.value(value: trilha),
      ],
      child: MaterialApp(
        onGenerateRoute: Rotas.gerar,
        onGenerateInitialRoutes: (_) => [Rotas.gerar(const RouteSettings(name: Rotas.mapa))!],
      ),
    ));
    await quadros(tester);
    expect(find.byType(Tela09TrilhaVogais), findsOneWidget);

    // Abre a vogal A pelo mapa (mesmo caminho do toque no cartão)
    trilha.iniciarVogal('A');
    Navigator.of(tester.element(find.byType(Tela09TrilhaVogais))).pushNamed(Rotas.trilha);
    await quadros(tester);
    expect(find.byType(Tela10Conhecendo), findsOneWidget);

    trilha.avancar();
    await quadros(tester);
    expect(find.byType(Tela13Descobrir), findsOneWidget);

    // Seta "‹" do cabeçalho
    await tester.tap(find.bySemanticsLabel('Voltar').last);
    await quadros(tester);
    expect(trilha.passo, 1);
    expect(find.byType(Tela10Conhecendo), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar').last);
    await quadros(tester);
    expect(find.byType(Tela10Conhecendo), findsNothing);
    expect(find.byType(Tela09TrilhaVogais), findsOneWidget);
  });

  testWidgets('menu ≡ do mapa abre a Trilha das palavras', (tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final controle = ControleEducare();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controle),
        ChangeNotifierProvider(create: (_) => TrilhaVogais(controle)),
      ],
      child: MaterialApp(
        onGenerateRoute: Rotas.gerar,
        onGenerateInitialRoutes: (_) => [Rotas.gerar(const RouteSettings(name: Rotas.mapa))!],
      ),
    ));
    await quadros(tester);
    tester.widget<Tela09TrilhaVogais>(find.byType(Tela09TrilhaVogais)).aoAbrirMenu!();
    await quadros(tester);
    await tester.tap(find.text('Trilha das palavras'));
    await quadros(tester);
    expect(find.byType(FluxoPalavrasPage), findsOneWidget);
  });
}
