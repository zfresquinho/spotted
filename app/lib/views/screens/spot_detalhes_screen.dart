import 'package:flutter/material.dart';
import 'package:spotted/controllers/spot_controller.dart';
import 'package:spotted/models/spot.dart';
import 'package:spotted/views/widgets/spot_cabecalho_widget.dart';
import 'package:spotted/utils/tema.dart';
import 'package:provider/provider.dart';
import 'package:spotted/views/widgets/spot_cocktail_widget.dart';
import 'package:spotted/views/widgets/spot_criterios_widget.dart';
import 'package:spotted/controllers/checkin_controller.dart';
import 'package:spotted/controllers/preferencias_controller.dart';
import 'package:spotted/views/widgets/spot_acoes_widget.dart';
import 'package:spotted/views/widgets/avaliar_spot_dialog.dart';

class SpotDetalhesScreen extends StatefulWidget {
  const SpotDetalhesScreen({super.key, required this.spot});
  final Spot spot;

  @override
  State<SpotDetalhesScreen> createState() => _SpotDetalhesScreenState();
}

class _SpotDetalhesScreenState extends State<SpotDetalhesScreen> {
  late Future<Spot> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = context.read<SpotController>().obterDetalhes(widget.spot.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CheckinController>().carregar();
    });
  }

  /// Check-in por GPS a partir da ficha (o QR faz-se no separador Check-in).
  Future<void> _fazerCheckin(Spot s) async {
    final mensageiro = ScaffoldMessenger.of(context);
    if (!context.read<PreferenciasController>().localizacao) {
      mensageiro.showSnackBar(const SnackBar(
          content: Text(
              "A localização está desligada no Perfil. Usa o QR no separador Check-in ou ativa-a.")));
      return;
    }
    final c = context.read<CheckinController>();
    if (c.aCarregar) return; // já há um check-in a correr: ignora toques repetidos
    await c.iniciarCheckin(s.id);
    if (!mounted) return;
    // Só mostra o que o servidor (ou o GPS) respondeu; nunca um sucesso inventado.
    final texto = c.erro ?? c.mensagem;
    if (texto == null) return;
    mensageiro.showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirAvaliar(Spot s) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Tema.superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => AvaliarSpotDialog(idSpot: s.id),
    );
    if (!mounted) return;
    context.read<CheckinController>().carregar();
    setState(() {
      _futuro = context.read<SpotController>().obterDetalhes(widget.spot.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final checkinCtrl = context.watch<CheckinController>();
    final checkins = checkinCtrl.checkins;
    return FutureBuilder<Spot>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Tema.fundo,
            appBar: AppBar(backgroundColor: Tema.fundo),
            body: const Center(
              child: Text("Não foi possível carregar o spot",
                  style: TextStyle(color: Tema.textoSecundario)),
            ),
          );
        }
        final s = snapshot.data ?? widget.spot;
        final temCheckin = checkins.any((k) => k.idspot == s.id);
        final jaAvaliou =
            checkins.any((k) => k.idspot == s.id && k.avaliado);
        return Scaffold(
            backgroundColor: Tema.fundo,
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                SpotCabecalhoWidget(spot: s),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: Text("AVALIAÇÃO POR CRITÉRIO",
                      style: TextStyle(
                          color: Tema.textoSecundario,
                          fontSize: 13,
                          letterSpacing: 1)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SpotCriteriosWidget(spot: s),
                ),
                if(s.cocktails.isNotEmpty) ...[
                  const Padding(padding: EdgeInsets.fromLTRB(16 , 24, 16, 12),
                  child: Text("MAIS BEM AVALIADOS", style: TextStyle(color: Tema.textoSecundario, fontSize: 13, letterSpacing: 1)),
                  ),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SpotCocktailWidget(cocktails: s.cocktails),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                  child: SpotAcoesWidget(
                    temCheckin: temCheckin,
                    jaAvaliou: jaAvaliou,
                    aCarregar: checkinCtrl.aCarregar,
                    onCheckin: () => _fazerCheckin(s),
                    onAvaliar: () => _abrirAvaliar(s),
                    onChat: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("O chat chega em breve")),
                    ),
                  ),
                ),
              ]),
            ));
      },
    );
  }
}
