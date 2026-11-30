import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/widgets/controles_som.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/educare_cores.dart';
import '../controle_educare.dart';
import '../rotas.dart';
import '../trilha_vogais.dart';

/// Modo dev ligado? Para a versão das escolas, trocar para false (o botão 🐞 some).
const bool kModoDev = true;

/// Botão 🐞 flutuante, arrastável, por cima de todas as telas. Abre o painel de testes.
class BotaoDev extends StatefulWidget {
  final GlobalKey<NavigatorState> navegador;
  final Widget child;
  const BotaoDev({super.key, required this.navegador, required this.child});

  @override
  State<BotaoDev> createState() => _BotaoDevState();
}

class _BotaoDevState extends State<BotaoDev> {
  // Distância do canto de baixo à direita (arrastável)
  double _direita = 16, _baixo = 110;

  @override
  Widget build(BuildContext context) {
    // ?dev=0 na web esconde o 🐞 (usado nos prints de comparação com o Figma)
    if (!kModoDev || Uri.base.queryParameters['dev'] == '0') {
      return widget.child;
    }
    return LayoutBuilder(
      builder: (context, tela) {
        return Stack(
          children: [
            widget.child,
            Positioned(
              right: _direita,
              bottom: _baixo,
              child: GestureDetector(
                onPanUpdate: (d) => setState(() {
                  _direita -= d.delta.dx;
                  _baixo -= d.delta.dy;
                }),
                onTap: () => _abrirPainel(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white70, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🐞', style: TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _abrirPainel() {
    final ctx = widget.navegador.currentContext;
    if (ctx == null) return;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: EducareCores.fundo,
      builder: (_) => PainelDev(navegador: widget.navegador),
    );
  }
}

/// O painel: controle (simular botões), trilha (pular passos) e ir para qualquer tela.
class PainelDev extends StatelessWidget {
  final GlobalKey<NavigatorState> navegador;
  const PainelDev({super.key, required this.navegador});

  @override
  Widget build(BuildContext context) {
    final controle = context.watch<ControleEducare>();
    final trilha = context.watch<TrilhaVogais>();
    final titulo = GoogleFonts.nunito(
      fontSize: 18,
      fontWeight: FontWeight.w900,
      color: EducareCores.azulEscuro,
    );

    void irPara(String rota) {
      Navigator.of(context).pop();
      navegador.currentState?.pushNamed(rota);
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Center(child: Text('🐞 Modo dev (só para testes)', style: titulo)),
          const SizedBox(height: 16),

          // ---------- Controle ----------
          Text('Controle', style: titulo),
          Row(
            children: [
              Icon(
                controle.conectado
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled,
                color: controle.conectado
                    ? EducareCores.bom
                    : EducareCores.ruim,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controle.conectado
                      ? 'Conectado: ${controle.nomeControle ?? 'controle'}'
                      : 'Sem controle (use o simulador abaixo)',
                ),
              ),
              if (controle.conectado)
                TextButton(
                  onPressed: controle.desconectar,
                  child: const Text('Desconectar'),
                )
              else
                TextButton(
                  onPressed: () => irPara(Rotas.conectar),
                  child: const Text('Conectar'),
                ),
            ],
          ),
          const Text('Simular aperto no controle:'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in ['A', 'E', 'I', 'O', 'U', 'CERTO', 'ERRADO'])
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        EducareCores.vogais[b]?.letra ??
                        (b == 'CERTO'
                            ? EducareCores.certo
                            : EducareCores.errado),
                    minimumSize: const Size(52, 44),
                  ),
                  onPressed: () => controle.simularAperto(b),
                  child: Text(
                    b,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(child: Text('Histórico (mais novo em cima):')),
              TextButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copiar'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: controle.historico.join('\n')));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Histórico copiado: cole no WhatsApp')),
                  );
                },
              ),
              TextButton(
                onPressed: controle.limparHistorico,
                child: const Text('Limpar'),
              ),
            ],
          ),
          Container(
            height: 260,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListView(
              children: [
                for (final l in controle.historico)
                  SelectableText(
                    l,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                if (controle.historico.isEmpty)
                  const Text('Nenhuma mensagem ainda.'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ---------- Trilha ----------
          Text('Som', style: titulo),
          const ControlesDeSom(),
          const Divider(height: 24),
          Text('Trilha das Vogais', style: titulo),
          Text(
            'Vogal ${trilha.vogal} · passo ${trilha.passo > 5 ? 'concluída' : trilha.passo} · '
            'acertos no passo 4: ${trilha.acertosPasso4}/${TrilhaVogais.acertosParaAvancar} · '
            'concluídas: ${trilha.concluidas.isEmpty ? '—' : trilha.concluidas.join(' ')}',
          ),
          const SizedBox(height: 8),
          const Text('Começar a vogal:'),
          Wrap(
            spacing: 8,
            children: [
              for (final v in TrilhaVogais.vogais)
                ChoiceChip(
                  label: Text(v),
                  selected: trilha.vogal == v,
                  onSelected: (_) {
                    trilha.iniciarVogal(v);
                    irPara(Rotas.trilha);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Pular para o passo:'),
          Wrap(
            spacing: 8,
            children: [
              for (int p = 1; p <= 5; p++)
                ChoiceChip(
                  label: Text('$p'),
                  selected: trilha.passo == p,
                  onSelected: (_) {
                    trilha.devIrParaPasso(p);
                    irPara(Rotas.trilha);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: trilha.avancar,
                child: const Text('Avançar'),
              ),
              OutlinedButton(
                onPressed: () => trilha.devMostrarResposta('parabens'),
                child: const Text('Mostrar Parabéns'),
              ),
              OutlinedButton(
                onPressed: () => trilha.devMostrarResposta('atencao'),
                child: const Text('Mostrar Atenção'),
              ),
              OutlinedButton(
                onPressed: trilha.devConcluirVogal,
                child: const Text('Concluir vogal'),
              ),
              OutlinedButton(
                onPressed: trilha.devZerar,
                child: const Text('Zerar progresso'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ---------- Telas ----------
          Text('Ir para a tela do Figma', style: titulo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in Rotas.telasFigma.keys)
                ActionChip(label: Text(t), onPressed: () => irPara('/tela/$t')),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => irPara(Rotas.inicio),
                child: const Text('Começo (abertura)'),
              ),
              OutlinedButton(
                onPressed: () => irPara(Rotas.palavras),
                child: const Text('Trilha das palavras'),
              ),
              OutlinedButton(
                onPressed: () => irPara(Rotas.catalogo),
                child: const Text('Catálogo de telas'),
              ),
              OutlinedButton(
                onPressed: () => irPara(Rotas.appAntigo),
                child: const Text('App antigo (abas)'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
