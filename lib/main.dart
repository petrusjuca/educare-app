import 'package:flutter/material.dart';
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
import 'figma/catalogo_telas_page.dart';
import 'figma/telas/tela_01_abertura.dart';

void main() {
  debugPrint('Starting application...');
  runApp(const MainApp());
}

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
        // Abre na tela 01 do Figma. Enquanto a tela 02 não existe, segue para o
        // catálogo de telas (teste), que também dá acesso ao controle e ao app antigo.
        home: Builder(
          builder: (context) {
            // Atalho de teste só na web: ?tela=10 abre direto a tela 10 do Figma
            final atalho = CatalogoTelasPage.prontas[Uri.base.queryParameters['tela']];
            if (atalho != null) return atalho(context);
            return Tela01Abertura(
            aoTerminar: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const CatalogoTelasPage())),
            );
          },
        ),
      ),
    );
  }
}
