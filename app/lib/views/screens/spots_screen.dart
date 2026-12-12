import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:spotted/controllers/preferencias_controller.dart';
import 'package:spotted/utils/config.dart';
import 'package:spotted/utils/tema.dart';
import 'package:spotted/views/widgets/filtros_widget.dart';
import 'package:spotted/views/widgets/logo_widget.dart';
import 'package:spotted/views/widgets/em_alta_widget.dart';
import '../../controllers/spot_controller.dart';
import 'package:geolocator/geolocator.dart';
import 'spot_detalhes_screen.dart';

/// Ecrã do mapa: logótipo + barra de pesquisa no topo e os spots no mapa.
class SpotsScreen extends StatefulWidget {
  const SpotsScreen({super.key});

  @override
  State<SpotsScreen> createState() => _SpotsScreenState();
}

class _SpotsScreenState extends State<SpotsScreen> {
  // Distância à borda esquerda/direita: igual no logótipo e na pesquisa,
  // para ficarem alinhados como no design (mapa.png).
  static const double margem = 20;

  final _mapa = MapController();
  LatLng? _eu;
  bool _mapaPronto = false;

  IconData _icone(String tipo) {
    switch (tipo) {
      case 'Discoteca':
        return Icons.nightlife;
      case 'Rooftop':
        return Icons.roofing;
      case 'Bar de cocktails':
        return Icons.local_bar;
      case 'Tasca':
        return Icons.wine_bar;
      case 'Música ao vivo':
        return Icons.music_note;
      default:
        return Icons.sports_bar;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SpotController>().carregar();
      _obterlocalizacao();
    });
  }

  Future<void> _obterlocalizacao() async {
    // Localização desligada no Perfil: não lemos o GPS.
    if (!context.read<PreferenciasController>().localizacao) return;
    bool localizacaoativa;
    LocationPermission permission;

    localizacaoativa = await Geolocator.isLocationServiceEnabled();

    if (!localizacaoativa) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }
    final pos = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    setState(() => _eu = LatLng(pos.latitude, pos.longitude));
    if (_mapaPronto) _mapa.move(_eu!, 15);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SpotController>();
    final localizacao = context.watch<PreferenciasController>().localizacao;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Tema.fundo,
        scrolledUnderElevation:
            0, // não muda de cor quando algo passa por baixo
        toolbarHeight: 72,
        centerTitle: false,
        titleSpacing: margem,
        title: const LogoSpotted(tamanho: 34),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(margem, 0, margem, 12),
            child: TextField(
              onChanged: c.definirPesquisa,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Procurar spot ou zona...',
                prefixIcon:
                    const Icon(Icons.search, color: Tema.textoSecundario),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                // Filtros dentro da pesquisa; a bolinha rosa indica filtro ativo
                suffixIcon: IconButton(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    backgroundColor: Tema.superficie,
                    shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(26))),
                    builder: (_) => const FiltrosWidget(),
                  ),
                  icon: Badge(
                    isLabelVisible: c.temFiltros,
                    backgroundColor: Tema.rosa,
                    smallSize: 8,
                    child: const Icon(Icons.tune, color: Tema.rosa),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => c.carregar(),
        child: Builder(builder: (_) {
          if (c.aCarregar && c.spots.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.erro != null) {
            return ListView(children: [
              Padding(padding: const EdgeInsets.all(24), child: Text(c.erro!)),
            ]);
          }

          return FlutterMap(
            mapController: _mapa,
            options: MapOptions(
              initialCenter: _eu ?? const LatLng(38.7223, -9.1393),
              initialZoom: _eu != null ? 15 : 13,
              onMapReady: () => _mapaPronto = true,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png?key=${Config.cartoKey}',
                subdomains: const ['a', 'b', 'c', 'd'],
                retinaMode: RetinaMode.isHighDensity(context),
                userAgentPackageName: "com.spotted.app",
              ),
              MarkerLayer(
                markers: c.spotsFiltrados.map((s) {
                  return Marker(
                      point: LatLng(s.latitude, s.longitude),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SpotDetalhesScreen(spot: s))),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Tema.rosa,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Tema.rosa.withValues(alpha: 0.6),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Icon(_icone(s.tipo),
                              color: Colors.white, size: 22),
                        ),
                      ));
                }).toList(),
              ),
              if (_eu != null && localizacao)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _eu!,
                      width: 20,
                      height: 20,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  ],
                ),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap · CARTO'),
              ),
            ],
          );
        }),
      ),
      // btn para retornar a loc inicial
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // RF18: "Em alta agora", por cima do botão da localização.
          // A chama é o símbolo de "em alta"; a bolinha diz quantos spots têm gente.
          FloatingActionButton.small(
            heroTag:
                'emAlta', // 2 FABs no mesmo ecrã precisam de tags diferentes
            tooltip: 'Em alta agora',
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              backgroundColor: Tema.superficie,
              shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(26))),
              builder: (_) => const EmAltaWidget(),
            ),
            backgroundColor: Tema.superficie,
            child: Badge(
              isLabelVisible: c.spotsEmAlta.isNotEmpty,
              label: Text('${c.spotsEmAlta.length}'),
              backgroundColor: Tema.rosa,
              child: const Icon(Icons.local_fire_department,
                  color: Colors.orangeAccent),
            ),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'localizacao',
            tooltip: 'Centrar na minha localização',
            onPressed: () {
              if (!localizacao) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        "Ativa a localização no Perfil para usares isto.")));
                return;
              }
              if (_eu != null) {
                _mapa.move(_eu!, 15);
              } else {
                _obterlocalizacao();
              }
            },
            backgroundColor: Tema.superficie,
            child: const Icon(Icons.my_location, color: Tema.rosa),
          ),
        ],
      ),
    );
  }
}
