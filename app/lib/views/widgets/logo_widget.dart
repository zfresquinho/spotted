import 'package:flutter/material.dart';
import 'package:spotted/utils/tema.dart';

/// Logótipo "spotted": "spott" branco + "ed" rosa com um brilho suave.
/// Um só widget para a entrada, o mapa e o perfil ficarem iguais.
class LogoSpotted extends StatelessWidget {
  final double tamanho;
  const LogoSpotted({super.key, this.tamanho = 32});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'spott'),
          TextSpan(
            text: 'ed',
            style: TextStyle(
              color: Tema.rosa,
              // brilho rosa à volta do "ed", como um néon
              shadows: [
                Shadow(
                    color: Tema.rosa.withValues(alpha: 0.6), blurRadius: 18),
              ],
            ),
          ),
        ],
      ),
      style: TextStyle(
        fontSize: tamanho,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        letterSpacing: -tamanho * 0.04, // letras mais juntas, como no Figma
        height: 1,
      ),
    );
  }
}
