# Spotted

**Descobre o spot, junta-te à noite, volta bem a casa.**

App móvel de vida noturna em Lisboa: mapa de *spots* (bares, discotecas, rooftops), check-in por QR Code ou GPS, avaliações verificadas do spot e das bebidas, e contador de bebidas com estimativa de alcoolemia para consumo responsável.

> Projeto Multidisciplinar Mobile — Licenciatura em Engenharia Informática, 2.º ano, 3.º semestre
> IADE — Faculdade de Design, Tecnologia e Comunicação · Universidade Europeia · 2026/2027

---

## 📄 Documentação

| Documento | Entrega | Markdown | PDF |
|---|---|---|---|
| Proposta inicial (v1) | 02/10/2026 | [g09-proposta-v1.md](Documentos/g09-proposta-v1.md) | [g09-proposta-v1.pdf](Documentos/g09-proposta-v1.pdf) |
| Relatório intermédio | 06/11/2026 | [g09-relatorio-intermedio.md](Documentos/g09-relatorio-intermedio.md) | [g09-relatorio-intermedio.pdf](Documentos/g09-relatorio-intermedio.pdf) |
| Relatório final | 11/12/2026 | [g09-relatorio-final.md](Documentos/g09-relatorio-final.md) | [g09-relatorio-final.pdf](Documentos/g09-relatorio-final.pdf) |
| Documentação REST | atualizada a 13/12/2026 | [api.md](Documentos/api.md) · [testes das rotas](postman/RESULTADOS.md) | [api.pdf](Documentos/api.pdf) |
| Vídeo de demonstração (2 min 57 s) | 13/12/2026 | — | [demonstracao.mp4](Spotted/03_Videos/demonstracao.mp4) |
| Poster (A2) | 13/12/2026 | — | [g09-poster-spotted.pdf](Spotted/05_Artefactos/g09-poster-spotted.pdf) |
| Apresentação final (slides) | 13/12/2026 | — | [g09-apresentacao-final.pdf](Spotted/05_Artefactos/g09-apresentacao-final.pdf) |
| Manual do utilizador | 11/12/2026 | [manual-utilizador.md](Documentos/manual-utilizador.md) | [manual-utilizador.pdf](Documentos/manual-utilizador.pdf) |

- 📁 [Memória e arquivo documental](Spotted/) (estrutura obrigatória do ponto 9.2.3 do briefing) · [guia do arquivo](Documentos/guia-arquivo.md)
- 🎨 Figma: [Protótipo Spotted](https://www.figma.com/design/QpbrqDKeT3QHM4EgVSrmUi/Sem-t%C3%ADtulo?node-id=0-1&t=7jvGWiV2OBHeQSxG-1)
- 📋 GitHub Projects: [Quadro Spotted](https://github.com/users/zfresquinho/projects/1)

## 👥 Equipa — grupo g09

| Nome | N.º de estudante | Área principal |
|---|---|---|
| José Caeiro | 20231048 | Gestão de projeto, API Node.js e alojamento, Base de Dados, Matemática Discreta |
| Martim Perfeito | 20251863 | App Flutter, gestão e relatórios, pesquisa, mockups e testes de usabilidade, Base de Dados, Matemática Discreta |
| Ivanildo Durão | 20252389 | Apoio na app Flutter e nos relatórios |

Percentagens por tarefa no relatório final (secção 2).

## 🧱 Estrutura do repositório

```
spotted/
├── app/            # App Flutter (Dart) — MVC
├── server/         # API REST Node.js + Express — MVC
├── database/       # create.sql, populate.sql, queries.sql
├── Documentos/     # Propostas, relatórios, documentação REST e da BD
├── Spotted/        # Memória e arquivo documental (estrutura obrigatória)
├── postman/        # Testes de todas as rotas da API, respostas e coleção Postman
└── .github/        # Modelos de issues e pull requests, workflow do APK Android
```

## 🛠️ Tecnologias

| Camada | Tecnologias |
|---|---|
| App | Flutter 3 / Dart, flutter_map (mapa CARTO Dark Matter sobre OpenStreetMap), geolocator, mobile_scanner, http, provider, fl_chart, shared_preferences, url_launcher, flutter_localizations (pt-PT) |
| Servidor | Node.js, Express 5, mysql2, jsonwebtoken, bcrypt, dotenv, cors (Socket.io instalado para o chat, que não chegou a ser feito) |
| Base de dados | MySQL 8 (Aiven) |
| Alojamento | API no Render: `https://spotted-htb7.onrender.com/api` |
| Design | Figma, FigJam |
| Gestão | GitHub, GitHub Projects, GitHub Actions (APK Android), Postman |

## 🚀 Como executar

### Base de dados
```bash
mysql -u root -p < database/create.sql      # apaga e cria a BD spotted
mysql -u root -p < database/populate.sql    # dados de exemplo (31 spots reais, 23 utilizadores)
```

### Servidor
```bash
cd server
cp .env.example .env      # preencher credenciais
npm install
npm run dev               # http://localhost:3000/api/health
```

### App
```bash
cd app
cp .env.example .env      # CARTO_KEY (mapa) e API_URL (vazio = servidor local)
flutter pub get
flutter run --dart-define-from-file=.env
```
Sem `API_URL`, a app usa o servidor local. Com o valor do `.env.example`, usa a API online no Render.
Mais detalhes (emulador vs. telemóvel, HTTP no Android) em [app/README.md](app/README.md).

**APK Android sem instalar o Android Studio:** cada push para a `dev` ou a `main` que mexa em `app/` compila o APK no GitHub Actions ([`android-apk.yml`](.github/workflows/android-apk.yml)). Descarrega-se em *Actions → APK Android → Artifacts* (fica 7 dias). Precisa do secret `CARTO_KEY` no repositório. Serve só para testes: não publicar o APK, porque leva a chave dos mapas.

### Testes
```bash
cd app && flutter test                 # 8 testes da estimativa + 1 de widget
node postman/testar-rotas.mjs          # 51 testes às 22 rotas da API (Render)
```

### Utilizadores de teste
23 utilizadores `nome@exemplo.pt` (ex.: `ines@exemplo.pt`, `lukas@exemplo.pt`, `ricardo@exemplo.pt`, `beatriz@exemplo.pt`) — palavra-passe `Spotted2026!`

## 🔀 Convenções de trabalho

- **Branches:** `main` (versão estável, publicada no Render) · `dev` (integração) · um branch por funcionalidade ou correção (ex.: `feature/ficha-spot`, `fix/calculadora-absorcao`), juntado à `dev` e depois à `main`
- **Commits:** em português, no imperativo — ex.: `Adiciona ecrã de check-in com scanner QR`; quando há issue, com o número (`#12`)
- **Tarefas:** no quadro do GitHub Projects, com responsável e sprint
- **Problemas:** registados em [`Documentos/problemas-conhecidos.md`](Documentos/problemas-conhecidos.md) e fechados com o commit que os resolve
- **Testes da API:** `node postman/testar-rotas.mjs` ([resultados](postman/RESULTADOS.md))

## 📅 Marcos

| Marco | Data |
|---|---|
| 1.ª entrega — Proposta | 02/10/2026 |
| 2.ª entrega — Versão alfa | 06/11/2026 |
| 3.ª entrega — Versão final | 11/12/2026 |

---

*Os spots são reais (nomes e coordenadas do OpenStreetMap), mas as cartas, preços, horários, utilizadores e avaliações são fictícios. A estimativa de alcoolemia é apenas indicativa e nunca deve ser usada para decidir conduzir.*
