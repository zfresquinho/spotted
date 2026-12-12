import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/bebida_controller.dart';
import 'package:spotted/models/consumo.dart';
import 'package:spotted/utils/tema.dart';

/// RF15: painel para avaliar a bebida acabada de registar.
/// Só abre quando o servidor diz que pode (check-in ativo e bebida na carta).
class AvaliarBebidaDialog extends StatefulWidget {
  final BebidaParaAvaliar bebida;
  const AvaliarBebidaDialog({super.key, required this.bebida});

  @override
  State<AvaliarBebidaDialog> createState() => _AvaliarBebidaDialogState();
}

class _AvaliarBebidaDialogState extends State<AvaliarBebidaDialog> {
  final _comentarioController = TextEditingController();
  int _nota = 0; // 0 = ainda sem nota
  String? _aviso; // erro mostrado dentro do painel

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  Future<void> _avaliar() async {
    if (_nota == 0) {
      setState(() => _aviso = "Escolhe de 1 a 5 estrelas");
      return;
    }
    final comentario = _comentarioController.text.trim();
    final erro = await context.read<NoiteController>().avaliarBebida(
        widget.bebida, _nota, comentario.isEmpty ? null : comentario);
    if (!mounted) return;
    if (erro != null) {
      setState(() => _aviso = erro);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Obrigado pela avaliação!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Estás no ${widget.bebida.spot}",
                style: const TextStyle(color: Tema.textoSecundario)),
            const SizedBox(height: 4),
            Text("Avalia: ${widget.bebida.bebida}",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 36,
                    onPressed: () => setState(() => _nota = i),
                    icon: Icon(i <= _nota ? Icons.star : Icons.star_border,
                        color: Colors.amber),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _comentarioController,
              maxLength: 300, // o servidor aceita até 300
              maxLines: 2,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration:
                  const InputDecoration(labelText: "Comentário (opcional)"),
            ),
            if (_aviso != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_aviso!, style: const TextStyle(color: Tema.rosa)),
              ),
            ElevatedButton(onPressed: _avaliar, child: const Text("Avaliar")),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Agora não")),
          ],
        ),
      ),
    );
  }
}
