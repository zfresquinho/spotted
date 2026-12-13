# Contexto para o relatório final — Spotted (g09)

Resumo do estado do projeto a 12/12/2026, para escrever o relatório final (3.ª entrega) a partir do relatório intermédio. Tudo o que está aqui foi verificado no código, no Git ou nos testes. O que não foi possível verificar está marcado **[A CONFIRMAR]**.

O relatório final deve manter a estrutura do intermédio (`Documentos/g09-relatorio-intermedio.md`) e atualizar as secções indicadas abaixo.

---

## 1. Números do projeto

| | |
|---|---|
| Commits (sem merges) | 120 no total, 77 depois da versão alfa (07/11 a 12/12) |
| App Flutter | 7 ecrãs, 23 widgets, MVC (models, services, controllers, views, utils) |
| API | 22 rotas em 6 grupos (`/auth`, `/spots`, `/bebidas`, `/checkins`, `/noites`, `/health`) |
| Testes da API | 51 testes automáticos, **51/51 OK** contra a API online (`postman/RESULTADOS.md`) |
| Tempos de resposta da API (51 pedidos ao Render) | mediana 86 ms, p95 399 ms, máximo 1922 ms (1.º pedido, servidor a acordar) |
| Testes unitários da app | `app/test/bac_calculador_test.dart` (8 testes da estimativa) |
| BD | MySQL 8 no Aiven, 14 tabelas com a convenção da UC, 436 linhas de exemplo (31 spots reais, 23 utilizadores fictícios) |
| Alojamento | API no Render (`https://spotted-htb7.onrender.com/api`), BD no Aiven com SSL |

## 2. Estado final dos requisitos (substitui a tabela 7.2)

| ID | Requisito | Prioridade | Estado final | Onde / como |
|---|---|---|---|---|
| RF01–02 | Registo (≥ 18, RGPD) e login | Must | Feito | Calendário em pt-PT, abre 18 anos atrás; bcrypt + JWT |
| RF03 | Mapa com spots e posição | Must | Feito | Mapa escuro CARTO Dark Matter (dados OpenStreetMap); a posição só aparece se o utilizador permitir a localização |
| RF04 | Filtros por tipo, preço, zona e classificação | Must | **Feito** | Pesquisa por nome; filtros com várias opções ao mesmo tempo (tipo, zona, preço) e classificação mínima |
| RF05 | Ficha do spot | Must | **Feito** | Foto, hora de fecho, médias por critério (ambiente, música, preço, serviço), bebidas mais bem avaliadas, pessoas lá agora |
| RF06–07 | Check-in por QR e por GPS (100 m) | Must | Feito | GPS mostra só os 5 spots mais perto, com a distância; validação no servidor (Haversine, raio e precisão de 100 m) |
| RF08 | Avaliar spot após check-in | Must | **Feito** | 4 critérios de 1 a 5 + comentário; 1 avaliação por visita (403 sem check-in, 409 repetida); botão "Já avaliaste" |
| RF09 | Registar bebidas a partir do catálogo | Must | **Feito** | 4 botões (Cerveja, Vinho, Cocktail, Água) que abrem um balão com as fotos das bebidas dessa categoria |
| RF10 | Estimativa e hora abaixo de 0,5 g/L | Must | Feito (**melhorado**) | Widmark com absorção ao longo de 1 h; hora abaixo do limite calculada pelo **método da bisseção** (precisão de 1 min); gráfico sempre visível |
| RF11 | Aviso "Não conduzas" e atalho para transporte | Must | **Feito** | A partir de 0,5 g/L: aviso e botão "Pedir transporte para casa" (abre a Uber com a localização atual) |
| RF12–14 | Chat efémero, denúncias e bloqueios | Should | **Não feito** | As tabelas `mensagem`, `denuncia` e `bloqueio` existem na BD com dados de exemplo; o Socket.io está instalado mas não ligado |
| RF15 | Avaliar cocktails/bebidas | Should | **Feito** | Ao registar uma bebida que está na carta do spot onde há check-in, abre um painel para a avaliar (1–5 estrelas + comentário). O servidor confirma a carta (403) e não deixa repetir (409) |
| RF16 | Histórico | Could | **Feito** | No perfil: histórico de noites (início, fim, n.º de bebidas) e spots visitados (n.º de visitas, última visita) |
| RF17 | Eliminar conta (RGPD) | Must | **Feito** | Exportar os dados em JSON e eliminar a conta com confirmação (`ON DELETE CASCADE`) |
| RF18 | Spots em alta | Could | **Feito** | Botão com uma chama no mapa, com o número de spots com gente; lista do mais cheio para o menos cheio (check-ins ativos) |

