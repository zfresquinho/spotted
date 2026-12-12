import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/utilizador_controller.dart';

/// Modal para mudar o email. Abre no "Editar" do cabeçalho do perfil.
class EmailEditarDialog extends StatefulWidget {
  final String emailInicial;
  const EmailEditarDialog({super.key, required this.emailInicial});

  @override
  State<EmailEditarDialog> createState() => _EmailEditarDialogState();
}

class _EmailEditarDialogState extends State<EmailEditarDialog> {
  late final _emailController =
      TextEditingController(text: widget.emailInicial);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final email = _emailController.text.trim();
    // Não mudou: só fecha, não vale a pena ir ao servidor.
    if (email == widget.emailInicial) {
      Navigator.pop(context);
      return;
    }
    if (!email.contains("@") || !email.contains(".")) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Indica um email válido")));
      return;
    }
    final erro = await context.read<UtilizadorController>().alterarEmail(email);
    if (!mounted) return;
    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("EMAIL"),
      content: TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        autofocus: true,
        decoration: const InputDecoration(labelText: "Email"),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar")),
        TextButton(onPressed: _guardar, child: const Text("Guardar")),
      ],
    );
  }
}
