# Contexto da base de dados: Spotted (g09)

Junta toda a informação sobre a BD do projeto para escrever o relatório. Gerado a 24/11/2026 e atualizado a 12/12/2026 a partir da branch `main`, depois da migração para a convenção e da troca dos dados de exemplo por spots reais.

---

## 1. Scripts da convenção

### 1.1 Ficheiros

| Caminho | Segue a convenção? | Notas |
|---|---|---|
| `database/create.sql` | ✅ **Sim** | Prefixo de 3 letras por tabela, PK `<pref>_id`, FK `<pref>_<pref>_id`, chaves estrangeiras no fim com `alter table … add constraint <tabela>_fk_<tabela>`. Segue o modelo da UC (`students27-creates-full.sql`). Apaga e cria a BD `spotted`. |
| `database/populate.sql` | ✅ **Sim** | 31 spots reais de Lisboa e 23 utilizadores fictícios, com check-ins, avaliações, noites, consumos e mensagens. |
| `database/queries.sql` | ✅ **Sim** | Consultas Q1–Q7 com os nomes da convenção. |

Os antigos `create_convencao.sql` e `populate_convencao.sql` passaram a ser o `create.sql` e o `populate.sql` (commit `58a4bd6`). A versão sem prefixos deixou de existir. É a BD que a API usa, em desenvolvimento e no Aiven.

### 1.2 Scripts

Os scripts não são copiados aqui, para não ficarem duas versões diferentes. Estão em:

- [`database/create.sql`](../database/create.sql) — cria a BD `spotted` e as 14 tabelas;
- [`database/populate.sql`](../database/populate.sql) — dados de exemplo (436 linhas, ver a secção 5);
- [`database/queries.sql`](../database/queries.sql) — consultas Q1–Q7 (ver a secção 6).

---

## 2. Contexto do projeto

| | |
|---|---|
| **Projeto** | Spotted, Projeto Multidisciplinar Mobile, grupo g09 |
| **Instituição** | Universidade Europeia, IADE. Licenciatura em Engenharia Informática, 2.º ano, 2026/2027 |
| **Elementos** | José Caeiro (20231048), Ivanildo Durão (20252389), Martim Perfeito (20251863) |
| **SGBD** | **MySQL 8** no Aiven (BD usada pela API online, no Render); em desenvolvimento também o MySQL 9.2 do Homebrew. MySQL Workbench, `utf8mb4` |
| **Arquitetura** | App Flutter → API REST Node.js/Express (MVC) → MySQL |
| **Fontes** | `Documentos/g09-proposta-v1.md`, `Documentos/g09-relatorio-intermedio.md`, `database/*.sql`, `server/src/models/*.js` |

**Tema.** A Spotted é uma app móvel para a vida noturna de Lisboa:
- mostra num mapa os *spots* (bares, discotecas, rooftops);
- deixa o utilizador fazer **check-in** no local, por código QR ou por GPS;
- deixa **avaliar** o spot e os cocktails;
- tem um **chat** com quem está no mesmo sítio;
- tem um **contador de bebidas** que estima a taxa de álcool no sangue (fórmula de Widmark) e avisa quando o utilizador não deve conduzir.

**Objetivo da BD** (proposta, secção 7.2, "Bases de Dados"):
- o modelo ER e o MySQL, com utilizadores, spots, check-ins, avaliações, catálogo de bebidas, noites, consumos e mensagens;
- consultas como "top 5 spots por critério e zona" e "cocktail mais bem avaliado por spot";
- RNF07: "base de dados MySQL relacional; todos os spots e utilizadores são fictícios".

**Ideias centrais do modelo** (proposta, secção 7.6):
- O **check-in** é a entidade central. Liga o utilizador ao spot, e só com ele se pode **avaliar** (avaliação verificada) e entrar no **chat**. Um check-in está ativo quando `che_terminado_em IS NULL` e foi feito nas últimas 4 horas.
- A **noite** agrupa os **consumos** de uma saída. É **privada** e não depende do check-in.
- A **bebida_spot** é a carta de cada spot. Permite avaliar "o Mojito do spot X" e não apenas "o Mojito".
- **Mensagens efémeras:** são apagadas às 06:00. As **denúncias** guardam uma cópia do texto para moderação.
- **RGPD:** idade ≥ 18 (validada na API), `uti_aceitou_rgpd_em`, peso e sexo opcionais, e `ON DELETE CASCADE` a partir do utilizador, para a eliminação de conta (RF17).

