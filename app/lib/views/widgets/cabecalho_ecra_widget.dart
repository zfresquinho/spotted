import 'package:flutter/material.dart';
import 'package:spotted/utils/tema.dart';
import 'package:spotted/views/widgets/logo_widget.dart';

/// Cabeçalho igual em todos os ecrãs principais (Check-in, A minha noite,
/// Perfil): título à esquerda, logótipo à direita e um subtítulo opcional.
class CabecalhoEcra extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const CabecalhoEcra({super.key, required this.titulo, this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.1,
                  ),
                ),
              ),
              const LogoSpotted(tamanho: 22),
            ],
          ),
          if (subtitulo != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitulo!,
              style: const TextStyle(
                  color: Tema.textoSecundario, fontSize: 15, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }
}
