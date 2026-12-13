# Memória Descritiva — Spotted

> Versão final (3.ª entrega). Atualizada a 13/12/2026.

## a. Identificação

| | |
|---|---|
| **Nome do projeto** | Spotted |
| **Ano letivo** | 2026/2027 |
| **Semestre** | 3.º semestre |
| **Unidade(s) curricular(es)** | Projeto de Desenvolvimento Móvel · Programação de Dispositivos Móveis · Bases de Dados · Redes e Comunicação de Dados · Interfaces e Usabilidade · Matemática Discreta |
| **Docente(s)** | Fabio Guilherme (Projeto de Desenvolvimento Móvel) · João Monge (Programação de Dispositivos Móveis) · Miguel Boavida (Bases de Dados) · Nathan Campos e Pedro Rosa (Redes e Comunicação de Dados) · Paula Neves (Interfaces e Usabilidade) · André Torcato e Ricardo Sousa (Matemática Discreta) |

## b. Resumo

Escolher onde sair à noite em Lisboa obriga a saltar entre várias apps: as avaliações não provam que a pessoa esteve no local, nenhuma diz como está o sítio naquele momento, e as apps de controlo de consumo não são usadas a meio da noite. A Spotted junta estas três necessidades numa só app móvel.

O ecrã principal é um mapa escuro com 31 spots reais de Lisboa (bares, discotecas, rooftops, tascas e bares de música ao vivo). O utilizador pode procurar por nome ou zona e filtrar por tipo, zona, preço e classificação mínima, escolhendo várias opções ao mesmo tempo. Um botão com uma chama mostra os spots "em alta", ordenados pelo número de pessoas com check-in naquele momento. Cada spot tem uma ficha com foto, hora de fecho, média por critério (ambiente, música, preço e serviço) e as bebidas mais bem avaliadas.

O centro da app é o check-in. Pode ser feito lendo o código QR do balcão ou por GPS, escolhendo um dos cinco spots mais próximos; neste caso o servidor só o aceita a menos de 100 m e com boa precisão. O check-in fica ativo quatro horas e é a condição para avaliar: só quem esteve no spot o pode avaliar, uma vez por visita, e o mesmo acontece com as bebidas da carta.

A secção "A minha noite" regista o que o utilizador bebe em dois toques: escolhe a categoria e depois a bebida, numa lista com fotografias. A app estima a taxa de álcool no sangue com o modelo de Widmark, com absorção gradual ao longo de uma hora, mostra um gráfico da noite e calcula, pelo método da bisseção, a hora a que a estimativa desce abaixo de 0,5 g/L. Acima desse valor aparece o aviso para não conduzir e um atalho para pedir transporte para casa. Se a bebida registada estiver na carta do spot onde o utilizador tem check-in, a app pergunta logo se a quer avaliar.

O perfil guarda o peso e o sexo (opcionais, usados só na estimativa), o histórico de noites e de spots visitados, e as opções de privacidade: desligar a localização, exportar todos os dados e eliminar a conta.

Tecnicamente, a app foi desenvolvida em Flutter e comunica por HTTPS com uma API REST em Node.js e Express, alojada no Render, sobre uma base de dados MySQL no Aiven com 14 tabelas. As duas partes seguem a arquitetura MVC. A autenticação usa JWT e as palavras-passe são guardadas com bcrypt. As 22 rotas da API estão documentadas no formato Bocoup e foram testadas com 51 testes automáticos, todos aprovados. A app foi testada num iPhone físico.

Ficou por fazer o chat por spot com denúncias e bloqueios: as tabelas existem na base de dados, mas a funcionalidade não chegou à app. *(≈ 470 palavras)*

## c. Contexto

