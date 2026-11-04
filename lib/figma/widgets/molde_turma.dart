import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';

/// Peças das telas da turma (Figma 05 e 06), com as medidas do PNG.
/// Coordenadas na moldura do Figma (402 de largura).

/// Sombra típica do Figma: 0 4 4, preto 25%.
const sombraTurma = [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 4))];

/// Sombra de texto medida no PNG: preto com [alfa] (0–255), 4 para baixo.
/// No Figma os textos têm sombra bem fraca (alfa medido entre 0x0C e 0x19).
List<Shadow> sombraTextoTurma(int alfa, {double desfoque = 2}) =>
    [Shadow(color: Color.fromARGB(alfa, 0, 0, 0), blurRadius: desfoque, offset: const Offset(0, 4))];

/// Cabeçalho azul "Turma 1": camada azul na frente, faixa clara atrás, cantos de baixo 15, sombra 0 4 4.
/// As alturas mudam um pouco entre as telas do Figma (05: 170,4 / 184; 06: 171,8 / 183,1).
class CabecalhoTurma extends StatelessWidget {
  final String titulo;
  final double alturaFrente; // fim da camada azul
  final double alturaTras; // fim da faixa clara

  const CabecalhoTurma({super.key, required this.titulo, required this.alturaFrente, required this.alturaTras});

  @override
  Widget build(BuildContext context) {
    const raio = BorderRadius.vertical(bottom: Radius.circular(15));
    return SizedBox(
      width: 402,
      height: alturaTras,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0, top: 0, width: 402, height: alturaTras,
            child: const DecoratedBox(
                decoration: BoxDecoration(color: EducareCores.azulClaro, borderRadius: raio, boxShadow: sombraTurma)),
          ),
          Positioned(
            left: 0, top: 0, width: 402, height: alturaFrente,
            child: const DecoratedBox(decoration: BoxDecoration(color: EducareCores.azulPrimario, borderRadius: raio)),
          ),
          // "Turma 1": Nunito 900, maiúscula 19,8 → fonte 28; linha de base em y 112
          Positioned(
            left: 20.8, top: 83.7,
            child: Text(titulo,
                style: GoogleFonts.nunito(
                    fontSize: 28, fontWeight: FontWeight.w900, color: EducareCores.branco,
                    shadows: sombraTextoTurma(0x10))),
          ),
        ],
      ),
    );
  }
}

/// Barra de progresso arredondada: trilho + preenchimento ([fracao] de 0 a 1).
class BarraTurma extends StatelessWidget {
  final double largura;
  final double altura;
  final double fracao;
  final Color corTrilho;
  final Color corBarra;

  const BarraTurma({
    super.key,
    required this.largura,
    required this.altura,
    required this.fracao,
    required this.corTrilho,
    required this.corBarra,
  });

  @override
  Widget build(BuildContext context) {
    final raio = BorderRadius.circular(altura / 2);
    return SizedBox(
      width: largura,
      height: altura,
      child: Stack(
        children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: corTrilho, borderRadius: raio))),
          Positioned(
            left: 0, top: 0, bottom: 0, width: largura * fracao.clamp(0.0, 1.0),
            child: DecoratedBox(decoration: BoxDecoration(color: corBarra, borderRadius: raio)),
          ),
        ],
      ),
    );
  }
}
