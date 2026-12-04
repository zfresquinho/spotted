import 'package:flutter/material.dart';
import 'package:spotted/models/bebida.dart';
import 'package:spotted/utils/tema.dart';

class SpotCocktailWidget extends StatelessWidget {
  final List<BebidaAvaliada> cocktails;

  const SpotCocktailWidget({super.key, required this.cocktails});

  Widget _linha(BebidaAvaliada b) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
        const Icon(Icons.local_bar, color: Tema.rosa),
        const SizedBox(width: 12),
        Expanded(child: Text(b.nome, style: const TextStyle(fontSize: 16, color: Colors.white))),
        const Icon(Icons.star, color: Colors.amber, size: 18),
        const SizedBox(width: 4),
        Text(b.media?.toStringAsFixed(1) ?? "–", style: const TextStyle(color: Colors.amber)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Tema.superficie,
        border: Border.all(color: Tema.borda),
      ),
      child: Column(
        children: cocktails.map((b) => _linha(b)).toList(),
      ),
    );
  }
}
