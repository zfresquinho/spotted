import 'package:flutter/material.dart';
import 'package:spotted/models/historico.dart';
import 'package:spotted/utils/tema.dart';

/// Diálogo "Histórico de noites": uma linha por noite, da mais recente.
class NoitesDialog extends StatelessWidget {
  final List<NoiteResumo> noites;
  const NoitesDialog({super.key, required this.noites});

  String _hm(DateTime h) =>
      "${h.hour.toString().padLeft(2, "0")}:${h.minute.toString().padLeft(2, "0")}";

  @override
  Widget build(BuildContext context) {
    return _ListaDialog(
      titulo: "HISTÓRICO DE NOITES",
      vazio: "Ainda não tens noites registadas.",
      linhas: [
        for (final n in noites)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.nightlight_round, color: Tema.rosa),
            title: Text(dataCurta(n.iniciadaEm),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(n.terminadaEm == null
                ? "Desde as ${_hm(n.iniciadaEm)} · a decorrer"
                : "${_hm(n.iniciadaEm)} – ${_hm(n.terminadaEm!)}"),
            trailing: Text(
                "${n.nBebidas} ${n.nBebidas == 1 ? 'bebida' : 'bebidas'}",
                style: const TextStyle(color: Tema.textoSecundario)),
          ),
      ],
    );
  }
}

/// Diálogo "Spots visitados": uma linha por spot, do mais recente.
class SpotsVisitadosDialog extends StatelessWidget {
  final List<SpotVisitado> spots;
  const SpotsVisitadosDialog({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return _ListaDialog(
      titulo: "SPOTS VISITADOS",
      vazio: "Ainda não fizeste check-in em nenhum spot.",
      linhas: [
        for (final s in spots)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place, color: Tema.rosa),
            title: Text(s.nome,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${s.zona} · última: ${dataCurta(s.ultimaVisita)}"),
            trailing: Text("${s.visitas}x",
                style: const TextStyle(color: Tema.textoSecundario)),
          ),
      ],
    );
  }
}

/// Base comum aos dois: título, lista com scroll (ou texto se vazia) e "Fechar".
class _ListaDialog extends StatelessWidget {
  final String titulo;
  final String vazio;
  final List<Widget> linhas;

  const _ListaDialog(
      {required this.titulo, required this.vazio, required this.linhas});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(titulo),
      content: SizedBox(
        // O AlertDialog não deixa uma ListView medir a largura sozinha.
        width: double.maxFinite,
        child: linhas.isEmpty
            ? Text(vazio)
            : ListView(shrinkWrap: true, children: linhas),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fechar")),
      ],
    );
  }
}
