import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/spot_controller.dart';

class AvaliarSpotDialog extends StatefulWidget {
  final int idSpot;
  const AvaliarSpotDialog({super.key, required this.idSpot});

  @override
  State<AvaliarSpotDialog> createState() => _AvaliarSpotDialogState();
}

class _AvaliarSpotDialogState extends State<AvaliarSpotDialog> {
  final _comentarioController = TextEditingController();
  final Map<String, int> _notas = {
    "ambiente": 0,
    "musica": 0,
    "preco": 0,
    "servico": 0,
  };

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  Future<void> _publicar() async {
    if (_notas.values.contains(0)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Dá uma nota a cada critério")));
      return;
    }
    final comentario = _comentarioController.text.trim();
    final erro = await context.read<SpotController>().avaliar(
          widget.idSpot,
          _notas["ambiente"]!,
          _notas["musica"]!,
          _notas["preco"]!,
          _notas["servico"]!,
          comentario.isEmpty ? null : comentario,
        );
    if (!mounted) return;
    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Avaliação publicada")));
      Navigator.pop(context);
    }
  }

  Widget _linha(String nome, String chave) {
    final nota = _notas[chave]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nome),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                onPressed: () => setState(() => _notas[chave] = i),
                icon: Icon(i <= nota ? Icons.star : Icons.star_border,
                    color: Colors.amber),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Avaliar spot"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _linha("Ambiente", "ambiente"),
            _linha("Música", "musica"),
            _linha("Preço", "preco"),
            _linha("Serviço", "servico"),
            TextField(
              controller: _comentarioController,
              maxLength: 500,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: "Comentário (opcional)"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar")),
        TextButton(onPressed: _publicar, child: const Text("Publicar")),
      ],
    );
  }
}
