import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/utilizador_controller.dart';
import 'package:spotted/views/widgets/perfil_cabecalho_widget.dart';
import 'package:spotted/views/widgets/perfil_dados_widget.dart';
import 'package:spotted/views/widgets/perfil_linha_widget.dart';
import 'package:spotted/views/widgets/perfil_seccao_widget.dart';
import 'package:spotted/utils/tema.dart';
import 'package:spotted/views/widgets/logo_widget.dart';
import 'package:spotted/controllers/auth_controller.dart';
import 'package:spotted/controllers/preferencias_controller.dart';
import 'package:spotted/views/widgets/perfil_editar_dialog.dart';
import 'package:spotted/views/widgets/email_editar_dialog.dart';
import 'package:spotted/views/widgets/historico_dialogs.dart';
import 'package:spotted/models/historico.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UtilizadorController>().carregar();
    });
  }

  Future<void> _eliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Eliminar conta"),
        content: const Text(
            "Todos os teus dados (check-ins, avaliações, noites) vão ser apagados. Esta ação não pode ser desfeita."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancelar")),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child:
                  const Text("Eliminar", style: TextStyle(color: Tema.rosa))),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    final ok = await context.read<UtilizadorController>().eliminarConta();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Não foi possível eliminar a conta")));
      return;
    }
    context.read<AuthController>().sair();
  }

  Future<void> _exportar() async {
    final texto = await context.read<UtilizadorController>().exportarDados();
    if (!mounted) return;
    if (texto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Não foi possível exportar os dados")));
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Os teus dados"),
        content: SingleChildScrollView(child: SelectableText(texto)),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: texto)),
            child: const Text("Copiar"),
          ),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fechar")),
        ],
      ),
    );
  }

  void _abrirDialogo() {
    final u = context.read<UtilizadorController>().utilizador;
    showDialog(
        context: context,
        builder: ((context) => PerfilEditarDialog(
              pesoInicial: u?.pesokg, // pode ser null
              sexoInicial: u?.sexo,
            )));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UtilizadorController>();
    if (c.aCarregar) {
      return const Center(child: CircularProgressIndicator());
    }
    if (c.erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(c.erro!),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => context.read<AuthController>().sair(),
              icon: const Icon(Icons.logout, color: Tema.rosa),
              label: const Text("Terminar sessão",
                  style:
                      TextStyle(color: Tema.rosa, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
    if (c.utilizador == null) {
      return const SizedBox.shrink();
    }
    final u = c.utilizador!;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Título como no Figma: "Perfil" à esquerda, logótipo à direita.
          const Padding(
            padding: EdgeInsets.only(top: 8, bottom: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    "Perfil",
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5),
                  ),
                ),
                LogoSpotted(tamanho: 24),
              ],
            ),
          ),
          PerfilCabecalhoWidget(
              nome: u.nome,
              email: u.email,
              onEditar: () => showDialog(
                  context: context,
                  builder: (_) => EmailEditarDialog(emailInicial: u.email))),
          const SizedBox(height: 24),
          PerfilDadosWidget(
              dataNascimento: u.dataNascimento,
              pesoKg: u.pesokg,
              sexo: u.sexo,
              onAdicionar: _abrirDialogo),
          const SizedBox(height: 24),
          PerfilSeccaoWidget(
            titulo: "AS TUAS NOITES",
            filhos: [
              PerfilLinhaWidget(
                  icone: Icons.history,
                  titulo: "Histórico de noites",
                  // as listas vêm ordenadas da mais recente: a primeira é a última
                  subtitulo: c.noites.isEmpty
                      ? "Ainda sem noites"
                      : "Última: ${dataCurta(c.noites.first.iniciadaEm)} · ${c.noites.first.nBebidas} bebidas",
                  valor: "${c.noites.length} noites",
                  onTap: () => showDialog(
                      context: context,
                      builder: (_) => NoitesDialog(noites: c.noites))),
              const Divider(height: 1),
              PerfilLinhaWidget(
                  icone: Icons.place_outlined,
                  titulo: "Spots visitados",
                  subtitulo: c.spotsVisitados.isEmpty
                      ? "Ainda sem check-ins"
                      : "Mais recente: ${c.spotsVisitados.first.nome}",
                  valor: "${c.spotsVisitados.length} spots",
                  onTap: () => showDialog(
                      context: context,
                      builder: (_) =>
                          SpotsVisitadosDialog(spots: c.spotsVisitados))),
            ],
          ),
          const SizedBox(height: 24),
          PerfilSeccaoWidget(
            titulo: "PRIVACIDADE E DADOS",
            filhos: [
              SwitchListTile(
                secondary: const Icon(Icons.place_outlined,
                    color: Tema.textoSecundario),
                title: const Text("Permitir localização"),
                subtitle: const Text("Só ao usar a app"),
                value: context.watch<PreferenciasController>().localizacao,
                activeThumbColor: Tema.rosa,
                onChanged: (novo) => context
                    .read<PreferenciasController>()
                    .definirLocalizacao(novo),
              ),
              PerfilLinhaWidget(
                  icone: Icons.lock_outline,
                  titulo:
                      "Os teus dados de consumo são privados. Só tu os podes ver.",
                  mostrarSeta: false),
              Divider(height: 1),
              PerfilLinhaWidget(
                  icone: Icons.download_outlined,
                  titulo: "Exportar os meus dados",
                  onTap: _exportar),
              const Divider(height: 1, color: Tema.borda),
              PerfilLinhaWidget(
                icone: Icons.delete_outline,
                titulo: "Eliminar conta",
                cor: Tema.rosa,
                onTap: _eliminar,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, // botão com a largura toda
            height: 56,
            child: TextButton.icon(
              onPressed: () => context.read<AuthController>().sair(),
              icon: const Icon(Icons.logout, color: Tema.rosa),
              label: const Text(
                "Terminar sessão",
                style: TextStyle(
                    color: Tema.rosa,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Tema.superficie,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
