import 'package:flutter/material.dart';
import 'package:spotted/utils/tema.dart';

class BotaoGps extends StatelessWidget {
  const BotaoGps({required this.onPressed, this.aCarregar = false, super.key});
  final VoidCallback? onPressed;
  final bool aCarregar;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: aCarregar ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: Tema.rosa, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      icon: aCarregar
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.my_location, color: Tema.rosa),
      label: Text(aCarregar ? "A procurar..." : "Sem QR? Check-in por GPS"),
    );
  }
}
