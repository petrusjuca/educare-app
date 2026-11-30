import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app/rotas.dart';
import '../core/theme/educare_cores.dart';

/// TELA DE TESTE (não é do Figma): abre cada tela do Figma sozinha, em tela cheia, para conferir.
/// O mesmo atalho existe no painel 🐞 do modo dev.
class CatalogoTelasPage extends StatelessWidget {
  const CatalogoTelasPage({super.key});

  static const nomes = {
    '01': 'Abertura',
    '02': 'Olá, professor(a)!',
    '03': 'Login',
    '04': 'Suas turmas',
    '05': 'Turma: engajamento',
    '06': 'Alunos da turma',
    '07': 'Aluno: gráficos',
    '08': 'Relatório individual',
    '09': 'Mapa da Trilha das Vogais',
    '10': 'Passo 1: Conhecendo a vogal',
    '11': 'Passo 3: Reconheça no controle',
    '12': 'Parabéns',
    '13': 'Passo 2: Vamos descobrir',
    '14': 'Atenção',
    '15': 'Passo 4: Vamos exercitar',
    '17': 'Passo 5: Vamos conferir',
    '19': 'Humor',
    '20': 'Palavras: reconheça no controle',
    '21': 'Palavras: S _ P _',
    '22': 'Palavras: S A P _',
    '23': 'Palavras: S A P O',
    '24': 'Parabéns (palavras)',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EducareCores.fundo,
      appBar: AppBar(title: const Text('Telas do Figma (teste)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final num in Rotas.telasFigma.keys)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: EducareCores.azulPrimario,
                child: Text(num, style: GoogleFonts.nunito(fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              title: Text(nomes[num] ?? 'Tela $num'),
              onTap: () => Navigator.of(context).pushNamed('/tela/$num'),
            ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.play_arrow),
            title: const Text('App completo (desde a abertura)'),
            onTap: () => Navigator.of(context).pushNamed(Rotas.inicio),
          ),
          ListTile(
            leading: const Icon(Icons.bluetooth),
            title: const Text('Conectar o controle'),
            onTap: () => Navigator.of(context).pushNamed(Rotas.conectar),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('App antigo (abas)'),
            onTap: () => Navigator.of(context).pushNamed(Rotas.appAntigo),
          ),
        ],
      ),
    );
  }
}
