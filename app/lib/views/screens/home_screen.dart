import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/checkin_controller.dart';
import 'package:spotted/views/screens/checkin_screen.dart';
import 'package:spotted/views/screens/noite_screen.dart';
import 'package:spotted/views/screens/perfil_screen.dart';
import '../../utils/tema.dart';
import 'spots_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int indiceAtual = 0;

  final paginas = const [
    SpotsScreen(),
    CheckinScreen(),
    NoiteScreen(),
    PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tema.fundo,
      body: paginas[indiceAtual],
      // Barra de baixo como no Figma: linha fina por cima, ícones de contorno,
      // nomes em português e o separador escolhido em rosa.
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Tema.borda)),
        ),
        child: BottomNavigationBar(
          currentIndex: indiceAtual,
          type: BottomNavigationBarType.fixed,
          onTap: (novoindice) {
            // Ao mudar de separador, o aviso do último check-in deixa de fazer sentido.
            if (novoindice != indiceAtual) {
              context.read<CheckinController>().limparAvisos();
            }
            setState(() => indiceAtual = novoindice);
          },
          backgroundColor: Tema.fundo,
          elevation: 0,
          selectedItemColor: Tema.rosa,
          unselectedItemColor: Tema.textoSecundario,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.2),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w500, letterSpacing: 0.2),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.place_outlined),
                activeIcon: Icon(Icons.place),
                label: "Mapa"),
            BottomNavigationBarItem(
                icon: Icon(Icons.qr_code_scanner), label: "Check-in"),
            BottomNavigationBarItem(
                icon: Icon(Icons.access_time),
                activeIcon: Icon(Icons.access_time_filled),
                label: "A minha noite"),
            BottomNavigationBarItem(
                icon: Icon(Icons.account_circle_outlined),
                activeIcon: Icon(Icons.account_circle),
                label: "Perfil"),
          ],
        ),
      ),
    );
  }
}