---

## 3. Resumo do schema, tabela a tabela

Legenda: **PK** chave primária · **FK** chave estrangeira · **UQ** único · **AI** auto_increment · NN = NOT NULL.

### 3.1 `utilizador` (uti)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| uti_id | INT UNSIGNED | NN | AI | **PK** |
| uti_nome | VARCHAR(80) | NN | | |
| uti_email | VARCHAR(120) | NN | | **UQ** |
| uti_password_hash | CHAR(60) | NN | | hash bcrypt |
| uti_data_nascimento | DATE | NN | | ≥ 18 anos validado na API |
| uti_peso_kg | DECIMAL(5,1) | NULL | | CHECK `utilizador_chk_peso`: NULL ou 30–300 |
| uti_sexo | ENUM('M','F') | NULL | | |
| uti_aceitou_rgpd_em | DATETIME | NN | | |
| uti_criado_em | DATETIME | NN | CURRENT_TIMESTAMP | |

### 3.2 `zona` (zon)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| zon_id | INT UNSIGNED | NN | AI | **PK** |
| zon_nome | VARCHAR(60) | NN | | **UQ** |

### 3.3 `tipo_spot` (tip)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| tip_id | TINYINT UNSIGNED | NN | AI | **PK** |
| tip_nome | VARCHAR(30) | NN | | **UQ** |

### 3.4 `spot` (spo)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| spo_id | INT UNSIGNED | NN | AI | **PK** |
| spo_nome | VARCHAR(100) | NN | | |
| spo_descricao | VARCHAR(500) | NULL | | |
| spo_morada | VARCHAR(200) | NN | | |
| spo_latitude | DECIMAL(9,6) | NN | | |
| spo_longitude | DECIMAL(9,6) | NN | | |
| spo_nivel_preco | TINYINT UNSIGNED | NN | | CHECK `spot_chk_preco`: 1–4 |
| spo_hora_abertura | TIME | NULL | | |
| spo_hora_fecho | TIME | NULL | | pode ser < abertura (passa da meia-noite) |
| spo_codigo_qr | CHAR(36) | NN | | **UQ** (UUID do QR) |
| spo_zon_id | INT UNSIGNED | NN | | **FK** → zona(zon_id), NO ACTION |
| spo_tip_id | TINYINT UNSIGNED | NN | | **FK** → tipo_spot(tip_id), NO ACTION |

### 3.5 `checkin` (che)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| che_id | INT UNSIGNED | NN | AI | **PK** |
| che_uti_id | INT UNSIGNED | NN | | **FK** → utilizador(uti_id), ON DELETE CASCADE |
| che_spo_id | INT UNSIGNED | NN | | **FK** → spot(spo_id), NO ACTION |
| che_metodo | ENUM('QR','GPS') | NN | | |
| che_feito_em | DATETIME | NN | CURRENT_TIMESTAMP | |
| che_terminado_em | DATETIME | NULL | | NULL = ativo |

Índice: `checkin_idx_spot_data (che_spo_id, che_feito_em)`.

### 3.6 `avaliacao_spot` (avs)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| avs_id | INT UNSIGNED | NN | AI | **PK** |
| avs_che_id | INT UNSIGNED | NN | | **UQ** + **FK** → checkin(che_id), ON DELETE CASCADE (1 avaliação por check-in) |
| avs_ambiente | TINYINT UNSIGNED | NN | | 1–5 |
| avs_musica | TINYINT UNSIGNED | NN | | 1–5 |
| avs_preco | TINYINT UNSIGNED | NN | | 1–5 |
| avs_servico | TINYINT UNSIGNED | NN | | 1–5 |
| avs_comentario | VARCHAR(500) | NULL | | |
| avs_criada_em | DATETIME | NN | CURRENT_TIMESTAMP | |

CHECK `avaliacao_spot_chk_notas`: as 4 notas entre 1 e 5.

