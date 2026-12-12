import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:spotted/controllers/auth_controller.dart';
import 'package:spotted/controllers/checkin_controller.dart';
import 'package:spotted/controllers/utilizador_controller.dart';
import 'package:spotted/views/screens/home_screen.dart';

import 'controllers/spot_controller.dart';
import 'utils/tema.dart';
import 'package:spotted/views/screens/login_screen.dart';
import 'controllers/bebida_controller.dart';
import 'controllers/preferencias_controller.dart';

Future<void> main() async {
  // Precisamos disto para usar o SharedPreferences antes do runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final preferencias = PreferenciasController();
  await preferencias.carregar();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: preferencias),
        ChangeNotifierProvider(create: (_) => SpotController()),
        ChangeNotifierProvider(
            create: (_) => AuthController()..carregarsessao()),
        ChangeNotifierProvider(create: (_) => NoiteController()),
        ChangeNotifierProvider(create: (_) => CheckinController()),
        ChangeNotifierProvider(create: (_) => UtilizadorController()),
        // TODO: AuthController, NoiteController, ChatController…
      ],
      child: const SpottedApp(),
    ),
  );
}

class SpottedApp extends StatelessWidget {
  const SpottedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spotted',
      debugShowCheckedModeBanner: false,

      theme: Tema.escuro, // modo escuro por omissão (uso noturno)
      // App em português de Portugal: o calendário, os botões "Cancelar"/"OK"
      // e os textos do Material deixam de aparecer em inglês.
      locale: const Locale('pt', 'PT'),
      supportedLocales: const [Locale('pt', 'PT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Consumer<AuthController>(builder: (_, auth, __) {
        if (auth.aVerificarSessao) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return auth.estaLigado ? const HomeScreen() : const LoginScreen();
      }),
    );
  }
}