## 3. Requisitos não funcionais (evidências)

| ID | Evidência |
|---|---|
| RNF01 Usabilidade | Modo escuro em toda a app; adicionar bebida em 2 toques (botão da categoria + foto da bebida) |
| RNF02 Desempenho | API: mediana 86 ms e p95 399 ms nos 51 testes (objetivo < 500 ms p95 cumprido). O 1.º pedido depois de o Render adormecer demora ~1–2 s (plano gratuito) |
| RNF03 Segurança | HTTPS no Render; bcrypt; JWT com expiração (`JWT_EXPIRES_IN`); validação de todas as entradas no servidor (ver os casos 400/401/403/409 nos testes); BD com SSL; segredos só no `.env` (fora do Git) |
| RNF04 Privacidade | Interruptor da localização no perfil, guardado no telemóvel; peso e sexo opcionais; noite privada; exportar e eliminar conta |
| RNF05 Arquitetura | MVC na app e no servidor (routes → middleware → controllers → models) |
| RNF06 Compatibilidade | Testado em dispositivos físicos: iPhone 14 Pro Max com iOS 26.6.2 e um telemóvel Android (13/12/2026, APK do GitHub Actions) **[A CONFIRMAR: modelo e versão do Android]** |
| RNF07 Dados | MySQL relacional; utilizadores fictícios; os spots passaram a ser **reais** (nomes e coordenadas do OpenStreetMap), com cartas, preços e horários fictícios — diferença em relação à proposta, a justificar |
| RNF08 Manutenção | GitHub com README, `api.md` (formato Bocoup), testes das rotas, problemas conhecidos; branches `main`/`dev` + features |

## 4. O que mudou desde a versão alfa (para a secção "Estado da versão final")

**Novas funcionalidades:** ficha do spot (RF05), avaliar spot (RF08), escolher a bebida com fotos (RF09), atalho para transporte (RF11), avaliar bebidas (RF15), histórico (RF16), exportar/eliminar conta (RF17), spots em alta (RF18), filtros por zona e classificação (RF04), perfil completo (peso, sexo, email, localização).

**Matemática Discreta:** a estimativa passou a ter absorção gradual (1 h) e a hora abaixo de 0,5 g/L é encontrada pelo método da bisseção (a função deixou de ter fórmula fechada).

**Bases de Dados:** a BD passou para a convenção de nomes da UC (prefixos `uti_`, `spo_`, `che_`…); dados novos com 31 spots reais; BD alojada no Aiven. Documentação em `Documentos/contexto_bd.md` e `database/README.md`.

**Infraestrutura:** API no Render e BD no Aiven, por isso a app funciona fora da rede local; `.env` com `API_URL` e `CARTO_KEY`.

**Design:** mapa escuro, logótipo "spotted" com néon, cabeçalho comum em todos os ecrãs, fotos dos spots e das bebidas (licenças Creative Commons em `app/assets/images/CREDITOS_FOTOS.md`), painéis em baixo e balão com efeito de vidro.

**Problemas resolvidos** (de `Documentos/problemas-conhecidos.md`): N1, N2, N5, N6, N7 (a noite fecha sozinha 6 h depois da última bebida), N9, A3–A6, O1–O4.

