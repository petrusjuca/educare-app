import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/educare_cores.dart';
import '../core/services/audio_service.dart';
import '../core/widgets/animacoes.dart';
import '../core/widgets/ble_connection_splash.dart';
import '../core/widgets/main_navigation.dart';
import '../figma/catalogo_telas_page.dart';
import '../figma/telas/tela_01_abertura.dart';
import '../figma/telas/tela_02_ola_professor.dart';
import '../figma/telas/tela_03_login.dart';
import '../figma/telas/tela_04_area_professor_turmas.dart';
import '../figma/telas/tela_05_turma_engajamento.dart';
import '../figma/telas/tela_06_turma_alunos.dart';
import '../figma/telas/tela_07_aluno_graficos.dart';
import '../figma/telas/tela_08_relatorio_individual.dart';
import '../figma/telas/tela_09_trilha_vogais.dart';
import '../figma/telas/tela_10_conhecendo.dart';
import '../figma/telas/tela_11_reconheca_controle.dart';
import '../figma/telas/tela_20_palavras_controle.dart';
import '../figma/telas/tela_21_palavra_lacunas.dart';
import '../figma/telas/tela_24_parabens_palavras.dart';
import '../figma/telas/tela_12_parabens.dart';
import '../figma/telas/tela_13_descobrir.dart';
import '../figma/telas/tela_14_atencao_incorreta.dart';
import '../figma/telas/tela_15_exercitar.dart';
import '../figma/telas/tela_17_conferir.dart';
import '../modules/humor/presenter/pages/humor_page.dart';
import 'configuracoes_page.dart';
import 'fluxo_palavras_page.dart';
import 'fluxo_trilha_page.dart';
import 'trilha_vogais.dart';

/// Todas as rotas do app, na ordem do software/MAPA_APP.md.
class Rotas {
  Rotas._();

  static const inicio = '/';
  static const catalogo = '/catalogo';
  static const appAntigo = '/antigo';
  static const conectar = '/conectar';
  static const humor = '/humor';
  static const mapa = '/mapa';
  static const trilha = '/trilha';
  static const palavras = '/palavras';
  static const ola = '/ola';
  static const login = '/login';
  static const turmas = '/turmas';
  static const turma = '/turma';
  static const alunos = '/alunos';
  static const aluno = '/aluno';
  static const relatorio = '/relatorio';
  static const iniciarTrilha = '/iniciar-trilha';
  static const configuracoes = '/configuracoes';

  /// Cada tela do Figma, sozinha (modo dev e atalho ?tela=NN na web).
  static final Map<String, WidgetBuilder> telasFigma = {
    '01': (c) => Tela01Abertura(aoTerminar: () {}),
    '02': (c) => const Tela02OlaProfessor(),
    '03': (c) => const Tela03Login(),
    '04': (c) => const Tela04AreaProfessorTurmas(),
    '05': (c) => const Tela05TurmaEngajamento(),
    '06': (c) => const Tela06TurmaAlunos(),
    '07': (c) => const Tela07AlunoGraficos(),
    '08': (c) => const Tela08RelatorioIndividual(),
    '09': (c) => const Tela09TrilhaVogais(),
    '10': (c) => const Tela10Conhecendo(),
    '11': (c) => const Tela11ReconhecaControle(),
    '12': (c) => const Tela12Parabens(),
    '13': (c) => const Tela13Descobrir(),
    '14': (c) => const Tela14AtencaoIncorreta(),
    '15': (c) => const Tela15Exercitar(),
    '17': (c) => const Tela17Conferir(),
    '19': (c) => const HumorPage(),
    '20': (c) => const Tela20PalavrasControle(),
    '21': (c) => const TelaPalavraLacunas(preenchidas: 0),
    '22': (c) => const TelaPalavraLacunas(preenchidas: 1),
    '23': (c) => const TelaPalavraLacunas(preenchidas: 2),
    '24': (c) => const Tela24ParabensPalavras(),
  };

