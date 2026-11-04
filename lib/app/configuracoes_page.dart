import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/educare_cores.dart';
import '../core/widgets/controles_som.dart';

/// Configurações (botão da barra de baixo do mapa). O Figma não desenhou esta tela:
/// usa as cores e a fonte do app. Por enquanto só tem o som.
class ConfiguracoesPage extends StatelessWidget {
  const ConfiguracoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EducareCores.fundo,
      appBar: AppBar(
        backgroundColor: EducareCores.azulPrimario,
        foregroundColor: EducareCores.branco,
        title: Text('Configurações', style: GoogleFonts.nunito(fontWeight: FontWeight.w900)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Som', style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w900, color: EducareCores.azulPrimario)),
              const SizedBox(height: 4),
              const ControlesDeSom(),
            ],
          ),
        ),
      ),
    );
  }
}
