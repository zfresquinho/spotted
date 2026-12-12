import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/spot_controller.dart';
import 'package:spotted/utils/tema.dart';

/// Painel dos filtros do mapa (RF04): tipo, zona, preço e classificação.
/// Tipo, zona e preço aceitam várias opções; a classificação é um mínimo, por isso só uma.
class FiltrosWidget extends StatelessWidget {
  const FiltrosWidget({super.key});

  // Título de cada secção, como o "AVALIAÇÃO POR CRITÉRIO" da ficha do spot
  Widget _titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(texto,
          style: const TextStyle(
              color: Tema.textoSecundario, fontSize: 13, letterSpacing: 1)),
    );
  }

  // Chip com as cores da app: rosa quando escolhido, escuro com borda quando não
  Widget _chip(String texto, bool escolhido, VoidCallback aoTocar) {
    return ChoiceChip(
      label: Text(texto),
      selected: escolhido,
      onSelected: (_) => aoTocar(),
      showCheckmark: false,
      selectedColor: Tema.rosa,
      backgroundColor: Tema.campo,
      side: BorderSide(color: escolhido ? Tema.rosa : Tema.borda),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: TextStyle(
          color: escolhido ? Colors.white : Tema.textoSecundario,
          fontWeight: escolhido ? FontWeight.bold : FontWeight.normal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SpotController>();
    final n = c.spotsFiltrados.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text("Filtros",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ),
                if (c.temFiltros)
                  TextButton(
                      onPressed: c.limparFiltros, child: const Text("Limpar")),
              ],
            ),
            _titulo("TIPO"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in c.tipo)
                  _chip(t, c.filtroTipos.contains(t), () => c.alternarTipo(t)),
              ],
            ),
            _titulo("ZONA"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final z in c.zonas)
                  _chip(z, c.filtroZonas.contains(z), () => c.alternarZona(z)),
              ],
            ),
            _titulo("PREÇO"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in [1, 2, 3, 4])
                  _chip("€" * p, c.filtroPrecos.contains(p),
                      () => c.alternarPreco(p)),
              ],
            ),
            _titulo("CLASSIFICAÇÃO"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in [3.0, 4.0, 4.5])
                  _chip("★ ${m.toString().replaceAll('.0', '')}+",
                      c.filtroMedia == m,
                      () => c.definirMedia(c.filtroMedia == m ? null : m)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(n == 1 ? "Ver 1 spot" : "Ver $n spots"),
            ),
          ],
        ),
      ),
    );
  }
}