### 3.7 `bebida` (beb)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| beb_id | INT UNSIGNED | NN | AI | **PK** |
| beb_nome | VARCHAR(80) | NN | | |
| beb_categoria | ENUM('Cerveja','Vinho','Cocktail','Shot','Destilado','Sem alcool') | NN | | |
| beb_volume_ml | SMALLINT UNSIGNED | NN | | |
| beb_teor_alcool | DECIMAL(4,1) | NN | | CHECK `bebida_chk_teor`: 0–80 (% vol.) |

### 3.8 `bebida_spot` (bsp): carta do spot
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| bsp_id | INT UNSIGNED | NN | AI | **PK** |
| bsp_spo_id | INT UNSIGNED | NN | | **FK** → spot(spo_id), ON DELETE CASCADE |
| bsp_beb_id | INT UNSIGNED | NN | | **FK** → bebida(beb_id), NO ACTION |
| bsp_nome_na_carta | VARCHAR(80) | NULL | | ex.: "Mojito da Casa" |
| bsp_preco_eur | DECIMAL(5,2) | NULL | | |

UNIQUE `bebida_spot_uq (bsp_spo_id, bsp_beb_id, bsp_nome_na_carta)`.

### 3.9 `avaliacao_bebida` (avb)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| avb_id | INT UNSIGNED | NN | AI | **PK** |
| avb_che_id | INT UNSIGNED | NN | | **FK** → checkin(che_id), ON DELETE CASCADE |
| avb_bsp_id | INT UNSIGNED | NN | | **FK** → bebida_spot(bsp_id), ON DELETE CASCADE |
| avb_nota | TINYINT UNSIGNED | NN | | CHECK `avaliacao_bebida_chk_nota`: 1–5 |
| avb_comentario | VARCHAR(300) | NULL | | |
| avb_criada_em | DATETIME | NN | CURRENT_TIMESTAMP | |

UNIQUE `avaliacao_bebida_uq (avb_che_id, avb_bsp_id)`: cada bebida só é avaliada uma vez por check-in.

### 3.10 `noite` (noi)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| noi_id | INT UNSIGNED | NN | AI | **PK** |
| noi_uti_id | INT UNSIGNED | NN | | **FK** → utilizador(uti_id), ON DELETE CASCADE |
| noi_iniciada_em | DATETIME | NN | CURRENT_TIMESTAMP | |
| noi_terminada_em | DATETIME | NULL | | NULL = noite ativa |

### 3.11 `consumo` (con)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| con_id | INT UNSIGNED | NN | AI | **PK** |
| con_noi_id | INT UNSIGNED | NN | | **FK** → noite(noi_id), ON DELETE CASCADE |
| con_beb_id | INT UNSIGNED | NN | | **FK** → bebida(beb_id), NO ACTION |
| con_spo_id | INT UNSIGNED | NULL | | **FK** → spot(spo_id), ON DELETE SET NULL (onde bebeu, opcional) |
| con_consumido_em | DATETIME | NN | CURRENT_TIMESTAMP | |

### 3.12 `mensagem` (men): chat do spot
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| men_id | BIGINT UNSIGNED | NN | AI | **PK** |
| men_spo_id | INT UNSIGNED | NN | | **FK** → spot(spo_id), ON DELETE CASCADE |
| men_uti_id | INT UNSIGNED | NN | | **FK** → utilizador(uti_id), ON DELETE CASCADE |
| men_texto | VARCHAR(500) | NN | | |
| men_enviada_em | DATETIME | NN | CURRENT_TIMESTAMP | |

Índice: `mensagem_idx_spot_data (men_spo_id, men_enviada_em)`.

### 3.13 `denuncia` (den)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| den_id | INT UNSIGNED | NN | AI | **PK** |
| den_men_id | BIGINT UNSIGNED | NULL | | **FK** → mensagem(men_id), ON DELETE SET NULL (a mensagem expira) |
| den_uti_id_denunciante | INT UNSIGNED | NN | | **FK** → utilizador(uti_id), ON DELETE CASCADE |
| den_uti_id_denunciado | INT UNSIGNED | NN | | **FK** → utilizador(uti_id), ON DELETE CASCADE |
| den_texto_copia | VARCHAR(500) | NN | | cópia para moderação |
| den_motivo | VARCHAR(200) | NULL | | |
| den_criada_em | DATETIME | NN | CURRENT_TIMESTAMP | |

