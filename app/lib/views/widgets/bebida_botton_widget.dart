import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/bebida_controller.dart';
import '../../models/bebida.dart';
import '../../utils/tema.dart';
import 'avaliar_bebida_dialog.dart';

/// Os botões "Adicionar bebida". Tocar num botão abre um balão por cima
/// dos botões com as bebidas dessa categoria; tocar numa bebida regista-a (RF09).
class BotoesBebida extends StatefulWidget {
  const BotoesBebida({super.key});

  @override
  State<BotoesBebida> createState() => _BotoesBebidaState();
}

class _BotoesBebidaState extends State<BotoesBebida> {
  /// (foto do botão, texto do botão, categorias da BD que o botão mostra)
  static const _opcoes = [
    ('assets/images/bebidas/caneca.jpg', 'Cerveja', ['Cerveja']),
    ('assets/images/bebidas/vinho.jpg', 'Vinho', ['Vinho']),
    (
      'assets/images/bebidas/mojito.jpg',
      'Cocktail',
      ['Cocktail', 'Shot', 'Destilado']
    ),
    ('assets/images/bebidas/agua.jpg', 'Água', ['Sem alcool']),
  ];

  /// Liga o balão (que vive no Overlay, por cima de tudo) à linha de botões,
  /// para ele aparecer sempre colado a ela, mesmo com scroll.
  final _ligacao = LayerLink();
  final _balao = OverlayPortalController();

  /// Qual dos botões está aberto (índice em _opcoes).
  int _aberto = 0;

  void _abrir(int i) {
    setState(() => _aberto = i);
    _balao.show();
  }

  Future<void> _registar(Bebida b) async {
    _balao.hide();
    final avaliar = await context.read<NoiteController>().adicionarBebida(b.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("${b.nome} registada"),
        duration: const Duration(seconds: 1)));
    // RF15: só quando o servidor diz que esta bebida pode ser avaliada.
    if (avaliar != null) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Tema.superficie,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        builder: (_) => AvaliarBebidaDialog(bebida: avaliar),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bebidas = context.watch<NoiteController>().bebidas;
    List<Bebida> daOpcao(int i) =>
        bebidas.where((b) => _opcoes[i].$3.contains(b.categoria)).toList();

    // LayoutBuilder: precisamos da largura da linha para o balão ter a mesma.
    return LayoutBuilder(
      builder: (context, medidas) => CompositedTransformTarget(
        link: _ligacao,
        child: OverlayPortal(
          controller: _balao,
          overlayChildBuilder: (_) => Stack(
            children: [
              // Camada invisível por trás: tocar fora fecha o balão.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _balao.hide,
                ),
              ),
              CompositedTransformFollower(
                link: _ligacao,
                targetAnchor: Alignment.topLeft, // canto de cima dos botões…
                followerAnchor: Alignment.bottomLeft, // …com o fundo do balão
                offset: const Offset(0, -8),
                child: SizedBox(
                  width: medidas.maxWidth,
                  child: _Balao(
                    bebidas: daOpcao(_aberto),
                    indice: _aberto,
                    total: _opcoes.length,
                    aoEscolher: _registar,
                  ),
                ),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _opcoes.length; i++)
                Expanded(
                  child: _Botao(
                    foto: _opcoes[i].$1,
                    rotulo: _opcoes[i].$2,
                    aoTocar: daOpcao(i).isEmpty ? null : () => _abrir(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Botao extends StatelessWidget {
  final String foto;
  final String rotulo;
  final VoidCallback? aoTocar;

  const _Botao({required this.foto, required this.rotulo, this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Tema.superficie,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                CircleAvatar(radius: 22, backgroundImage: AssetImage(foto)),
                const SizedBox(height: 8),
                Text(rotulo,
                    style: const TextStyle(color: Tema.textoSecundario)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O balão com as bebidas: vidro fosco (transparente + desfocado), compacto,
/// e entra a crescer a partir do botão tocado.
class _Balao extends StatelessWidget {
  final List<Bebida> bebidas;
  final int indice; // qual botão foi tocado
  final int total; // quantos botões há
  final void Function(Bebida) aoEscolher;

  const _Balao({
    required this.bebidas,
    required this.indice,
    required this.total,
    required this.aoEscolher,
  });

  static final _vidro = Tema.superficie.withValues(alpha: 0.75);

  @override
  Widget build(BuildContext context) {
    // O balão cresce a partir do botão tocado (Alignment vai de -1 a 1).
    final origem = Alignment((indice + 0.5) / total * 2 - 1, 1);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (_, t, filho) => Opacity(
        opacity: t,
        child: Transform.scale(
            scale: 0.9 + 0.1 * t, alignment: origem, child: filho),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          // Só a altura do conteúdo: sem isto a Column ocupa o ecrã todo
          // e o balão "colado" aos botões ficava lá em cima.
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              // Desfoca o que está por trás do balão (efeito vidro).
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _vidro,
                    borderRadius: BorderRadius.circular(22),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  // Uma só linha; se houver muitas bebidas, desliza para o lado.
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        for (final b in bebidas)
                          _OpcaoBebida(bebida: b, aoTocar: () => aoEscolher(b)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Setinha: uma fatia por botão (como a Row dos botões),
            // e só a fatia do botão tocado tem o triângulo.
            Row(
              children: [
                for (var i = 0; i < total; i++)
                  Expanded(
                    child: i == indice
                        ? Center(
                            child: CustomPaint(
                                size: const Size(16, 8),
                                painter: _Seta(_vidro)))
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma bebida do balão: foto redonda pequena e o nome por baixo.
class _OpcaoBebida extends StatelessWidget {
  final Bebida bebida;
  final VoidCallback aoTocar;

  const _OpcaoBebida({required this.bebida, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SizedBox(
          width: 56,
          child: Column(
            children: [
              CircleAvatar(
                  radius: 22, backgroundImage: AssetImage(bebida.foto)),
              const SizedBox(height: 6),
              Text(bebida.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Triângulo pequeno virado para baixo, da cor do balão.
class _Seta extends CustomPainter {
  final Color cor;
  const _Seta(this.cor);

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(caminho, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(covariant _Seta antiga) => antiga.cor != cor;
}
