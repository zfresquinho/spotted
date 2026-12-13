# Spotted — app Flutter

O repositório tem o código Dart (`lib/`), os testes (`test/`) e as pastas `android/` e `ios/`. Para correr:

```bash
cd app
cp .env.example .env      # preencher a CARTO_KEY
flutter pub get
flutter run --dart-define-from-file=.env
```

> Não façam *commit* dos ficheiros que o Flutter gera sozinho a cada compilação: `GeneratedPluginRegistrant.java/.m`, `ios/Flutter/ephemeral/…/Package.swift` e `flutter_native_integration.env`.

## Configuração (`.env`)

A app lê duas variáveis no arranque, com `--dart-define-from-file=.env`:

| Variável | Para que serve |
|---|---|
| `API_URL` | Endereço da API. Vazio = servidor local (`10.0.2.2` no emulador Android, `localhost` no resto). Online: `https://spotted-htb7.onrender.com/api` |
| `CARTO_KEY` | Chave grátis do mapa CARTO Dark Matter (https://carto.com/basemaps/apikey) |

```bash
cp .env.example .env      # preencher a CARTO_KEY
flutter run --dart-define-from-file=.env
```

O `.env` não vai para o GitHub (está no `.gitignore`). Os valores só são lidos no arranque: depois de os mudar, é preciso parar e voltar a correr a app (o hot restart não chega). No VS Code, a configuração "Spotted" do `.vscode/launch.json` já passa o `--dart-define-from-file=.env`.

## Testes

```bash
flutter test      # 8 testes da estimativa (test/bac_calculador_test.dart) + 1 de widget
```

Os testes da estimativa usam a noite do Anexo B do relatório final, calculada à mão (0,709 g/L à 01:00 e abaixo de 0,5 g/L às 02:23:29).

## APK Android (sem Android Studio)

Cada push para a `dev` ou a `main` que mexa em `app/` compila o APK no GitHub Actions ([`android-apk.yml`](../.github/workflows/android-apk.yml)). Descarrega-se em *Actions → APK Android → Artifacts* (fica 7 dias) e instala-se no telemóvel abrindo o ficheiro (é preciso permitir "instalar apps desta origem"). Precisa do secret `CARTO_KEY` no repositório. Serve só para testes: não publicar o APK, porque leva a chave dos mapas.

## Instalar num iPhone

```bash
flutter run --release -d "<nome do iPhone>" --dart-define-from-file=.env
```

Na primeira vez: ativar o Modo de programador no iPhone, escolher a equipa (Team) e um Bundle Identifier único no Xcode (`ios/Runner.xcworkspace` → Signing & Capabilities) e confiar no programador em Definições → Geral → VPN e gestão de dispositivos. Com uma conta Apple gratuita, a app deixa de abrir ao fim de 7 dias.

## Ligar a um servidor local num telemóvel Android

O Android bloqueia `http://` por omissão. Em `android/app/src/main/AndroidManifest.xml`, acrescentar à tag `<application>` `android:usesCleartextTraffic="true"` e, antes dela, `<uses-permission android:name="android.permission.INTERNET"/>`. Com a API no Render (`https://`) isto não é preciso.

## Ícone da app

Os originais estão em `assets/icon/` (`icon.png` com 1024 × 1024 px e `icon-foreground.png` para o ícone adaptativo do Android). Para voltar a gerar os ícones das duas plataformas:

```bash
/opt/homebrew/share/flutter/bin/dart run flutter_launcher_icons
```

Usar o `dart` do Flutter (o do Homebrew não encontra o SDK). A ferramenta muda por engano uma linha do `ios/Runner.xcodeproj/project.pbxproj` (`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`): reverter essa alteração antes do commit.

## Arquitetura (MVC)

```
lib/
├── main.dart            # arranque e providers
├── models/              # classes de dados (Spot, Utilizador, Checkin…) + fromJson
├── services/            # chamadas à API REST (http) e ao dispositivo (GPS, câmara)
├── controllers/         # estado da app (ChangeNotifier + provider)
├── views/
│   ├── screens/         # um ficheiro por ecrã
│   └── widgets/         # componentes reutilizáveis
└── utils/               # tema, configuração, cálculo da estimativa (BACCalculador)
```

Regra: as views nunca chamam a API diretamente; passam sempre por um controller.



Imagens: as fotos dos spots e das bebidas estão em `assets/images/`, com os autores e as licenças em [`CREDITOS_FOTOS.md`](assets/images/CREDITOS_FOTOS.md).
