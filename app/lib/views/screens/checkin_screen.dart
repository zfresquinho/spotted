import 'package:spotted/views/widgets/cabecalho_ecra_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/checkin_controller.dart';
import 'package:spotted/controllers/preferencias_controller.dart';
import 'package:spotted/models/spot.dart';
import 'package:spotted/utils/tema.dart';
import 'package:spotted/views/widgets/scanner_qr_widget.dart';
import 'package:spotted/views/widgets/botao_gps_widget.dart';
import 'package:spotted/controllers/spot_controller.dart';

class CheckinScreen extends StatelessWidget {
  const CheckinScreen({super.key});

  /// Igual ao RAIO_GPS do servidor: mais longe do que isto o check-in é recusado.
  static const double raioGps = 100;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CheckinController>();

    return SafeArea(
        child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CabecalhoEcra(
            titulo: "Check-in",
            subtitulo:
                "Aponta a câmara para o código QR que está no balcão do spot.",
          ),
          Expanded(
            child: Center(
              child:
                  ScannerQr(onCodigo: (codigo) => c.iniciarCheckinQr(codigo)),
            ),
          ),
          const SizedBox(height: 16),
          if (c.mensagem != null) _aviso(c.mensagem!, sucesso: true),
          if (c.erro != null) _aviso(c.erro!, sucesso: false),
          const SizedBox(height: 16),
          _separador(),
          const SizedBox(height: 16),
          BotaoGps(
              onPressed: () => _escolherSpot(context), aCarregar: c.aCarregar),
        ],
      ),
    ));
  }

  /// Caixa colorida com o resultado do check-in (verde = correu bem, vermelho = erro).
  Widget _aviso(String texto, {required bool sucesso}) {
    final cor = sucesso ? Colors.greenAccent : Colors.redAccent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(sucesso ? Icons.check_circle : Icons.error_outline, color: cor),
          const SizedBox(width: 12),
          Expanded(child: Text(texto, style: TextStyle(color: cor))),
        ],
      ),
    );
  }

  /// Linha "──── ou ────" entre o QR e o GPS.
  Widget _separador() {
    return const Row(
      children: [
        Expanded(child: Divider(color: Tema.borda)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text("ou", style: TextStyle(color: Tema.textoSecundario)),
        ),
        Expanded(child: Divider(color: Tema.borda)),
      ],
    );
  }

  /// "80 m" ou "1,2 km"
  String _distancia(double metros) => metros < 1000
      ? '${metros.round()} m'
      : '${(metros / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

  Future<void> _escolherSpot(BuildContext context) async {
    if (!context.read<PreferenciasController>().localizacao) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              "A localização está desligada no Perfil. Usa o QR ou ativa-a.")));
      return;
    }
    final c = context.read<CheckinController>();
    final perto = await c.spotsMaisPerto(context.read<SpotController>().spots);
    // Sem localização (o erro já aparece no ecrã) ou ecrã fechado entretanto.
    if (perto.isEmpty || !context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // deixa o painel passar de metade do ecrã
      showDragHandle: true,
      backgroundColor: Tema.superficie,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (painel) => SafeArea(
        child: SingleChildScrollView(
          // se mesmo assim não couber (ecrã pequeno), dá para fazer scroll
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Spots perto de ti",
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    "Só dá para fazer check-in a menos de ${raioGps.round()} m.",
                    style: const TextStyle(color: Tema.textoSecundario)),
                const SizedBox(height: 16),
                for (final p in perto)
                  _cartaoSpot(p.spot, p.metros, () {
                    // Fecha só o painel (com o context dele): dois toques
                    // rápidos não podem fechar também o ecrã por baixo.
                    if (c.aCarregar) return;
                    Navigator.pop(painel);
                    c.iniciarCheckin(p.spot.id);
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Um spot da lista: foto do tipo, nome, tipo · zona e a distância.
  /// A distância fica verde se estiver dentro do raio do check-in.
  Widget _cartaoSpot(Spot s, double metros, VoidCallback aoTocar) {
    final dentro = metros <= raioGps;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Tema.campo,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(s.foto,
                      width: 56, height: 56, fit: BoxFit.cover),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text("${s.tipo} · ${s.zona}",
                          style: const TextStyle(
                              color: Tema.textoSecundario, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: dentro
                        ? Colors.greenAccent.withValues(alpha: 0.15)
                        : Tema.borda,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_distancia(metros),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: dentro
                              ? Colors.greenAccent
                              : Tema.textoSecundario)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
