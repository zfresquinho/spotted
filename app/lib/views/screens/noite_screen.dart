import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/views/widgets/bebida_botton_widget.dart';
import 'package:spotted/views/widgets/grafico_noite_widget.dart';

import '../../controllers/bebida_controller.dart';
import '../../utils/tema.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';

class NoiteScreen extends StatefulWidget {
  const NoiteScreen({super.key});

  @override
  State<NoiteScreen> createState() => _NoiteScreenState();
}

class _NoiteScreenState extends State<NoiteScreen> {
  Timer? _relogio;
  @override
  void initState() {
    super.initState();

    _relogio =
        Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoiteController>().carregar();
    });
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NoiteController>();
    final calc = c.calculador;
    final taxa = calc?.taxaEm(DateTime.now()) ?? 0.0;
    final hora = calc?.horaAbaixoDe(0.5);

    String? textoHora;
    if (hora != null) {
      final hoje = DateTime.now();
      final mesmoDia = hora.year == hoje.year &&
          hora.month == hoje.month &&
          hora.day == hoje.day;
      final hm =
          "${hora.hour.toString().padLeft(2, "0")}:${hora.minute.toString().padLeft(2, "0")}";
      textoHora = mesmoDia ? hm : "${hora.day}/${hora.month} às $hm";
    }
    final acimaDoLimite = taxa >= 0.5;
    final desde = calc?.consumos.firstOrNull?.consumidoEm;

    return SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
      Row(
        children: [
          const Expanded(
            child: Text("A minha noite",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          ),
          if (desde != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Tema.superficie,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text("desde ${_hm(desde)}",
                  style: const TextStyle(color: Tema.textoSecundario)),
            ),
        ],
      ),
      const SizedBox(height: 20),
      if (c.aCarregar) const LinearProgressIndicator(),
      if (c.erro != null)
        Text(c.erro!, style: const TextStyle(color: Tema.seguranca)),

      // Cartão da taxa + gráfico: aparece sempre, mesmo sem bebidas.
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Tema.superficie,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Tema.borda),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Taxa estimada agora",
                          style: TextStyle(color: Tema.textoSecundario)),
                      Text.rich(
                          TextSpan(children: [
                            TextSpan(
                                text: taxa
                                    .toStringAsFixed(2)
                                    .replaceAll('.', ','),
                                style: const TextStyle(
                                    fontSize: 44, fontWeight: FontWeight.bold)),
                            const TextSpan(
                                text: " g/L",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ]),
                          style: TextStyle(
                              color: acimaDoLimite
                                  ? Tema.seguranca
                                  : Colors.white)),
                    ],
                  ),
                ),
                if (textoHora != null && hora!.isAfter(DateTime.now()))
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Abaixo de 0,5 g/L às",
                          style: TextStyle(
                              color: Tema.textoSecundario, fontSize: 13)),
                      Text("≈ $textoHora",
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      const Text("Não indica condução segura",
                          style: TextStyle(
                              color: Tema.textoSecundario, fontSize: 11)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (calc != null && calc.consumos.isNotEmpty && taxa > 0)
              GraficoNoiteWidget(
                  pontos: calc.serie(), t0: calc.consumos.first.consumidoEm)
            else
              GraficoNoiteWidget.vazio(),
            if (calc == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                    "Indica o peso e o sexo no perfil para veres a estimativa.",
                    style: TextStyle(color: Tema.textoSecundario)),
              ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const Text("ADICIONAR BEBIDA",
          style: TextStyle(color: Tema.textoSecundario, letterSpacing: 1.2)),
      const SizedBox(height: 12),
      const BotoesBebida(),

      // RF11: a partir de 0,5 g/L, aviso + atalho para transporte.
      if (acimaDoLimite) ...[
        Container(
          margin: const EdgeInsets.only(top: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Tema.seguranca.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Tema.seguranca.withValues(alpha: 0.4)),
          ),
          child: const Text.rich(TextSpan(children: [
            TextSpan(
                text: "Não conduzas esta noite. ",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Tema.seguranca)),
            TextSpan(
                text:
                    "Isto é apenas uma estimativa e não substitui um teste de alcoolemia."),
          ])),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _pedirTransporte(context),
          style: OutlinedButton.styleFrom(
            backgroundColor: Tema.superficie,
            foregroundColor: Tema.rosa,
            minimumSize: const Size.fromHeight(64),
            side: const BorderSide(color: Tema.rosa, width: 1.5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.local_taxi_outlined),
          label: const Text("Pedir transporte para casa"),
        ),
      ],
    ]));
  }

  String _hm(DateTime h) =>
      "${h.hour.toString().padLeft(2, "0")}:${h.minute.toString().padLeft(2, "0")}";

  /// Abre a Uber (app se estiver instalada, senão o site) com a recolha
  /// na localização atual. O destino escolhe-se lá.
  Future<void> _pedirTransporte(BuildContext context) async {
    final uber =
        Uri.parse('https://m.uber.com/ul/?action=setPickup&pickup=my_location');
    final abriu = await launchUrl(uber, mode: LaunchMode.externalApplication);
    if (!abriu && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Não foi possível abrir a app de transporte.")));
    }
  }
}
