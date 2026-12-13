import 'package:flutter/material.dart';
import 'package:spotted/utils/tema.dart';

class SpotAcoesWidget extends StatelessWidget {
  final VoidCallback? onCheckin;
  final VoidCallback? onAvaliar;
  final VoidCallback? onChat;
  final bool temCheckin;
  final bool jaAvaliou;
  /// Há um check-in a correr: o botão fica desligado até chegar a resposta.
  final bool aCarregar;

  const SpotAcoesWidget(
      {super.key,
      this.onCheckin,
      this.onAvaliar,
      this.onChat,
      this.temCheckin = false,
      this.jaAvaliou = false,
      this.aCarregar = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: !temCheckin
                    ? (aCarregar ? null : onCheckin)
                    : (jaAvaliou ? null : onAvaliar),
                // Na ficha o check-in é por GPS (o QR é no separador Check-in).
                icon: Icon(temCheckin ? Icons.star : Icons.my_location),
                label: Text(
                    !temCheckin
                        ? (aCarregar ? "A fazer check-in..." : "Check-in por GPS")
                        : (jaAvaliou ? "Já avaliaste" : "Avaliar"),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Tema.rosa,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: onChat,
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Tema.superficie,
                fixedSize: const Size(60, 60),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ],
        ),
        if (!temCheckin) ...[
          const SizedBox(height: 12),
          const Text(
            "O chat e as avaliações verificadas ficam disponíveis após o check-in",
            textAlign: TextAlign.center,
            style: TextStyle(color: Tema.textoSecundario),
          ),
        ],
      ],
    );
  }
}