### 3.14 `bloqueio` (blo)
| Coluna | Tipo | Null | Default | Chaves / restrições |
|---|---|---|---|---|
| blo_uti_id | INT UNSIGNED | NN | | **PK** (composta) + **FK** → utilizador(uti_id), CASCADE |
| blo_uti_id_bloqueado | INT UNSIGNED | NN | | **PK** (composta) + **FK** → utilizador(uti_id), CASCADE |
| blo_criado_em | DATETIME | NN | CURRENT_TIMESTAMP | |

CHECK `bloqueio_chk_diferentes`: ninguém se pode bloquear a si próprio.

**Totais:** 14 tabelas, 20 chaves estrangeiras, 6 CHECK, 7 UNIQUE (5 de coluna e 2 compostos), 2 índices secundários. Não há views, triggers nem procedures.

---

## 4. Relações (para o Modelo ER)

| # | Entidade A | Entidade B | Cardinalidade | Via (FK) | Participação | Notas |
|---|---|---|---|---|---|---|
| R1 | zona | spot | 1:N | spot.spo_zon_id | spot obrigatória | cada spot pertence a uma zona |
| R2 | tipo_spot | spot | 1:N | spot.spo_tip_id | spot obrigatória | |
| R3 | utilizador | checkin | 1:N | checkin.che_uti_id | checkin obrigatória | |
| R4 | spot | checkin | 1:N | checkin.che_spo_id | checkin obrigatória | |
| — | **utilizador ↔ spot** | | **N:M** | **`checkin`** (associativa com atributos: método, feito_em, terminado_em) | | "visitou / está em" |
| R5 | checkin | avaliacao_spot | **1:0..1** | avaliacao_spot.avs_che_id (**UNIQUE**) | avaliação opcional | uma avaliação por visita |
| R6 | spot | bebida_spot | 1:N | bebida_spot.bsp_spo_id | | |
| R7 | bebida | bebida_spot | 1:N | bebida_spot.bsp_beb_id | | |
| — | **spot ↔ bebida** | | **N:M** | **`bebida_spot`** (associativa com atributos: nome_na_carta, preco_eur) | | a carta |
| R8 | checkin | avaliacao_bebida | 1:N | avaliacao_bebida.avb_che_id | | |
| R9 | bebida_spot | avaliacao_bebida | 1:N | avaliacao_bebida.avb_bsp_id | | |
| — | **checkin ↔ bebida_spot** | | **N:M** | **`avaliacao_bebida`** (associativa com atributos: nota, comentário; UNIQUE no par) | | |
| R10 | utilizador | noite | 1:N | noite.noi_uti_id | noite obrigatória | |
| R11 | noite | consumo | 1:N | consumo.con_noi_id | consumo obrigatória | |
| R12 | bebida | consumo | 1:N | consumo.con_beb_id | consumo obrigatória | |
| R13 | spot | consumo | 1:N | consumo.con_spo_id | **opcional** (NULL) | |
| — | **noite ↔ bebida** | | **N:M** | **`consumo`** (associativa com atributos: consumido_em, spot opcional) | | o mesmo par pode repetir-se |
| R14 | spot | mensagem | 1:N | mensagem.men_spo_id | | |
| R15 | utilizador | mensagem | 1:N | mensagem.men_uti_id | | autor |
| R16 | mensagem | denuncia | 1:N | denuncia.den_men_id | **opcional** (NULL) | |
| R17 | utilizador | denuncia | 1:N (papel *denunciante*) | denuncia.den_uti_id_denunciante | | auto-relação via denuncia |
| R18 | utilizador | denuncia | 1:N (papel *denunciado*) | denuncia.den_uti_id_denunciado | | |
| — | **utilizador ↔ utilizador** | | **N:M recursiva** | **`bloqueio`** (associativa, PK composta, papéis *quem bloqueia* / *bloqueado*) | | CHECK impede A=A |

**Para desenhar:**
- **Entidades fortes:** utilizador, zona, tipo_spot, spot, bebida, noite, mensagem.
- **Associativas com atributos:** checkin, bebida_spot, consumo, avaliacao_bebida, bloqueio.
- **Dependentes:** avaliacao_spot (de checkin) e denuncia.

