import 'package:flutter/material.dart';
import '../../core/theme/educare_cores.dart';

/// Peças comuns das telas de entrada do professor (Figma 02, 03 e 04), com as medidas do PNG.
/// Coordenadas na moldura do Figma (402 de largura).

/// Sombra leve dos textos sobre o fundo (medida: ~5 % de escurecimento até ~6 px abaixo das letras).
const sombraTextoEntrada = [Shadow(color: Color(0x1A000000), offset: Offset(0, 3), blurRadius: 2.6)];

/// Sombra padrão de cartões e botões do Figma (0 4 4, 25 %).
const sombraCaixaEntrada = [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Cabeçalho azul de duas camadas: azul (#589DBC) na frente e azul claro (#9EC6D8) atrás,
/// cantos 15 e sombra 0 4 4 na camada de trás. Já devolve o [Positioned] (filho direto do FigmaFrame).
class FundoCabecalhoEntrada extends StatelessWidget {
  /// Topo das duas camadas (negativo: os cantos de cima ficam fora da tela).
  final double topo;

  /// Onde acaba a camada azul da frente (y na tela).
  final double fimFrente;

  /// Onde acaba a camada clara de trás (y na tela).
  final double fimTras;

  const FundoCabecalhoEntrada({super.key, required this.topo, required this.fimFrente, this.fimTras = 188});

  @override
  Widget build(BuildContext context) {
    const raio = BorderRadius.all(Radius.circular(15));
    return Positioned(
      left: 0, top: topo, width: 402, height: fimTras - topo,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(color: EducareCores.azulClaro, borderRadius: raio, boxShadow: sombraCaixaEntrada),
            ),
          ),
          Positioned(
            left: 0, top: 0, right: 0, height: fimFrente - topo,
            child: Container(decoration: const BoxDecoration(color: EducareCores.azulPrimario, borderRadius: raio)),
          ),
        ],
      ),
    );
  }
}
