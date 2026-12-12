# Spotted — app Flutter

O repositório guarda só o código Dart (`lib/`) e o `pubspec.yaml`. As pastas de cada plataforma (`android/`, `ios/`…) geram-se **uma vez**, em cada computador:

```bash
cd app
flutter create . --project-name spotted --org pt.iade.spotted --platforms android,ios
flutter pub get
flutter run
```

> O `flutter create .` não substitui o `lib/main.dart` que já existe, só acrescenta o que falta. Depois de gerar `android/` e `ios/`, façam *commit* dessas pastas (o `.gitignore` já exclui o que é temporário), para todos terem a mesma configuração.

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

## Instalar num iPhone

```bash
flutter run --release -d "<nome do iPhone>" --dart-define-from-file=.env
```

Na primeira vez: ativar o Modo de programador no iPhone, escolher a equipa (Team) e um Bundle Identifier único no Xcode (`ios/Runner.xcworkspace` → Signing & Capabilities) e confiar no programador em Definições → Geral → VPN e gestão de dispositivos. Com uma conta Apple gratuita, a app deixa de abrir ao fim de 7 dias.

## Ligar a um servidor local num telemóvel Android

O Android bloqueia `http://` por omissão. Em `android/app/src/main/AndroidManifest.xml`, acrescentar à tag `<application>` `android:usesCleartextTraffic="true"` e, antes dela, `<uses-permission android:name="android.permission.INTERNET"/>`. Com a API no Render (`https://`) isto não é preciso.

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
└── utils/               # tema, configuração, cálculo da estimativa (BacCalculator)
```

Regra: as views nunca chamam a API diretamente; passam sempre por um controller.



Imagens: as fotos dos spots e das bebidas estão em `assets/images/`, com os autores e as licenças em [`CREDITOS_FOTOS.md`](assets/images/CREDITOS_FOTOS.md).
