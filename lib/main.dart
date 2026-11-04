import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'core/theme/educare_tema.dart';
import 'modules/word_game/providers/word_game_provider.dart';
import 'modules/teacher/providers/teacher_dashboard_provider.dart';
import 'modules/trilhas/providers/trilhas_provider.dart';
import 'modules/humor/providers/humor_provider.dart';
import 'modules/vowel_game/providers/vowel_game_provider.dart';
import 'modules/syllable_game/providers/syllable_game_provider.dart';
import 'modules/ble/services/ble_service.dart';
import 'core/services/audio_service.dart';
import 'app/controle_educare.dart';
import 'app/dev/painel_dev.dart';
import 'app/rotas.dart';
import 'app/trilha_vogais.dart';

Future<void> main() async {
  debugPrint('Starting application...');
  // Fontes vêm de assets/fonts/ (dentro do app): o tablet da escola pode estar sem internet.
  GoogleFonts.config.allowRuntimeFetching = false;
  // Licenças OFL das fontes (aparecem em "Licenças" do app).
  LicenseRegistry.addLicense(() async* {
    for (final f in ['Nunito', 'Poppins', 'Fredoka']) {
      yield LicenseEntryWithLineBreaks([f], await rootBundle.loadString('assets/fonts/OFL-$f.txt'));
    }
  });
  WidgetsFlutterBinding.ensureInitialized();
  await AudioService().carregar(); // liga/desliga sons como ficou da última vez
  runApp(const MainApp());
}

/// Chave do navegador: o painel dev usa para ir a qualquer tela.
final _navegador = GlobalKey<NavigatorState>();

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('Building MainApp...');
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<WordGameProvider>(
          create: (_) {
            debugPrint('Creating WordGameProvider...');
            return WordGameProvider();
          },
        ),

        ChangeNotifierProvider<TeacherDashboardProvider>(
          create: (_) {
            debugPrint('Creating TeacherDashboardProvider...');
            return TeacherDashboardProvider();
          },
        ),

        ChangeNotifierProvider<TrilhasProvider>(
          create: (_) {
            debugPrint('Creating TrilhasProvider...');
            return TrilhasProvider();
          },
        ),

        ChangeNotifierProvider<HumorProvider>(
          create: (_) {
            debugPrint('Creating HumorProvider...');
            return HumorProvider();
          },
        ),

        Provider<BleService>(
          create: (_) {
            debugPrint('Creating BleService...');
            return BleService();
          },
        ),

        ChangeNotifierProvider<ControleEducare>(
          create: (_) => ControleEducare(),
        ),

        ChangeNotifierProvider<TrilhaVogais>(
          create: (context) => TrilhaVogais(context.read<ControleEducare>()),
        ),

        Provider<AudioService>(
          create: (_) {
            debugPrint('Creating AudioService...');
            return AudioService();
          },
        ),

        ChangeNotifierProvider<VowelGameProvider>(
          create: (context) {
            final bleService = Provider.of<BleService>(context, listen: false);
            debugPrint('Creating VowelGameProvider...');
            return VowelGameProvider(bleService);
          },
        ),

        ChangeNotifierProvider<SyllableGameProvider>(
          create: (context) {
            final bleService = Provider.of<BleService>(context, listen: false);
            debugPrint('Creating SyllableGameProvider...');
            return SyllableGameProvider(bleService);
          },
        ),
      ],
      child: MaterialApp(
        title: 'Educare',
        debugShowCheckedModeBanner: false,
        theme: EducareTema.tema,
        navigatorKey: _navegador,
        // Atalho de teste só na web: ?tela=10 abre direto a tela 10 do Figma
        initialRoute: Uri.base.queryParameters['tela'] != null
            ? '/tela/${Uri.base.queryParameters['tela']}'
            : Rotas.inicio,
        onGenerateRoute: Rotas.gerar,
        // Abre SÓ a rota pedida (sem empilhar "/" antes de "/tela/NN")
        onGenerateInitialRoutes: (inicial) => [
          Rotas.gerar(RouteSettings(name: inicial)) ??
              Rotas.gerar(const RouteSettings(name: Rotas.inicio))!,
        ],
        // Botão 🐞 do modo dev por cima de todas as telas
        builder: (context, child) =>
            BotaoDev(navegador: _navegador, child: child ?? const SizedBox()),
      ),
    );
  }
}
