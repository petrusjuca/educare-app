import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';
import '../theme/educare_cores.dart';

/// Chaves de som (usadas na tela Configurações e no painel 🐞).
class ControlesDeSom extends StatelessWidget {
  const ControlesDeSom({super.key});

  @override
  Widget build(BuildContext context) {
    final a = AudioService();
    return ListenableBuilder(
      listenable: Listenable.merge([a.narracao, a.vozConteudo, a.efeitos]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Chave('Narração das telas', '"Conhecendo a vogal…", "Avançar!", Parabéns…', a.narracao),
          _Chave('Voz das vogais e palavras', 'A, E, I, O, U, SA, PO, SAPO', a.vozConteudo),
          _Chave('Sons dos botões', 'toque, acerto, erro, musiquinha do Parabéns', a.efeitos),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => a.silenciarTudo(!a.tudoMudo),
            icon: Icon(a.tudoMudo ? Icons.volume_up_rounded : Icons.volume_off_rounded),
            label: Text(a.tudoMudo ? 'Ligar todos os sons' : 'Silenciar tudo'),
          ),
        ],
      ),
    );
  }
}

class _Chave extends StatelessWidget {
  final String titulo, detalhe;
  final ValueNotifier<bool> valor;
  const _Chave(this.titulo, this.detalhe, this.valor);

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeTrackColor: EducareCores.azulPrimario,
      title: Text(titulo, style: GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 17, color: EducareCores.azulEscuro)),
      subtitle: Text(detalhe, style: GoogleFonts.nunito(fontSize: 13, color: EducareCores.azulPrimario)),
      value: valor.value,
      onChanged: (v) => valor.value = v,
    );
  }
}