  static Route<dynamic>? gerar(RouteSettings s) {
    final nome = s.name ?? inicio;
    WidgetBuilder? tela;
    if (nome.startsWith('/tela/')) {
      tela = telasFigma[nome.substring(6)];
    } else {
      tela = switch (nome) {
        inicio => (c) => Tela01Abertura(
          aoTerminar: () => Navigator.of(c).pushReplacementNamed(ola),
        ),
        ola => (c) => Tela02OlaProfessor(
          aoContinuar: () => Navigator.of(c).pushNamed(login),
        ),
        // Login só visual: ainda não há conta de professor (ENTRAR segue direto)
        login => (c) => Tela03Login(
          aoEntrar: () => Navigator.of(c).pushReplacementNamed(turmas),
        ),
        turmas => (c) => Tela04AreaProfessorTurmas(
          aoVerTurma: (_) => Navigator.of(c).pushNamed(turma),
        ),
        catalogo => (c) => const CatalogoTelasPage(),
        configuracoes => (c) => const ConfiguracoesPage(),
        appAntigo => (c) => const MainNavigation(),
        conectar => (c) => const BleConnectionSplash(
          nextScreen: _VoltaParaTras(),
        ),
        humor => (c) => HumorPage(
          aoContinuar: () => Navigator.of(c).pushNamed(mapa),
        ),
        mapa => (c) => Tela09TrilhaVogais(
          aoVoltar: () => Navigator.of(c).maybePop(),
          aoAbrirMenu: () => abrirMenuTrilhas(c),
          letraAtual: c.watch<TrilhaVogais>().proximaVogal,
          aoTocarVogalTopo: AudioService().playVowel,
          aoTocarConfiguracoes: () => Navigator.of(c).pushNamed(configuracoes),
          aoTocarLetra: (v) {
            c.read<TrilhaVogais>().iniciarVogal(v);
            Navigator.of(c).pushNamed(trilha);
          },
        ),
        trilha => (c) => const FluxoTrilhaPage(),
        palavras => (c) => const FluxoPalavrasPage(),
        turma => (c) => Tela05TurmaEngajamento(
          aoAbrirRelatorios: () => Navigator.of(c).pushNamed(alunos),
        ),
        alunos => (c) => Tela06TurmaAlunos(
          aoTocarAluno: (_) => Navigator.of(c).pushNamed(aluno),
          aoTrocarTurma: () => Navigator.of(c).maybePop(),
        ),
        aluno => (c) => Tela07AlunoGraficos(
          aoVerRelatorio: () => Navigator.of(c).pushNamed(relatorio),
          aoIniciarTrilha: () => Navigator.of(c).pushNamed(iniciarTrilha),
        ),
        relatorio => (c) => Tela08RelatorioIndividual(
          aoVoltarParaAluno: () => Navigator.of(c).maybePop(),
          aoIniciarTrilha: () => Navigator.of(c).pushNamed(iniciarTrilha),
        ),
        // INICIAR TRILHA: conectar o controle (tela que o Figma ainda não tem) → humor → mapa das trilhas.
        // O Builder dá ao humor o contexto da tela NOVA: o `c` daqui é da tela de conexão, que é
        // substituída (pushReplacement) e deixa de existir — usar `c` depois disso não navega.
        iniciarTrilha => (c) => BleConnectionSplash(
          nextScreen: Builder(
            builder: (h) => HumorPage(aoContinuar: () => Navigator.of(h).pushNamed(mapa)),
          ),
        ),
        _ => null,
      };
    }
    if (tela == null) return null;
    return RotaEducare(builder: tela, settings: s);
  }
}

/// Menu "≡" do mapa: escolher a trilha (o Figma tem o botão, mas não desenhou o menu).
void abrirMenuTrilhas(BuildContext c) {
  showModalBottomSheet<void>(
    context: c,
    backgroundColor: EducareCores.fundo,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (m) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Trilhas', style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w900, color: EducareCores.azulPrimario)),
            const SizedBox(height: 12),
            _ItemTrilha(titulo: 'Trilha das vogais', detalhe: 'A, E, I, O, U', cor: const Color(0xFFF5A623),
                aoTocar: () => Navigator.of(m).pop()),
            const SizedBox(height: 10),
            _ItemTrilha(titulo: 'Trilha das palavras', detalhe: 'Complete a palavra', cor: const Color(0xFF4CAF7A),
                aoTocar: () {
                  Navigator.of(m).pop();
                  Navigator.of(c).pushNamed(Rotas.palavras);
                }),
          ],
        ),
      ),
    ),
  );
}

class _ItemTrilha extends StatelessWidget {
  final String titulo, detalhe;
  final Color cor;
  final VoidCallback aoTocar;
  const _ItemTrilha({required this.titulo, required this.detalhe, required this.cor, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Apertavel(
      aoTocar: aoTocar,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: EducareCores.branco,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2.6, offset: Offset(0, 4))],
        ),
        child: Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(12))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: GoogleFonts.nunito(fontSize: 19, fontWeight: FontWeight.w900, color: EducareCores.azulEscuro)),
              Text(detalhe, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: EducareCores.azulPrimario)),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: EducareCores.azulPrimario, size: 30),
        ]),
      ),
    );
  }
}

/// Depois de conectar o controle, volta para a tela de onde veio.
class _VoltaParaTras extends StatefulWidget {
  const _VoltaParaTras();
  @override
  State<_VoltaParaTras> createState() => _VoltaParaTrasState();
}

class _VoltaParaTrasState extends State<_VoltaParaTras> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
