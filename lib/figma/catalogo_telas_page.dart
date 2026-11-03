import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/educare_cores.dart';
import '../core/widgets/ble_connection_splash.dart';
import '../core/widgets/main_navigation.dart';
import '../modules/humor/presenter/pages/humor_page.dart';
import 'telas/tela_01_abertura.dart';
import 'telas/tela_10_conhecendo.dart';

/// TELA DE TESTE (não é do Figma): abre cada tela do Figma em tela cheia para conferir.
/// Some quando a navegação do Figma estiver completa (ver software/MAPA_APP.md).
class CatalogoTelasPage extends StatelessWidget {
  const CatalogoTelasPage({super.key});

  /// Telas prontas por número do PNG (usado pelo atalho de teste `?tela=NN` na versão web).
  static final Map<String, WidgetBuilder> prontas = {
    '01': (c) => Tela01Abertura(aoTerminar: () {}),
    '10': (c) => const Tela10Conhecendo(),
    '19': (c) => const HumorPage(),
  };

  @override
  Widget build(BuildContext context) {
    // (número do PNG, nome, tela pronta? → construtor)
    final telas = <(String, String, WidgetBuilder?)>[
      ('01', 'Abertura', (c) => Tela01Abertura(aoTerminar: () => Navigator.of(c).maybePop())),
      ('02', 'Olá, professor(a)!', null),
      ('03', 'Login', null),
      ('04', 'Suas turmas', null),
      ('05', 'Turma: engajamento', null),
      ('06', 'Alunos da turma', null),
      ('07', 'Aluno: gráficos', null),
      ('08', 'Relatório individual', null),
      ('09', 'Mapa da Trilha das Vogais', null),
      ('10', 'Passo 1: Conhecendo', (c) => const Tela10Conhecendo()),
      ('13', 'Passo 2: Vamos descobrir', null),
      ('11', 'Passo 3: Reconheça no controle', null),
      ('12', 'Parabéns', null),
      ('14', 'Atenção', null),
      ('15', 'Passo 4: Vamos exercitar', null),
      ('17', 'Passo 5: Vamos conferir', null),
      ('19', 'Humor', (c) => const HumorPage()),
      ('20', 'Palavras: reconheça no controle', null),
      ('21', 'Palavras: S _ P _', null),
      ('22', 'Palavras: S A P _', null),
      ('23', 'Palavras: S A P O', null),
    ];

    return Scaffold(
      backgroundColor: EducareCores.fundo,
      appBar: AppBar(title: const Text('Telas do Figma (teste)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (num, nome, tela) in telas)
            ListTile(
              enabled: tela != null,
              leading: CircleAvatar(
                backgroundColor: tela != null ? EducareCores.azulPrimario : EducareCores.bloqueadaFundo,
                child: Text(num, style: GoogleFonts.nunito(fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              title: Text(nome),
              subtitle: Text(tela != null ? 'igual ao Figma' : 'ainda não feita'),
              onTap: tela == null ? null : () => Navigator.of(context).push(MaterialPageRoute(builder: tela)),
            ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.bluetooth),
            title: const Text('Conectar o controle e abrir o app antigo (abas)'),
            subtitle: const Text('Para testar os botões do controle enquanto as telas novas não ficam prontas'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const BleConnectionSplash(nextScreen: MainNavigation()))),
          ),
        ],
      ),
    );
  }
}