**Problemas que continuam:** N3 (não se apaga um consumo), N4 (sem aviso para valores absurdos), N8 (modelo simples), A2 (validação de email fraca), O5 (consumo sem spot), O6 (Q3/Q6 ignoram o checkout), O7 (sem botão "Terminar noite").

## 5. Diferenças em relação ao que foi prometido no intermédio

- **Chat com denúncias (RF12–14) não foi feito.** Prioridade dada aos Must e às avaliações.
- **Média bayesiana:** só existe na consulta Q2 do `queries.sql`; a app mostra a média simples.
- **Dicionário de Dados / BD Report:** entregues num relatório à parte para Bases de Dados (já existe). Aqui basta referi-lo; a base está em `Documentos/contexto_bd.md`.
- **Testes de usabilidade** (`Spotted/06_Dados_Investigacao/interfaces-fase2-testes-usabilidade.pdf`, entregue a 10/12): feitos com **3 participantes** sobre o **protótipo Figma** (9 ecrãs), por walkthrough, think aloud e gravação de ecrã. Só o P1 respondeu ao SUS: **92,5/100**. Problema principal (U1): a entrada para avaliar o spot (menu ⋮ do chat) não se encontrava — 2 dos 3 participantes procuraram avaliar no campo de mensagem. **Na app final, "Avaliar" é um botão visível na ficha do spot depois do check-in**, o que responde a este problema. Limitações apontadas no próprio relatório: só 1 SUS, gravações sem som, um participante viu o caminho ideal. Usar só o que está no relatório.
- **Bisseção validada à mão:** feita agora — ver o exemplo resolvido na secção 9 (pode ir como anexo do relatório).
- **Poster, vídeo e manual do utilizador:** feitos (`Spotted/05_Artefactos/`, `Spotted/03_Videos/demonstracao.mp4`, `Documentos/manual-utilizador.md`). **Slides: por fazer.**

## 6. Guiões de teste (atualizar a secção 6)

Os guiões do intermédio continuam válidos, com estas mudanças:
- **CU1:** a pesquisa "Lua"/Terraço Lua Nova já não existe (os spots são reais). Usar por exemplo pesquisar "Musicbox" ou filtrar Cais do Sodré + Discoteca. No GPS aparecem os 5 spots mais perto.
- **CU2:** o peso e o sexo já se põem no perfil; a bebida escolhe-se no balão com fotos; com ≥ 0,5 g/L aparece o botão de transporte; se houver check-in num spot com essa bebida na carta, abre a avaliação da bebida.
- **Novo CU4 — avaliar o spot:** fazer check-in → abrir a ficha → "Avaliar" → 4 critérios → a média da ficha muda.

## 7. Planeamento real (atualizar 8.1 e o Gantt)

| Período | Feito (pelas datas dos commits) |
|---|---|
| 07–20/11 (S4) | Check-in na app ligado, perfil (peso, sexo), problemas da alfa corrigidos |
| 23/11–04/12 (S5) | Ficha do spot (RF05), avaliar spot (RF08), RF17, bisseção, convenção da BD, Aiven |
| 05–12/12 (S6) | Diálogos, BD na convenção em produção, design final, RF09, RF11, RF15, RF16, RF18, testes da API, documentação |

Poster, vídeo e manual: feitos (dezembro de 2026). Slides: por fazer. Testes de usabilidade: ver as datas no relatório de Interfaces.

## 8. Equipa

| Nome | N.º | Área principal |
|---|---|---|
| José Caeiro | 20231048 | Gestão de projeto, API Node.js e alojamento, Base de Dados, Matemática Discreta |
| Martim Perfeito | 20251863 | App Flutter, gestão e relatórios, pesquisa, mockups e testes de usabilidade, Base de Dados, Matemática Discreta |
| Ivanildo Durão | 20252389 | Apoio na app Flutter e nos relatórios |