### i. Problema abordado ✅
Escolher onde sair à noite implica saltar entre várias apps. As avaliações existentes são genéricas e não provam que a pessoa esteve no local, as apps de eventos não dizem como está o sítio *agora*, e as apps de controlo de consumo não são usadas a meio da noite. Não há um lugar que responda a três perguntas: *onde vale a pena ir hoje?*, *como está o ambiente neste momento?* e *estou em condições de voltar a casa sozinho?*

### ii. Motivação ✅
A noite é um contexto móvel exigente (pouca luz, pressa, telemóvel na mão) e obriga a usar várias capacidades do dispositivo: GPS, câmara, mapas e tempo real. A componente de consumo responsável dá ao projeto um propósito social.

### iii. Objetivos ✅
1. App Flutter com mapa de spots, check-in verificado (QR/GPS) e avaliações por critério.
2. Contador de bebidas com estimativa de alcoolemia calculada por métodos numéricos.
3. Chat por spot, só para quem fez check-in, com mensagens efémeras.
4. API REST em Node.js sobre MySQL, documentada e com dados fictícios.
5. Validação da usabilidade com utilizadores reais.
6. Cumprimento do RGPD desde a conceção.

## d. Processo

### i. Metodologia utilizada
Scrum simplificado: sprints de 2 semanas, backlog e quadro Kanban no GitHub Projects, reunião semanal e revisão no fim de cada sprint. No Git, cada funcionalidade foi feita num branch próprio, juntado ao `dev` e depois ao `main`, que o Render publica automaticamente. Os problemas encontrados foram registados num documento próprio (`Documentos/problemas-conhecidos.md`) e fechados com o commit que os resolveu.

### ii. Ferramentas utilizadas
GitHub, GitHub Projects, Figma, FigJam, Visual Studio Code, Xcode, MySQL Workbench, Postman, Render (alojamento da API), Aiven (alojamento da BD).

### iii. Tecnologias utilizadas
Flutter 3 / Dart (provider, flutter_map, geolocator, mobile_scanner, fl_chart, shared_preferences, url_launcher), Node.js 20, Express, mysql2, jsonwebtoken, bcrypt, MySQL 8, mapas CARTO Dark Matter com dados OpenStreetMap.

### iv. Estrutura da equipa

| Elemento | Papel principal |
|---|---|
| José Caeiro (20231048) | Gestão de projeto, API Node.js e alojamento, Base de Dados, Matemática Discreta |
| Martim Perfeito (20251863) | App Flutter, gestão e relatórios, pesquisa, mockups e testes de usabilidade, Base de Dados, Matemática Discreta |
| Ivanildo Durão (20252389) | Apoio na app Flutter e nos relatórios |

## e. Resultados

### i. Descrição da solução desenvolvida
A Spotted é composta por uma app em Flutter/Dart e uma API REST em Node.js/Express (alojada no Render), ambas organizadas em MVC, sobre uma base de dados MySQL com 14 tabelas (alojada no Aiven), com 31 spots reais e utilizadores, avaliações e consumos fictícios. A app comunica com a API por HTTP/JSON e autentica-se com um token JWT. A estimativa de alcoolemia é calculada no dispositivo (modelo de Widmark) e a validação do check-in é feita no servidor, para não poder ser contornada. Arquitetura e diagrama de classes em [`04_Documentacao_Tecnica`](../04_Documentacao_Tecnica/README.md); documentação REST em [`Documentos/api.md`](../../Documentos/api.md).

### ii. Funcionalidades principais