---

## 5. Dados

### 5.1 Linhas por tabela (`populate.sql`)

| Ordem | Tabela | Linhas | Depende de |
|---|---|---|---|
| 1 | zona | 12 | — |
| 2 | tipo_spot | 6 | — |
| 3 | spot | 31 | zona, tipo_spot |
| 4 | utilizador | 23 | — |
| 5 | bebida | 14 | — |
| 6 | bebida_spot | 91 | spot, bebida |
| 7 | checkin | 50 | utilizador, spot |
| 8 | avaliacao_spot | 49 | checkin |
| 9 | avaliacao_bebida | 18 | checkin, bebida_spot |
| 10 | noite | 36 | utilizador |
| 11 | consumo | 97 | noite, bebida, spot |
| 12 | mensagem | 7 | spot, utilizador |
| 13 | denuncia | 1 | mensagem, utilizador |
| 14 | bloqueio | 1 | utilizador |
| | **Total** | **436** | |

Um `INSERT` por tabela (14 no total). A ordem respeita as dependências das chaves estrangeiras: primeiro as tabelas sem FK, depois as que dependem delas.

### 5.2 O que os dados representam (guia de dados)

- **12 zonas** de Lisboa: Bairro Alto, Cais do Sodré, Príncipe Real, Santos, Intendente, Chiado, Baixa, Graça, Santa Apolónia, Alcântara, Avenida e Parque das Nações.
- **6 tipos:** Bar, Discoteca, Rooftop, Bar de cocktails, Tasca e Música ao vivo.
- **31 spots reais**, com nome, morada e coordenadas reais (OpenStreetMap). As descrições, cartas, preços e horários são fictícios.
  - Por zona: Cais do Sodré 8, Bairro Alto 7, Príncipe Real 3, Avenida, Chiado, Santos e Parque das Nações 2 cada, e as restantes 1 cada.
  - Por tipo: Bar 8, Música ao vivo 7, Discoteca 6, Bar de cocktails 4, Rooftop 3 e Tasca 3.
  - Por preço: € 8, €€ 14, €€€ 6 e €€€€ 3.
  - Inclui o **Bar do Oriente Green Campus** (Parque das Nações), o campus do IADE.
  - Exemplos: Lux Frágil, Musicbox, Pensão Amor, Park, Village Underground, A Ginjinha, Hot Clube de Portugal, B.Leza.
- **23 utilizadores fictícios** (11 F, 11 M e 1 sem sexo nem peso indicados, para testar os campos opcionais), nascidos entre 1993 e 2008. Os primeiros três são as personas da proposta (Inês, Lukas e Ricardo). Emails `nome@exemplo.pt`. Todos têm a palavra-passe `Spotted2026!`, guardada como hash bcrypt.
- **14 bebidas no catálogo** (5 cocktails, 2 cervejas, 2 vinhos, 2 shots, 2 sem álcool e 1 destilado), com volume e teor alcoólico, e **91 entradas nas cartas** dos spots, 16 delas com nome próprio (ex.: "Mojito da Casa").
- **Atividade entre 02/10 e 29/11/2026:**
  - 50 check-ins (27 por QR e 23 por GPS), todos já terminados;
  - 49 avaliações de spots e 18 avaliações de bebidas;
  - 36 noites terminadas, com 97 consumos, todos ligados ao spot onde foram feitos;
  - 7 mensagens de chat, 1 denúncia (com a cópia do texto) e 1 bloqueio entre os mesmos dois utilizadores.

---

## 6. Extras

