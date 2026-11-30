import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/educare_cores.dart';
import '../../core/widgets/figma_frame.dart';
import '../widgets/molde_entrada.dart';

// Cores medidas no PNG que ainda não estão no EducareCores
const _corTexto = Color(
  0xFF193746,
); // rótulos, texto dos campos, "Esqueceu a Senha?"
const _corCampo = Color(
  0xFFE4E4E3,
); // fundo dos campos (o DESIGN_TOKENS diz #D9D9D9; o PNG mostra #E4E4E3)

/// Tela 03 — Login do professor (pedagogia/design/telas_figma/03_login.png, 402 × 874).
/// Lupa dos campos e mascote são recortes do PNG; o resto é desenhado com as medidas do Figma.
class Tela03Login extends StatelessWidget {
  final TextEditingController? controleEmail;
  final TextEditingController? controleSenha;
  final VoidCallback? aoEsqueceuSenha;
  final VoidCallback? aoEntrar;

  const Tela03Login({
    super.key,
    this.controleEmail,
    this.controleSenha,
    this.aoEsqueceuSenha,
    this.aoEntrar,
  });

  @override
  Widget build(BuildContext context) {
    return FigmaFrame(
      fundo: EducareCores.fundo,
      children: [
        // Cabeçalho: azul até 176, faixa clara até 188, cantos 15 (os de cima quase fora da tela)
        const FundoCabecalhoEntrada(topo: -8.8, fimFrente: 176, fimTras: 188),
        // "Seja bem-vindo(a)!": "!" de 90,9 a 113,1 → 30,9; linha de base 112,9
        Positioned(
          left: 64.3,
          top: 81.7,
          child: Text(
            'Seja bem-vindo(a)!',
            style: GoogleFonts.nunito(
              fontSize: 30.9,
              fontWeight: FontWeight.w900,
              color: EducareCores.branco,
              shadows: sombraTextoEntrada,
            ),
          ),
        ),
        // "Faça seu login": maiúscula 20,6 px → 29,3; linha de base 266,1
        Positioned(
          left: 98.1,
          top: 236.5,
          child: Text(
            'Faça seu login',
            style: GoogleFonts.nunito(
              fontSize: 29.3,
              fontWeight: FontWeight.w800,
              color: EducareCores.azulEscuro,
              shadows: sombraTextoEntrada,
            ),
          ),
        ),
        // Campo de e-mail (topo 330) e de senha (topo 408): 78 px entre eles
        ..._campo(
          topo: 330,
          rotulo: 'E-mail',
          esquerdaRotulo: 82.1,
          larguraRotulo: 47,
          dica: 'Seuemail@gmail.com',
          controle: controleEmail,
          senha: false,
        ),
        ..._campo(
          topo: 408,
          rotulo: 'Senha',
          esquerdaRotulo: 82.2,
          larguraRotulo: 45,
          dica: 'Senha',
          controle: controleSenha,
          senha: true,
        ),
        // "Esqueceu a Senha?": maiúscula 9,0 px → 12,8; linha de base 499,0
        Positioned(
          left: 147.9,
          top: 486.1,
          child: GestureDetector(
            onTap: aoEsqueceuSenha,
            child: Text(
              'Esqueceu a Senha?',
              style: GoogleFonts.nunito(
                fontSize: 12.8,
                fontWeight: FontWeight.w700,
                color: _corTexto,
                shadows: sombraTextoEntrada,
              ),
            ),
          ),
        ),
        // Botão ENTRAR: 224 × 60, pílula, sombra 0 4 4
        Positioned(
          left: 94,
          top: 632,
          width: 224,
          height: 60,
          child: GestureDetector(
            onTap: aoEntrar,
            child: Container(
              decoration: BoxDecoration(
                color: EducareCores.azulEscuro,
                borderRadius: BorderRadius.circular(30),
                boxShadow: sombraCaixaEntrada,
              ),
              child: Stack(
                children: [
                  // maiúscula 11,4 px → 16,1; linha de base 667,0 (632 + 35)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 18.7,
                    child: Text(
                      'ENTRAR',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 16.1,
                        fontWeight: FontWeight.w700,
                        color: EducareCores.branco,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Mascote (ink x 151–240, y 764–847, com a sombra no chão)
        Positioned(
          left: 150,
          top: 763,
          width: 91,
          height: 86,
          child: Image.asset(
            'assets/images/figma/t03_mascote.png',
            semanticLabel: 'Mascote do Educare',
          ),
        ),
      ],
    );
  }

  /// Um campo do formulário. Medidas do campo de e-mail (topo 330); o de senha é igual, 78 px abaixo.
  List<Widget> _campo({
    required double topo,
    required String rotulo,
    required double esquerdaRotulo,
    required double larguraRotulo,
    required String dica,
    required TextEditingController? controle,
    required bool senha,
  }) {
    final estiloCampo = GoogleFonts.nunito(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: _corTexto,
    );
    return [
      // Pílula 286 × 56, borda 2 #589DBC, fundo #E4E4E3
      Positioned(
        left: 62,
        top: topo,
        width: 286,
        height: 56,
        child: Container(
          decoration: BoxDecoration(
            color: _corCampo,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: EducareCores.azulPrimario, width: 2),
          ),
        ),
      ),
      // Retângulo da cor do fundo que "corta" a borda atrás do rótulo (x 78, até 8 px abaixo do topo)
      Positioned(
        left: 78,
        top: topo - 5,
        width: larguraRotulo,
        height: 13,
        child: const ColoredBox(color: EducareCores.fundo),
      ),
      // Rótulo: maiúscula 8,5 px → 12; linha de base 4 px acima do topo do campo
      Positioned(
        left: esquerdaRotulo,
        top: topo - 8.1,
        child: Text(
          rotulo,
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _corTexto,
          ),
        ),
      ),
      // Círculo azul 40 × 40 com a lupa (recorte 20 × 20)
      Positioned(
        left: 66,
        top: topo + 8,
        width: 40,
        height: 40,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: EducareCores.azulPrimario,
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        left: 76,
        top: topo + 18,
        width: 20,
        height: 20,
        child: Image.asset('assets/images/figma/t03_icone_lupa.png'),
      ),
      // Texto do campo: maiúscula 9,9 px → 14; linha de base 33 px abaixo do topo do campo
      Positioned(
        left: 114.1,
        top: topo + 18.9,
        width: 220,
        child: TextField(
          controller: controle,
          obscureText: senha,
          keyboardType: senha
              ? TextInputType.visiblePassword
              : TextInputType.emailAddress,
          style: estiloCampo,
          cursorColor: _corTexto,
          // Sem nenhuma borda nem fundo: a borda é desenhada pela própria tela (o tema do app desenharia outra por dentro)
          decoration: InputDecoration(
            isCollapsed: true,
            hintText: dica,
            hintStyle: estiloCampo,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    ];
  }
}
