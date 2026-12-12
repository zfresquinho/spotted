import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/spot_controller.dart';
import 'package:spotted/utils/tema.dart';
import 'package:spotted/views/screens/spot_detalhes_screen.dart';

/// RF18: painel "Em alta agora" — spots com gente com check-in ativo,
/// do mais cheio para o menos cheio. Tocar num spot abre a ficha.
class EmAltaWidget extends StatefulWidget {
  const EmAltaWidget({super.key});

  @override
  State<EmAltaWidget> createState() => _EmAltaWidgetState();
}

class _EmAltaWidgetState extends State<EmAltaWidget> {
  @override
  void initState() {
    super.initState();
    // Recarrega ao abrir: o número de pessoas muda ao longo da noite.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<SpotController>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SpotController>();
    final emAlta = c.spotsEmAlta;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔥 Em alta agora",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text("Spots com mais gente com check-in neste momento.",
                style: TextStyle(color: Tema.textoSecundario)),
            const SizedBox(height: 16),
            if (c.aCarregar && emAlta.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (emAlta.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                      "Ainda não há ninguém com check-in.\nSê o primeiro!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Tema.textoSecundario)),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (var i = 0; i < emAlta.length; i++)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        // posição no ranking: 1.º, 2.º, …
                        leading: CircleAvatar(
                          backgroundColor: i == 0 ? Tema.rosa : Tema.campo,
                          child: Text("${i + 1}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                        title: Text(emAlta[i].nome,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${emAlta[i].tipo} · ${emAlta[i].zona}"),
                        trailing: Text("● ${emAlta[i].pessoasAgora} aqui",
                            style: const TextStyle(color: Tema.rosa)),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      SpotDetalhesScreen(spot: emAlta[i])));
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