| Tipo | Existe? | Onde / notas |
|---|---|---|
| **Diagrama ER / domínio** | Só referenciado | A proposta (secção 7.6) usa `Documentos/img/dominio.png`, mas a imagem **não está no repositório** (`Documentos/img/` só tem `.gitkeep`). O relatório intermédio (secção 7.4) tem um **diagrama de classes em Mermaid**, em `Documentos/g09-relatorio-intermedio.md` (na `dev`). |
| **Views** | ❌ Não | |
| **Triggers** | ❌ Não | A limpeza das mensagens às 06:00 está prevista como tarefa no servidor (Q7) e não como trigger ou event. |
| **Procedures / functions** | ❌ Não | |
| **Queries de exemplo** | ✅ | `database/queries.sql`, com 7 consultas e os nomes da convenção (resumo abaixo). Na app, as consultas reais estão em `server/src/models/*.model.js`. |
| **Enunciado** | ❌ Não está no repositório | O mais parecido é a proposta (`Documentos/g09-proposta-v1.md` / `.pdf`), secções 7.2 e 7.5 (RNF07). O exemplo da convenção é `students27-creates-full.sql`, que está fora do repositório (em Downloads). |
| **README da convenção** | ✅ | `database/README.md`: regras, prefixos, correspondência de nomes antigos e novos, e avisos. |
| **Documentação da API** | ✅ | `Documentos/api.md` |

**Consultas de `queries.sql`:**
- **Q1:** spots de uma zona, com média global e número de avaliações.
- **Q2:** top 5 de spots por **média bayesiana** (CTE, C = 5).
- **Q3:** pessoas com check-in nas últimas 4 horas, por spot.
- **Q4:** cocktail mais bem avaliado em cada spot (função de janela `RANK() OVER (PARTITION BY …)`).
- **Q5:** gramas de álcool por consumo (volume × teor × 0,789).
- **Q6:** o utilizador tem check-in ativo? (acesso ao chat).
- **Q7:** `DELETE` das mensagens expiradas (comentado).

---

## 7. Inconsistências encontradas

**Integridade e dados**
1. ✅ **O `create.sql` e o `populate.sql` correm sem erros.** Foram testados numa BD separada no Aiven (`spotted_conv`) e depois usados para recriar a BD `spotted` que a API usa. Todas as rotas da API foram testadas sobre ela, incluindo a eliminação de conta em cascata.
2. ⚠️ **A BD não garante que o spot da bebida avaliada é o spot do check-in.** Nada no esquema impede que um check-in no spot A avalie uma bebida da carta do spot B. Isso fica a cargo da API: a rota `POST /checkins/:id/avaliacoes-bebida` (RF15) confirma que a bebida está na carta do spot do check-in. O `consumo.con_spo_id` também não é comparado com nenhum check-in, e a API ainda o deixa a `NULL` nos consumos novos.
3. ℹ️ **Não há nenhuma noite ativa nos dados de exemplo.** Todas as noites e check-ins já terminaram. As noites ativas são criadas pela app ao registar a primeira bebida, e o servidor fecha-as sozinho ao fim de 6 horas sem bebidas.

**Scripts**

4. ⚠️ **Q3 e Q6 não usam `che_terminado_em`.** Consideram ativo qualquer check-in das últimas 4 horas, mesmo que o utilizador já tenha feito checkout. O servidor (`checkin.model.js`) usa a regra completa: `che_terminado_em IS NULL` e nas últimas 4 horas.
5. ⚠️ **A Q4 filtra `beb_categoria = 'Cocktail'`.** A ficha do spot na app mostra todas as bebidas avaliadas (ex.: Sangria), não só cocktails.
6. ℹ️ **O `queries.sql` mantém as palavras-chave em maiúsculas**, ao contrário do `create.sql` e do `populate.sql`, que estão em minúsculas.

**Diferenças em relação ao exemplo da UC**

7. ℹ️ **`bloqueio` não tem `blo_id`.** Mantém a PK composta do original, enquanto no exemplo todas as tabelas têm `<pref>_id`.
8. ℹ️ **O `ON DELETE` não é sempre `NO ACTION`,** como no exemplo. Mantêm-se o `CASCADE` e o `SET NULL` do original, porque a eliminação de conta (RF17) depende deles.
9. ℹ️ **Os tipos das chaves são `INT UNSIGNED`/`TINYINT`/`BIGINT`**, e não `int`, para ficarem iguais à BD real.

**Documentação**

10. ⚠️ **As imagens referidas na proposta não estão no repositório:** `dominio.png`, `arquitetura.png`, os mockups e outras.
11. ℹ️ **O relatório intermédio (secção 7.7) diz que** "o Dicionário de Dados, o Guia de Dados e o BD Report são entregues mais tarde". É o que este documento vai alimentar.
