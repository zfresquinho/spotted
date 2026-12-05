import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/spot_controller.dart';
import 'package:spotted/utils/tema.dart';

class AvaliarSpotDialog extends StatefulWidget {
  final int idSpot;
  const AvaliarSpotDialog({super.key, required this.idSpot});

  @override
  State<AvaliarSpotDialog> createState() => _AvaliarSpotDialogState();
}

class _AvaliarSpotDialogState extends State<AvaliarSpotDialog> {
  final _comentarioController = TextEditingController();
  String? _aviso; // erro mostrado dentro do painel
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
      setState(() => _aviso = "Dá uma nota a cada critério");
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
      setState(() => _aviso = erro);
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Avaliar spot",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _linha("Ambiente", "ambiente"),
            _linha("Música", "musica"),
            _linha("Preço", "preco"),
            _linha("Serviço", "servico"),
            const SizedBox(height: 16),
            TextField(
              controller: _comentarioController,
              maxLength: 500,
              maxLines: 3,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration:
                  const InputDecoration(labelText: "Comentário (opcional)"),
            ),
            const SizedBox(height: 16),
            if (_aviso != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_aviso!, style: const TextStyle(color: Tema.rosa)),
              ),
            ElevatedButton(onPressed: _publicar, child: const Text("Publicar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar")),
          ],
        ),
      ),
    );
  }
}