| Funcionalidade | O que faz | Imagem |
|---|---|---|
| Registo e login | Só para maiores de 18 anos, com aceitação do RGPD; palavra-passe com bcrypt; sessão com JWT | `img_12` |
| Mapa, pesquisa e filtros | Mapa escuro com os 31 spots; pesquisa por nome ou zona; filtros por tipo, zona, preço e classificação | `img_12` |
| Ficha do spot | Foto, hora de fecho, média por critério, bebidas mais bem avaliadas, pessoas lá agora | `img_13` |
| Check-in por QR e GPS | QR único por spot; GPS só a menos de 100 m (Haversine), com os 5 spots mais perto; ativo 4 h | `img_13` |
| Spots em alta | Spots ordenados pelo número de pessoas com check-in neste momento | `img_14` |
| Avaliar spot e bebidas | Só com check-in; 4 critérios para o spot e 1–5 estrelas para cada bebida da carta; uma avaliação por visita | `img_14` |
| A minha noite | Bebida em 2 toques, estimativa de Widmark com absorção em 1 h, gráfico, hora abaixo de 0,5 g/L pelo método da bisseção, aviso e atalho para transporte | `img_15` |
| Histórico | Noites (início, fim, n.º de bebidas) e spots visitados | `img_15` |
| Perfil e RGPD | Peso e sexo opcionais, email, localização ligada ou desligada, exportar dados e eliminar conta | `img_16` |

Manual do utilizador com capturas de cada ecrã: [`Documentos/manual-utilizador.md`](../../Documentos/manual-utilizador.md).

### iii. Contributos relevantes
- **Check-in verificado** por QR ou GPS, validado no servidor, como condição para avaliar: só avalia quem esteve no local, uma vez por visita.
- **Estimativa de alcoolemia integrada na noite**: dois toques por bebida e a hora a partir da qual a estimativa desce abaixo do limite legal, calculada pelo método da bisseção e validada à mão (diferença de menos de 1 segundo para a solução exata). O questionário mostrou que 10 em 10 pessoas a consideram útil.
- **Avaliação das bebidas no momento**: ao registar uma bebida da carta do spot onde está, o utilizador é convidado a avaliá-la, o que liga o contador de bebidas às avaliações.
- **Questionário a 10 pessoas** que validou as personas e mudou a prioridade do mapa ([análise](../06_Dados_Investigacao/questionario-analise.md)); **testes de usabilidade com 3 pessoas** (relatório de Interfaces e Usabilidade).
- **API testada de ponta a ponta**: 51 testes automáticos às 22 rotas, incluindo os casos de erro ([resultados](../../postman/RESULTADOS.md)).

## f. Reflexão

### i. Lições aprendidas
- Dar prioridade aos requisitos Must e ao núcleo da app (check-in e estimativa) permitiu ter uma versão alfa a funcionar, mas atrasou as avaliações, que só chegaram na reta final.
- Mudar a base de dados para a convenção de nomes da UC a meio do projeto obrigou a reescrever todas as consultas da API. Usar aliases (`AS`) nos `SELECT` evitou mudanças na app.
- Alojar a API e a base de dados na cloud (Render e Aiven) permitiu testar a app num telemóvel real fora da rede local.
- Registar os problemas num documento e testar todas as rotas automaticamente apanhou erros que não se viam a usar a app.

### ii. Limitações
- O chat por spot, as denúncias e os bloqueios (RF12–14) não foram feitos; as tabelas existem na BD.
- A app foi testada em telemóveis físicos com iOS (iPhone 14 Pro Max, iOS 26.6.2) e Android (Xiaomi 12, Android 13, APK compilado no GitHub Actions); não há testes automáticos de interface.
- A estimativa de alcoolemia é indicativa: usa um modelo simplificado (absorção linear e eliminação constante) e não deve ser usada para decidir conduzir.
- Não se pode apagar um consumo registado por engano, nem terminar a noite manualmente (fecha sozinha 6 h depois da última bebida).
- A média das avaliações é simples; a média bayesiana só existe numa consulta de exemplo.
- O servidor gratuito do Render adormece: o primeiro pedido pode demorar alguns segundos.

### iii. Trabalho futuro
- Chat efémero por spot (Socket.io) com denúncias e bloqueios.
- Apagar consumos e terminar a noite manualmente.
- Média bayesiana nas classificações.
- Publicação nas lojas (App Store e Google Play).
- Modelo de absorção mais realista na estimativa de alcoolemia.