## 9. Exemplo resolvido à mão: estimativa e bisseção (Matemática Discreta)

Replica exatamente o `app/lib/utils/bac_calculador.dart`. Os valores foram confirmados com um script que faz as mesmas contas.

**Modelo.** Para cada bebida, gramas de álcool = volume (ml) × teor (%) / 100 × 0,789 (densidade do etanol). Cada bebida é absorvida de forma linear durante 1 h. A taxa no instante $t$ é

$$
\text{BAC}(t) = \max\left(0,\ \frac{G_{abs}(t)}{r \cdot P} - \beta \cdot h(t)\right)
$$

com $G_{abs}(t)$ os gramas já absorvidos, $r$ = 0,68 (M) ou 0,55 (F), $P$ o peso em kg, $\beta$ = 0,15 g/L por hora e $h(t)$ as horas desde a primeira bebida.

**Dados (noite fictícia).** Ricardo, sexo M, 75 kg → $r \cdot P = 0{,}68 \times 75 = 51$.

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
- Início do intervalo: $a$ = 01:00 (fim da absorção, taxa 0,709 > 0,5).
- Fim do intervalo: $b$ = $a$ + ⌈0,709 / 0,15 × 60⌉ + 1 min = 05:45 (aí a taxa já é 0).
- Em cada passo calcula-se a taxa no meio; se ainda está acima de 0,5, a resposta está à direita ($a$ = meio); senão, à esquerda ($b$ = meio). Pára quando o intervalo tem menos de 1 minuto.

| Passo | $a$ | $b$ | Meio | BAC(meio) | Decisão |
|---|---|---|---|---|---|
| 1 | 01:00:00 | 05:45:00 | 03:22:30 | 0,3524 | abaixo → $b$ = meio |
| 2 | 01:00:00 | 03:22:30 | 02:11:15 | 0,5306 | acima → $a$ = meio |
| 3 | 02:11:15 | 03:22:30 | 02:46:52 | 0,4415 | abaixo → $b$ = meio |
| 4 | 02:11:15 | 02:46:52 | 02:29:03 | 0,4861 | abaixo → $b$ = meio |
| 5 | 02:11:15 | 02:29:03 | 02:20:09 | 0,5083 | acima → $a$ = meio |
| 6 | 02:20:09 | 02:29:03 | 02:24:36 | 0,4972 | abaixo → $b$ = meio |
| 7 | 02:20:09 | 02:24:36 | 02:22:22 | 0,5028 | acima → $a$ = meio |
| 8 | 02:22:22 | 02:24:36 | 02:23:29 | 0,49998 | abaixo → $b$ = meio |
| 9 | 02:22:22 | 02:23:29 | 02:22:55 | 0,5014 | acima → $a$ = meio |

Resultado: **02:23:29** (intervalo final de 34 s).

Exemplo de uma linha feita à mão (passo 2): às 02:11:15 já tudo foi absorvido e passaram 3,1875 h desde as 23:00, logo BAC = 51,443 / 51 − 0,15 × 3,1875 = 1,0087 − 0,4781 = 0,5306.

**Número de passos.** O intervalo inicial tem 4 h 45 min = 285 min. Cada passo corta-o ao meio, por isso são precisos ⌈log₂(285)⌉ = **9 passos** para ficar abaixo de 1 minuto — o que bate com a tabela.

**Validação.** Depois das 01:00 a taxa é uma reta, por isso aqui há solução exata:
$1{,}0087 - 0{,}15\,h = 0{,}5 \Rightarrow h = 3{,}3912$ h → 23:00 + 3 h 23 min 28 s = **02:23:28**.
A bisseção dá 02:23:29: diferença de **menos de 1 segundo**, dentro da precisão pedida (1 minuto). A bisseção é usada porque, com várias bebidas ainda a ser absorvidas, a taxa deixa de ser uma reta e já não há uma fórmula simples para a hora.

