<div class="capa">

# Spotted — Relatório Final

**Descobre o spot, junta-te à noite, volta bem a casa.**

José Caeiro, Ivanildo Durão e Martim Perfeito
IADE, Faculdade de Design, Tecnologia e Comunicação, Universidade Europeia
Licenciatura em Engenharia Informática: Projeto Multidisciplinar Mobile (grupo g09)
Docente: Fábio Araújo Guilherme da Silva
11 de dezembro de 2026

</div>

> Versão em Markdown do relatório entregue em PDF ([`g09-relatorio-final.pdf`](g09-relatorio-final.pdf)). O conteúdo é o mesmo.

## Índice

1. [Identificação](#1-identificação)
2. [Contribuições da equipa](#2-contribuições-da-equipa)
3. [A app e o problema](#3-a-app-e-o-problema)
4. [Objetivos e motivação](#4-objetivos-e-motivação)
5. [Público-alvo](#5-público-alvo)
6. [Pesquisa de mercado](#6-pesquisa-de-mercado)
7. [Solução implementada](#7-solução-implementada)
8. [Planeamento e calendarização final](#8-planeamento-e-calendarização-final)
9. [Autoavaliação face à proposta inicial](#9-autoavaliação-face-à-proposta-inicial)
10. [Bibliografia](#10-bibliografia)
- [Anexo A — Requisitos: onde e como](#anexo-a--requisitos-onde-e-como)
- [Anexo B — Matemática Discreta: exemplo resolvido da estimativa e da bisseção](#anexo-b--matemática-discreta-exemplo-resolvido-da-estimativa-e-da-bisseção)
- [Anexo C — Testes de usabilidade e problemas conhecidos](#anexo-c--testes-de-usabilidade-e-problemas-conhecidos)
- [Anexo D — Capturas da versão final](#anexo-d--capturas-da-versão-final)

## 1. Identificação

**Tabela 1** — *Identificação do projeto*

| | |
|---|---|
| **Universidade** | Universidade Europeia |
| **Faculdade** | IADE — Faculdade de Design, Tecnologia e Comunicação |
| **Curso** | Licenciatura em Engenharia Informática — 2.º ano, 3.º semestre, 2026/2027 |
| **Projeto** | Spotted — Projeto Multidisciplinar Mobile, grupo g09 |
| **Elementos** | José Caeiro (20231048) · Ivanildo Durão (20252389) · Martim Perfeito (20251863) |
| **GitHub** | https://github.com/zfresquinho/spotted |
| **API online** | https://spotted-htb7.onrender.com/api |
| **Data** | 11 de dezembro de 2026 |

## 2. Contribuições da equipa

Contributo de cada elemento por tarefa, em percentagem (cada linha soma 100 %).

**Tabela 2** — *Contribuição de cada elemento por tarefa*

| Tarefa | José Caeiro | Ivanildo Durão | Martim Perfeito |
|---|---|---|---|
| Gestão de projeto e relatórios | 45 % | 10 % | 45 % |
| Pesquisa, personas e mockups | 50 % | 0 % | 50 % |
| Testes de usabilidade | 50 % | 0 % | 50 % |
| App Flutter | 40 % | 20 % | 40 % |
| API Node.js e alojamento | 60 % | 5 % | 35 % |
| Base de dados | 55 % | 0 % | 45 % |
| Matemática Discreta (estimativa e bisseção) | 50 % | 0 % | 50 % |
| Poster, vídeo e apresentação | 50 % | 0 % | 50 % |

## 3. A app e o problema

Spotted é uma aplicação de vida noturna em Lisboa, que permite consultar um mapa de spots, fazer check-in através de QR Code ou GPS e deixar avaliações apenas quando se esteve realmente no local. A aplicação inclui também um contador de bebidas, que permite estimar a taxa de álcool, alertar o utilizador quando não deve conduzir e disponibilizar um atalho para pedir transporte.

**Problema:** Atualmente, não existe uma aplicação que responda às 3 principais questões de quem sai à noite: *Onde ir? Como está o espaço neste momento? Posso conduzir para casa?* O Google Maps permite consultar avaliações sem confirmar se a pessoa esteve realmente no local, as aplicações de eventos não mostram o ambiente em tempo real e as aplicações de controlo do consumo de álcool não estão pensadas para serem utilizadas durante uma saída à noite.

## 4. Objetivos e motivação

A utilização da aplicação durante a noite exige que o GPS, a câmara e os mapas funcionem bem, mesmo em condições menos favoráveis. A estimativa da taxa de álcool dá relevância social ao projeto, uma vez que 8 em cada 10 inquiridos afirmaram já ter tido dúvidas sobre se estavam em condições de conduzir.

**Tabela 3** — *Objetivos do projeto e resultado final*

| # | Objetivo | Resultado |
|---|---|---|
| 1 | App Flutter com mapa, check-in verificado (QR/GPS) e avaliações | Cumprido |
| 2 | Estimativa de alcoolemia com métodos numéricos (Matemática Discreta) | Cumprido, com o método da bisseção (Anexo B) |
| 3 | Chat por spot, só para quem fez check-in | Não cumprido (secção 9) |
| 4 | API REST Node.js sobre MySQL, documentada | Cumprido: 22 rotas, 51/51 testes OK |
| 5 | Testes de usabilidade com utilizadores reais | Cumprido com 3 participantes, sobre o protótipo Figma |
| 6 | RGPD desde a conceção (consentimento, ≥ 18 anos, eliminação de conta) | Cumprido |

## 5. Público-alvo

**Primário:** jovens dos 18 aos 30 anos que saem à noite em Lisboa pelo menos 2 vezes por mês. **Secundário:** turistas e estudantes Erasmus. **Terciário:** pessoas que querem controlar o consumo de álcool sem recorrer a uma aplicação de saúde. Um questionário realizado a 10 pessoas (3 e 4/10/2026) permitiu definir 3 personas: Ricardo, 32 anos, que quer saber quando pode voltar a conduzir; Inês, 22 anos, que quer saber se os espaços estão cheios; e Lukas, 24 anos, estudante Erasmus, que procura avaliações de pessoas que já visitaram os locais (persona parcialmente validada: não houve Erasmus na amostra).

Dados em [`Spotted/06_Dados_Investigacao/`](../Spotted/06_Dados_Investigacao/).

## 6. Pesquisa de mercado

**Tabela 4** — *Comparação com aplicações existentes*

| App | Faz bem | Falta face à Spotted |
|---|---|---|
| Google Maps | Cobertura, avaliações, horários | Avaliações sem prova de visita; sem estado em tempo real |
| XCEED | Bilhetes e eventos em Lisboa | Sem avaliação de bares nem segurança |
| Untappd | Check-in e avaliação de bebidas | Centrada na bebida, não no spot |
| MyDrinkaware | Registo de unidades e metas | Sem componente social nem uso noturno |
| DrinkControl | Registo rápido de bebidas | Não estima a taxa ao longo da noite |

Nenhuma junta o local, o momento e a pessoa.

## 7. Solução implementada

### 7.1 Descrição

Quatro módulos: **Descobrir** (mapa, filtros, ficha do spot, spots em alta), **Check-in** (QR/GPS, que desbloqueia as avaliações), **A minha noite** (bebidas, estimativa, aviso e transporte) e **Perfil** (dados, histórico, privacidade e RGPD). Em números: cerca de 130 commits (cerca de 70 depois da versão alfa); app com 7 ecrãs e 23 widgets; API com 22 rotas; 51 testes da API e 8 testes unitários da estimativa; BD com 14 tabelas e 436 linhas de exemplo. Capturas no Anexo D.

### 7.2 Enquadramento nas UCs

**Tabela 5** — *Contributo de cada unidade curricular*

| UC | Contributo |
|---|---|
| Projeto de Desenvolvimento Móvel | Sprints e Kanban no GitHub Projects, relatórios, arquivo documental |
| Programação de Dispositivos Móveis | App Flutter, API Node.js, MVC, documentação REST, testes da API |
| Bases de Dados | MySQL com 14 tabelas na convenção da UC, `create.sql`, `populate.sql`, `queries.sql` |
| Redes e Comunicação de Dados | HTTPS/JSON, autenticação JWT, ligação SSL à BD, API alojada no Render |
| Interfaces e Usabilidade | Questionário, personas, mockups, UI noturna, testes de usabilidade |
| Matemática Discreta | Widmark com absorção gradual, método da bisseção, Haversine |

### 7.3 Requisitos técnicos finais

Todos os requisitos *Must* estão feitos. Detalhe de cada um ("onde / como") no Anexo A.

**Tabela 6** — *Requisitos funcionais e estado final*

| ID | Requisito | Prior. | Estado |
|---|---|---|---|
| RF01–02 | Registo (≥ 18, RGPD) e login | Must | Feito |
| RF03 | Mapa com spots e posição | Must | Feito |
| RF04 | Filtros por tipo, preço, zona e classificação | Must | Feito |
| RF05 | Ficha do spot | Must | Feito |
| RF06–07 | Check-in por QR e por GPS (100 m) | Must | Feito |
| RF08 | Avaliar spot após check-in | Must | Feito |
| RF09 | Registar bebidas a partir do catálogo | Must | Feito |
| RF10 | Estimativa e hora abaixo de 0,5 g/L | Must | Feito (melhorado) |
| RF11 | Aviso "Não conduzas" e atalho para transporte | Must | Feito |
| RF12–14 | Chat efémero, denúncias e bloqueios | Should | Não feito |
| RF15 | Avaliar cocktails/bebidas | Should | Feito |
| RF16 | Histórico | Could | Feito |
| RF17 | Eliminar conta (RGPD) | Must | Feito |
| RF18 | Spots em alta | Could | Feito |

Não funcionais (evidências no Anexo A):

- **RNF01 Usabilidade:** modo escuro; adicionar bebida em 2 toques.
- **RNF02 Desempenho:** API com p95 de 399 ms nos 51 testes (objetivo < 500 ms).
- **RNF03 Segurança:** HTTPS, bcrypt, JWT com expiração, validação no servidor, BD com SSL.
- **RNF04 Privacidade:** localização opcional, peso e sexo opcionais, exportar e eliminar conta.
- **RNF05 Arquitetura:** MVC na app e no servidor.
- **RNF06 Compatibilidade:** testado em dispositivos físicos: iPhone 14 Pro Max (iOS 26.6.2) e Xiaomi 12 (Android 13, MIUI 14.0.15 Global).
- **RNF07 Dados:** MySQL relacional; utilizadores fictícios, spots reais.
- **RNF08 Manutenção:** GitHub com README, `api.md`, testes e problemas conhecidos.

### 7.4 Arquitetura

**Figura 1** — *Arquitetura da solução*

![Arquitetura da solução](img/final/arquitetura.png)

A estimativa é calculada **no dispositivo**; a validação do check-in (Haversine, janela de 4 h) é feita **no servidor**, para não poder ser contornada. O endereço da API e a chave dos mapas vêm do `.env` da app.

### 7.5 Tecnologias

**Tabela 7** — *Tecnologias utilizadas por camada*

| Camada | Tecnologias |
|---|---|
| App | Flutter 3 / Dart, `provider`, `http`, `shared_preferences`, `flutter_map` + CARTO/OpenStreetMap, `geolocator`, `mobile_scanner`, `fl_chart`, `url_launcher` |
| Servidor | Node.js, Express 5, `mysql2`, `jsonwebtoken`, `bcrypt`, `dotenv`, `cors` |
| Dados e alojamento | MySQL 8 no Aiven, API no Render, MySQL Workbench |
| Design e gestão | Figma, GitHub, GitHub Projects, GitHub Actions, Postman |

### 7.6 Casos de utilização

**CU1 — Encontrar um spot e fazer check-in.** No mapa, pesquisa "Musicbox" ou filtra Cais do Sodré + Discoteca; no local, lê o QR do balcão e o check-in fica ativo 4 h. *Alternativa:* check-in por GPS, escolhendo entre os 5 spots mais perto; só é aceite a < 100 m. *Esperado:* em < 1 min, sem ajuda.

**CU2 — Registar a noite e voltar em segurança.** Com peso e sexo no perfil, toca em Cocktail e escolhe a bebida no balão com fotos; vê a taxa, o gráfico e a hora abaixo de 0,5 g/L. Com ≥ 0,5 g/L aparece o aviso e o botão "Pedir transporte para casa". Se houver check-in num spot com essa bebida na carta, abre a avaliação da bebida. *Esperado:* 2 toques por bebida.

**CU3 — Criar conta e entrar.** Nome, email, data de nascimento, palavra-passe (×2) e termos; menores de 18 ou termos por aceitar dão erro. *Esperado:* em < 2 min.

**CU4 — Avaliar o spot.** Com check-in ativo, abre a ficha, toca em "Avaliar" e dá 1–5 estrelas a ambiente, música, preço e serviço. A média da ficha muda e o botão passa a "Já avaliaste". *Esperado:* sem check-in, ou numa segunda avaliação, é recusado.

### 7.7 Documentação REST

22 rotas em 6 grupos (`/auth`, `/spots`, `/bebidas`, `/checkins`, `/noites`, `/health`), em formato Bocoup: [`Documentos/api.md`](api.md). Testes automáticos contra a API online, 51/51 OK: [`RESULTADOS.md`](../postman/RESULTADOS.md).

### 7.8 Manual do utilizador

O manual explica, com capturas, como instalar a app e usar cada ecrã: criar conta, mapa e filtros, check-in por QR e GPS, avaliar spots e bebidas, "A minha noite", perfil e RGPD. Está em [`Documentos/manual-utilizador.md`](manual-utilizador.md).

## 8. Planeamento e calendarização final

**Tabela 8** — *Planeamento do relatório intermédio face ao realizado*

| Sprint | Planeado no relatório intermédio | Feito (datas dos commits) |
|---|---|---|
| S1–S3 (05/10–06/11) | Base técnica, check-in, A minha noite, versão alfa | Feito (relatório intermédio) |
| S4 (07–20/11) | Avaliações, chat Socket.io com denúncias, ficha do spot, terminar noite | Check-in na app ligado, perfil (peso, sexo), problemas da alfa corrigidos |
| S5 (23/11–04/12) | Perfil e RGPD, Newton/bisseção, documentação da BD, testes de usabilidade | Ficha do spot, avaliar spot, RF17, bisseção, convenção da BD, Aiven |
| S6 (05–12/12) | Poster, vídeo, slides, manual, relatório final | Design final, RF09, RF11, RF15, RF16, RF18, testes da API, documentação |

Testes de usabilidade a 05/12, 09/12 e 10/12/2026. Poster, vídeo de demonstração e manual do utilizador concluídos em dezembro de 2026 (`Spotted/05_Artefactos/`, `Spotted/03_Videos/`, `Documentos/manual-utilizador.md`).

**Figura 2** — *Calendarização final por sprint*

![Calendarização final por sprint](img/final/calendarizacao.png)

## 9. Autoavaliação face à proposta inicial

A versão final inclui todos os requisitos obrigatórios (*Must*) da proposta: **criar conta, encontrar um spot, fazer check-in, avaliá-lo e acompanhar o consumo até regressar a casa em segurança**. A componente social em tempo real, nomeadamente o chat, ficou de fora.

### O que não foi feito, e porquê

- **Chat efémero, denúncias e bloqueios (RF12–14).** Demos prioridade aos requisitos Must e às avaliações. As tabelas existem na BD com dados de exemplo e o Socket.io está instalado, mas não ligado.
- **Média bayesiana nas avaliações.** Só existe na consulta Q2 do `queries.sql`; a app mostra a média simples, por isso um spot com uma só avaliação de 5 ★ pode ficar à frente.
- **Método de Newton e integração numérica.** A proposta previa absorção exponencial, Newton e a área sob a curva. Ficou a absorção linear ao longo de 1 h e só o método da bisseção, validado à mão (Anexo B).
- **Badges e notificações** (extras da proposta) não foram feitos.

### O que foi feito a mais

- Spots em alta (RF18), que era extra, e histórico (RF16), que era Could.
- Alojamento online: API no Render e BD no Aiven com SSL, por isso a app funciona fora da rede local.
- 51 testes automáticos da API contra o servidor online e 8 testes unitários da estimativa.
- Alterar o email e guardar a preferência de localização no perfil.
- Manual do utilizador com capturas de todos os ecrãs.
- APK Android compilado automaticamente no GitHub Actions a cada alteração da app, o que permitiu testar num Android físico sem instalar o Android Studio.

### O que mudou

- Spots reais (OpenStreetMap) em vez de fictícios; cartas, preços e horários continuam fictícios.
- Avaliar bebidas (RF15) ficou ligado ao registo da noite: o painel abre sozinho quando a bebida está na carta do spot com check-in.
- Um teste com utilizadores mudou o design da avaliação. No protótipo Figma, a entrada para avaliar o spot estava escondida no menu ⋮ do chat, e 2 dos 3 participantes não a encontraram: tentaram avaliar escrevendo no campo de mensagem (problema U1, severidade 3). Na app final, "Avaliar" é um botão visível na ficha do spot, ao lado do check-in. Esta versão ainda não foi testada com utilizadores.
- A noite termina sozinha 6 h depois da última bebida, em vez de um botão "Terminar noite".

**Testes de usabilidade.** Feitos em Interfaces e Usabilidade com 3 participantes, sobre o protótipo Figma: 9 tarefas, *think aloud* e gravação de ecrã. A navegação correu bem (mapa e barra inferior sem hesitação); os problemas estão no ecrã do spot (U1 e U2). Só o P1 respondeu ao SUS (92,5/100), por isso não há média. Limitações: amostra pequena e gravações sem som. Resultados no Anexo C.

**Problemas que ficaram (Anexo C):** não se apaga um consumo (N3), não há aviso para valores absurdos (N4), a validação de email é fraca (A2), a API não guarda o spot de cada bebida (O5) e duas consultas do `queries.sql` ignoram o checkout (O6).

**Lições aprendidas.** Priorizar pelo que os utilizadores valorizam funcionou: o questionário pôs a estimativa e o check-in à frente, e são as partes mais sólidas. O teste com pessoas reais mostrou um problema (U1) que a avaliação heurística da equipa não tinha encontrado, e levou a mudar o design da avaliação. Ao longo deste projeto percebemos a importância de definir bem as timelines, os prazos e a divisão de trabalho. No início foi complicado avançar, precisamente porque não conseguíamos cumprir os prazos que tínhamos estabelecido, mas esse aspeto foi sendo ajustado à medida que o grupo se foi organizando melhor.

Uma das maiores lições veio de uma má definição inicial da base de dados: o modelo com que começámos obrigou-nos a refazer a BD de raiz, mudando entidades e atributos. Isto mostrou-nos que um projeto não corre de forma constante e linear — existe sempre margem para erro e imprevisibilidade na entrega, e é preciso contar com isso no planeamento.

Um exemplo concreto dessa imprevisibilidade foi o chat através do Socket.IO, que acabou por não ser possível implementar. Isto deveu-se, por um lado, aos prazos de outras cadeiras que competiam pelo nosso tempo e, por outro, a alguma desorganização do próprio grupo.

Quanto à tecnologia, o Dart ajudou bastante pela sua legibilidade e por tornar o código percetível. Ainda assim, a estrutura mudava consoante as decisões que íamos tomando, o que, por vezes, tornava essas decisões um pouco mais demoradas.

## 10. Bibliografia

- Bocoup (2013). *Documenting Your API*. https://bocoup.com/blog/documenting-your-api
- Brooke, J. (1996). SUS: A "quick and dirty" usability scale. Em *Usability evaluation in industry* (pp. 189–194). Taylor & Francis.
- Burden, R. L., Faires, J. D. & Burden, A. M. (2016). *Numerical Analysis* (10.ª ed.). Cengage Learning.
- Flutter (docs.flutter.dev) · flutter_map (docs.fleaflet.dev) · OpenStreetMap · CARTO Basemaps (carto.com/basemaps) · Express (expressjs.com) · MySQL 8.0 Reference Manual · Render (render.com/docs) · Aiven (aiven.io/docs).
- Grupo g09 (2026). Questionário "Saídas à noite em Lisboa". `Spotted/06_Dados_Investigacao/`.
- Grupo g09 (2026). *Spotted — Relatório Fase 2: Design & Testes de Usabilidade*. Interfaces e Usabilidade, IADE.
- Miller, E. (2012). *Bayesian Average Ratings*. https://www.evanmiller.org/bayesian-average-ratings.html
- Nielsen, J. (1994). *10 Usability Heuristics for User Interface Design*. Nielsen Norman Group.
- Regulamento (UE) 2016/679 (RGPD) · Código da Estrada, art. 81.º.
- Sinnott, R. W. (1984). Virtues of the Haversine. *Sky and Telescope*, 68(2), 159.
- Universidade Europeia / IADE (2026). *Projeto Mobile — Project Briefing (L-EI), 2026-2027, 3.º semestre*.
- Widmark, E. M. P. (1932). *Die theoretischen Grundlagen und die praktische Verwendbarkeit der gerichtlich-medizinischen Alkoholbestimmung*. Berlin: Urban & Schwarzenberg.
- XCEED (xceed.me) · Untappd (untappd.com) · MyDrinkaware (drinkaware.co.uk) · DrinkControl (App Store).

## Anexo A — Requisitos: onde e como

**Tabela A1** — *Requisitos funcionais: onde e como*

| ID | Estado | Onde / como |
|---|---|---|
| RF01–02 | Feito | Calendário em pt-PT, abre 18 anos atrás; bcrypt + JWT |
| RF03 | Feito | Mapa escuro CARTO Dark Matter (dados OpenStreetMap); a posição só aparece se o utilizador permitir a localização |
| RF04 | Feito | Pesquisa por nome; filtros com várias opções ao mesmo tempo (tipo, zona, preço) e classificação mínima |
| RF05 | Feito | Foto, hora de fecho, médias por critério (ambiente, música, preço, serviço), bebidas mais bem avaliadas, pessoas lá agora |
| RF06–07 | Feito | GPS mostra só os 5 spots mais perto, com a distância; validação no servidor (Haversine, raio e precisão de 100 m) |
| RF08 | Feito | 4 critérios de 1 a 5 + comentário; 1 avaliação por visita (403 sem check-in, 409 repetida); botão "Já avaliaste" |
| RF09 | Feito | 4 botões (Cerveja, Vinho, Cocktail, Água) que abrem um balão com as fotos das bebidas dessa categoria |
| RF10 | Feito (melhorado) | Widmark com absorção ao longo de 1 h; hora abaixo do limite pelo método da bisseção (precisão de 1 min); gráfico sempre visível |
| RF11 | Feito | A partir de 0,5 g/L: aviso e botão "Pedir transporte para casa" (abre a Uber com a localização atual) |
| RF12–14 | Não feito | As tabelas `mensagem`, `denuncia` e `bloqueio` existem na BD com dados de exemplo; o Socket.io está instalado mas não ligado |
| RF15 | Feito | Ao registar uma bebida que está na carta do spot onde há check-in, abre um painel para a avaliar (1–5 estrelas + comentário); o servidor confirma a carta (403) e não deixa repetir (409) |
| RF16 | Feito | No perfil: histórico de noites (início, fim, n.º de bebidas) e spots visitados (n.º de visitas, última visita) |
| RF17 | Feito | Exportar os dados em JSON e eliminar a conta com confirmação (`ON DELETE CASCADE`) |
| RF18 | Feito | Botão com uma chama no mapa, com o número de spots com gente; lista do mais cheio para o menos cheio (check-ins ativos) |

**Tabela A2** — *Evidências dos requisitos não funcionais*

| ID | Evidência |
|---|---|
| RNF01 Usabilidade | Modo escuro em toda a app; adicionar bebida em 2 toques (botão da categoria + foto da bebida) |
| RNF02 Desempenho | API: mediana 86 ms e p95 399 ms nos 51 testes (objetivo < 500 ms p95 cumprido). O 1.º pedido depois de o Render adormecer demora ~1–2 s (plano gratuito) |
| RNF03 Segurança | HTTPS no Render; bcrypt; JWT com expiração; validação de todas as entradas no servidor (casos 400/401/403/409 nos testes); BD com SSL; segredos só no `.env`, fora do Git |
| RNF04 Privacidade | Interruptor da localização no perfil, guardado no telemóvel; peso e sexo opcionais; noite privada; exportar e eliminar conta |
| RNF05 Arquitetura | MVC na app e no servidor (routes → middleware → controllers → models) |
| RNF06 Compatibilidade | Testado num iPhone 14 Pro Max com iOS 26.6.2 e num Xiaomi 12 com Android 13 (MIUI 14.0.15 Global) (APK compilado no GitHub Actions) |
| RNF07 Dados | MySQL relacional; utilizadores fictícios; os spots passaram a ser reais (nomes e coordenadas do OpenStreetMap), com cartas, preços e horários fictícios |
| RNF08 Manutenção | GitHub com README, `api.md` (formato Bocoup), testes das rotas, problemas conhecidos; branches main/dev + features |

## Anexo B — Matemática Discreta: exemplo resolvido da estimativa e da bisseção

Replica exatamente o `app/lib/utils/bac_calculador.dart`. Os valores foram confirmados com um script que faz as mesmas contas (e com os testes em `app/test/bac_calculador_test.dart`).

**Modelo.** Para cada bebida, gramas de álcool = volume (ml) × teor (%) / 100 × 0,789 (densidade do etanol). Cada bebida é absorvida de forma linear durante 1 h. A taxa no instante *t* é

BAC(*t*) = máx(0, G<sub>abs</sub>(*t*) / (*r* · *P*) − β · *h*(*t*))

com G<sub>abs</sub>(*t*) os gramas já absorvidos, *r* = 0,68 (M) ou 0,55 (F), *P* o peso em kg, β = 0,15 g/L por hora e *h*(*t*) as horas desde a primeira bebida.

**Dados (noite fictícia).** Ricardo, sexo M, 75 kg → *r* · *P* = 0,68 × 75 = 51.

**Tabela B1** — *Bebidas registadas na noite fictícia*

| Hora | Bebida | Gramas de álcool |
|---|---|---|
| 23:00 | Caneca (500 ml, 5 %) | 500 × 0,05 × 0,789 = 19,725 g |
| 23:30 | Caneca (500 ml, 5 %) | 19,725 g |
| 00:00 | Shot de tequila (40 ml, 38 %) | 40 × 0,38 × 0,789 = 11,993 g |
| | **Total** | **51,443 g** |

**Taxa ao longo da noite.**

- 23:30 → a 1.ª caneca está meio absorvida: 9,8625 / 51 − 0,15 × 0,5 = **0,118 g/L**
- 00:00 → 1.ª caneca toda + metade da 2.ª: 29,5875 / 51 − 0,15 × 1 = **0,430 g/L**
- 01:00 → tudo absorvido (fim da absorção da última bebida): 51,443 / 51 − 0,15 × 2 = **0,709 g/L**

**Hora abaixo de 0,5 g/L por bisseção.**

- Início do intervalo: *a* = 01:00 (fim da absorção, taxa 0,709 > 0,5).
- Fim do intervalo: *b* = *a* + ⌈0,709 / 0,15 × 60⌉ + 1 min = 05:45 (aí a taxa já é 0).
- Em cada passo calcula-se a taxa no meio; se ainda está acima de 0,5, a resposta está à direita (*a* = meio); senão, à esquerda (*b* = meio). Pára quando o intervalo tem menos de 1 minuto.

**Tabela B2** — *Passos do método da bisseção*

| Passo | a | b | Meio | BAC(meio) | Decisão |
|---|---|---|---|---|---|
| 1 | 01:00:00 | 05:45:00 | 03:22:30 | 0,3524 | abaixo → b = meio |
| 2 | 01:00:00 | 03:22:30 | 02:11:15 | 0,5306 | acima → a = meio |
| 3 | 02:11:15 | 03:22:30 | 02:46:52 | 0,4415 | abaixo → b = meio |
| 4 | 02:11:15 | 02:46:52 | 02:29:03 | 0,4861 | abaixo → b = meio |
| 5 | 02:11:15 | 02:29:03 | 02:20:09 | 0,5083 | acima → a = meio |
| 6 | 02:20:09 | 02:29:03 | 02:24:36 | 0,4972 | abaixo → b = meio |
| 7 | 02:20:09 | 02:24:36 | 02:22:22 | 0,5028 | acima → a = meio |
| 8 | 02:22:22 | 02:24:36 | 02:23:29 | 0,49998 | abaixo → b = meio |
| 9 | 02:22:22 | 02:23:29 | 02:22:55 | 0,5014 | acima → a = meio |

**Resultado: 02:23:29** (intervalo final de 34 s).

**Exemplo de uma linha feita à mão (passo 2):** às 02:11:15 já tudo foi absorvido e passaram 3,1875 h desde as 23:00, logo BAC = 51,443 / 51 − 0,15 × 3,1875 = 1,0087 − 0,4781 = 0,5306.

**Número de passos.** O intervalo inicial tem 4 h 45 min = 285 min. Cada passo corta-o ao meio, por isso são precisos ⌈log₂(285)⌉ = 9 passos para ficar abaixo de 1 minuto — o que bate com a tabela.

**Validação.** Depois das 01:00 a taxa é uma reta, por isso aqui há solução exata: 1,0087 − 0,15 *h* = 0,5 ⇒ *h* = 3,3912 h → 23:00 + 3 h 23 min 28 s = **02:23:28**. A bisseção dá 02:23:29: diferença de menos de 1 segundo, dentro da precisão pedida (1 minuto). A bisseção é usada porque, com várias bebidas ainda a ser absorvidas, a taxa deixa de ser uma reta e já não há uma fórmula simples para a hora.

## Anexo C — Testes de usabilidade e problemas conhecidos

Testes de Interfaces e Usabilidade, sobre o protótipo High-Fi do Figma (9 ecrãs) num iPhone, com 3 participantes do público-alvo (P1 presencial; P2 e P3 à distância). Sessões de cerca de 35 min com *walkthrough*, *think aloud* e gravação de ecrã. Detalhe no relatório da Fase 2 de Interfaces e Usabilidade.

**Tabela C1** — *Sucesso e tempo médio por tarefa*

| Tarefa | Sucesso (P1 · P2 · P3) | Tempo médio (s) |
|---|---|---|
| T1 Criar conta | ✓✓✓ | 50 (49 · 85 · 16) |
| T2 Encontrar o spot | ✓✓✓ | 23 (só P1) |
| T3 Fazer check-in | ✓✓✓ | 54 (120 · 35 · 6) |
| T4 Abrir o chat | ✓✓✓ | 15 (7 · 30 · 8) |
| T5 Avaliar o spot | ◐ · n.d. · ✓ | 67 (120 · — · 14) |
| T6 Taxa e regresso seguro | ✓✓✓ | 18 (36 · 11 · 6) |
| T7 Spots visitados | ✓ · n.g. · n.g. | 16 (só P1) |
| T8 Controlo dos dados | ✓✓✓ | 10 (10 · 6 · 15) |
| T9 Histórico e sair | ✓ · n.g. · n.g. | 110 (só P1) |

✓ sucesso sem ajuda · ◐ sucesso com desvio · n.d. caminho não visível · n.g. não gravado. SUS: só o P1 respondeu (92,5/100); o ponto mais baixo foi a confiança ao usar a app (3 em 5).

**Tabela C2** — *Problemas de usabilidade encontrados*

| # | Problema de usabilidade | Participantes | Severidade |
|---|---|---|---|
| U1 | A entrada para avaliar está escondida no menu ⋮ do chat; os participantes tentam avaliar escrevendo no chat | 2/3 (P1, P3) | 3 grave |
| U2 | O Detalhe retém o utilizador antes do check-in; o botão não é procurado logo | 2/3 (P1, P2) | 2 menor |
| U3 | O ícone de chat no Detalhe abre o chat antes do check-in | 1/3 (P1) | 1 cosmético |
| U4 | Zonas do mapa parecem tocáveis mas não reagem | 1/3 (P1) | 1 cosmético |

Limitações: amostra pequena (n = 3); gravações sem som; só o P1 respondeu ao SUS; o P2 não seguiu a ordem do guião e o P3 leu os cenários na folha do observador.

Problemas conhecidos que continuam ([`Documentos/problemas-conhecidos.md`](problemas-conhecidos.md)):

**Tabela C3** — *Problemas conhecidos que continuam*

| # | Problema |
|---|---|
| N3 | Não se apaga um consumo registado por engano |
| N4 | Sem aviso para valores absurdos da estimativa |
| A2 | A validação de email é fraca (aceita `@.`) |
| O5 | A API não guarda em que spot foi cada bebida (`con_spo_id`) |
| O6 | As consultas Q3 e Q6 do `queries.sql` ignoram o checkout |
| O7 | Não há botão "Terminar noite" (a noite fecha sozinha ao fim de 6 h) |

Resolvidos desde a alfa: N1, N2, N5, N6, N7, N8, N9, A3–A6 e O1–O4.

## Anexo D — Capturas da versão final

Capturas da app no iPhone 14 Pro Max.

**Figura D1** — *Capturas da versão final da app*

| | | |
|---|---|---|
| ![Iniciar sessão](img/manual/01-entrar.png)<br>Iniciar sessão (RF02) | ![Criar conta](img/manual/02-registo.png)<br>Criar conta (RF01) | ![Mapa](img/manual/03-mapa.png)<br>Mapa (RF03) |
| ![Filtros](img/manual/04-filtros.png)<br>Filtros (RF04) | ![Spots em alta](img/manual/05-em-alta.png)<br>Spots em alta (RF18) | ![Ficha do spot](img/manual/06-ficha-spot.png)<br>Ficha do spot (RF05) |
| ![Check-in por QR](img/manual/07-checkin.png)<br>Check-in por QR (RF06) | ![Check-in por GPS](img/manual/08-gps.png)<br>Check-in por GPS (RF07) | ![Avaliar spot](img/manual/09-avaliar-spot.png)<br>Avaliar spot (RF08) |
| ![A minha noite](img/manual/10-minha-noite.png)<br>A minha noite, aviso e transporte (RF09–RF11) | ![Escolher a bebida](img/manual/11-escolher-bebida.png)<br>Escolher a bebida (RF09) | ![Avaliar bebida](img/manual/13-avaliar-bebida.png)<br>Avaliar bebida (RF15) |
| ![Perfil](img/manual/14-perfil.png)<br>Perfil | ![Histórico de noites](img/manual/15-historico.png)<br>Histórico de noites (RF16) | ![Spots visitados](img/manual/17-spots-visitados.png)<br>Spots visitados (RF16) |
| ![Privacidade](img/manual/16-privacidade.png)<br>Privacidade e eliminar conta (RF17) | ![Exportar os dados](img/manual/18-exportar.png)<br>Exportar os dados (RF17) | |
