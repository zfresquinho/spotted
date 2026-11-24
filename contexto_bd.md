# Contexto da base de dados: Spotted (g09)

Junta toda a informação sobre a BD do projeto para escrever o relatório. Os scripts estão copiados tal como estão no repositório, sem alterações. Foi gerado a partir da branch `featue/database` a 24/11/2026.

---

## 1. Scripts da convenção

### 1.1 Candidatos encontrados

| Caminho | Branch | Segue a convenção? | Notas |
|---|---|---|---|
| `database/create_convencao.sql` | `featue/database` | ✅ **Sim** | Prefixo de 3 letras por tabela, PK `<pref>_id`, FK `<pref>_<pref>_id`, chaves estrangeiras no fim com `alter table … add constraint <tabela>_fk_<tabela>`. Segue o modelo da UC (`students27-creates-full.sql`). |
| `database/populate_convencao.sql` | `featue/database` | ✅ **Sim** | Mesmos dados do `populate.sql`, com os nomes da convenção. |
| `database/create.sql` | `dev`, `feature/*` | ❌ Não | Versão usada pela API. Nomes sem prefixo (`id_utilizador`, `nome`…), FK dentro do `CREATE TABLE`. |
| `database/populate.sql` | `dev`, `feature/*` | ❌ Não | Dados para o `create.sql` acima. |
| `database/create.sql` | `featue/database` | ❌ Não, e **está partido** | Versão antiga, só com a tabela `utilizador` meio convertida (`ut_…`). Ver a secção 7. |
| `database/queries.sql` | todas | ❌ Não | Consultas de exemplo com os nomes antigos. |

**Os scripts a usar no relatório são `create_convencao.sql` e `populate_convencao.sql`.** São os únicos que seguem a convenção do professor, e têm a mesma estrutura e os mesmos dados da BD real (versão da `dev`, já com `terminado_em` no check-in).

### 1.2 CREATE: `database/create_convencao.sql`

```sql
-- =============================================================
-- Prefixos:
--   utilizador uti · zona zon · tipo_spot tip · spot spo · checkin che
--   avaliacao_spot avs · bebida beb · bebida_spot bsp · avaliacao_bebida avb
--   noite noi · consumo con · mensagem men · denuncia den · bloqueio blo
-- =============================================================

create table utilizador (
					uti_id int unsigned not null auto_increment,
					uti_nome varchar(80) not null,					#nome do utilizador
					uti_email varchar(120) not null unique,			#email (login)
					uti_password_hash char(60) not null,			#hash bcrypt da palavra-passe
					uti_data_nascimento date not null,				#data de nascimento (validar >= 18 anos na API)
					uti_peso_kg decimal(5,1),						#peso, opcional (estimativa de alcoolemia)
					uti_sexo enum('M','F'),							#sexo, opcional (fator de Widmark)
					uti_aceitou_rgpd_em datetime not null,			#data em que aceitou a política de privacidade
					uti_criado_em datetime not null default current_timestamp,
					primary key (uti_id),
					constraint utilizador_chk_peso check (uti_peso_kg is null or uti_peso_kg between 30 and 300)
);

create table zona (
					zon_id int unsigned not null auto_increment,
					zon_nome varchar(60) not null unique,			#ex.: Bairro Alto, Cais do Sodré
					primary key (zon_id)
);

create table tipo_spot (
					tip_id tinyint unsigned not null auto_increment,
					tip_nome varchar(30) not null unique,			#Bar, Discoteca, Rooftop…
					primary key (tip_id)
);

create table spot (
					spo_id int unsigned not null auto_increment,
					spo_nome varchar(100) not null,					#nome do spot
					spo_descricao varchar(500),						#descrição curta
					spo_morada varchar(200) not null,				#morada
					spo_latitude decimal(9,6) not null,
					spo_longitude decimal(9,6) not null,
					spo_nivel_preco tinyint unsigned not null,		#1 a 4 (€ a €€€€)
					spo_hora_abertura time,
					spo_hora_fecho time,
					spo_codigo_qr char(36) not null unique,			#UUID impresso no QR
					spo_zon_id int unsigned not null,				#FK para zona
					spo_tip_id tinyint unsigned not null,			#FK para tipo_spot
					primary key (spo_id),
					constraint spot_chk_preco check (spo_nivel_preco between 1 and 4)
);

create table checkin (
					che_id int unsigned not null auto_increment,
					che_uti_id int unsigned not null,				#FK para utilizador
					che_spo_id int unsigned not null,				#FK para spot
					che_metodo enum('QR','GPS') not null,			#como foi feito o check-in
					che_feito_em datetime not null default current_timestamp,
					che_terminado_em datetime,						#NULL = check-in ativo
					primary key (che_id),
					index checkin_idx_spot_data (che_spo_id, che_feito_em)
);

create table avaliacao_spot (
					avs_id int unsigned not null auto_increment,
					avs_che_id int unsigned not null unique,		#FK para checkin (1 avaliação por check-in)
					avs_ambiente tinyint unsigned not null,			#nota de 1 a 5
					avs_musica tinyint unsigned not null,			#nota de 1 a 5
					avs_preco tinyint unsigned not null,			#nota de 1 a 5
					avs_servico tinyint unsigned not null,			#nota de 1 a 5
					avs_comentario varchar(500),
					avs_criada_em datetime not null default current_timestamp,
					primary key (avs_id),
					constraint avaliacao_spot_chk_notas check (avs_ambiente between 1 and 5 and avs_musica between 1 and 5
					                                           and avs_preco between 1 and 5 and avs_servico between 1 and 5)
);

create table bebida (
					beb_id int unsigned not null auto_increment,
					beb_nome varchar(80) not null,					#nome genérico (catálogo)
					beb_categoria enum('Cerveja','Vinho','Cocktail','Shot','Destilado','Sem alcool') not null,
					beb_volume_ml smallint unsigned not null,		#volume de uma dose
					beb_teor_alcool decimal(4,1) not null,			#% vol.
					primary key (beb_id),
					constraint bebida_chk_teor check (beb_teor_alcool between 0 and 80)
);

create table bebida_spot (
					bsp_id int unsigned not null auto_increment,
					bsp_spo_id int unsigned not null,				#FK para spot
					bsp_beb_id int unsigned not null,				#FK para bebida
					bsp_nome_na_carta varchar(80),					#ex.: "Mojito da Casa"
					bsp_preco_eur decimal(5,2),						#preço na carta
					primary key (bsp_id),
					unique key bebida_spot_uq (bsp_spo_id, bsp_beb_id, bsp_nome_na_carta)
);

create table avaliacao_bebida (
					avb_id int unsigned not null auto_increment,
					avb_che_id int unsigned not null,				#FK para checkin
					avb_bsp_id int unsigned not null,				#FK para bebida_spot
					avb_nota tinyint unsigned not null,				#nota de 1 a 5
					avb_comentario varchar(300),
					avb_criada_em datetime not null default current_timestamp,
					primary key (avb_id),
					unique key avaliacao_bebida_uq (avb_che_id, avb_bsp_id),
					constraint avaliacao_bebida_chk_nota check (avb_nota between 1 and 5)
);

create table noite (
					noi_id int unsigned not null auto_increment,
					noi_uti_id int unsigned not null,				#FK para utilizador
					noi_iniciada_em datetime not null default current_timestamp,
					noi_terminada_em datetime,						#NULL = noite ativa
					primary key (noi_id)
);

create table consumo (
					con_id int unsigned not null auto_increment,
					con_noi_id int unsigned not null,				#FK para noite
					con_beb_id int unsigned not null,				#FK para bebida
					con_spo_id int unsigned,						#FK para spot (onde bebeu, opcional)
					con_consumido_em datetime not null default current_timestamp,
					primary key (con_id)
);

create table mensagem (
					men_id bigint unsigned not null auto_increment,
					men_spo_id int unsigned not null,				#FK para spot (chat do spot)
					men_uti_id int unsigned not null,				#FK para utilizador (autor)
					men_texto varchar(500) not null,
					men_enviada_em datetime not null default current_timestamp,
					primary key (men_id),
					index mensagem_idx_spot_data (men_spo_id, men_enviada_em)
);

create table denuncia (
					den_id int unsigned not null auto_increment,
					den_men_id bigint unsigned,						#FK para mensagem (NULL quando a mensagem expira)
					den_uti_id_denunciante int unsigned not null,	#FK para utilizador (quem denuncia)
					den_uti_id_denunciado int unsigned not null,	#FK para utilizador (quem é denunciado)
					den_texto_copia varchar(500) not null,			#cópia da mensagem para moderação
					den_motivo varchar(200),
					den_criada_em datetime not null default current_timestamp,
					primary key (den_id)
);

create table bloqueio (
					blo_uti_id int unsigned not null,				#FK para utilizador (quem bloqueia)
					blo_uti_id_bloqueado int unsigned not null,		#FK para utilizador (quem é bloqueado)
					blo_criado_em datetime not null default current_timestamp,
					primary key (blo_uti_id, blo_uti_id_bloqueado),
					constraint bloqueio_chk_diferentes check (blo_uti_id <> blo_uti_id_bloqueado)
);


-- Foreign Keys

alter table spot
add constraint spot_fk_zona
foreign key (spo_zon_id) references zona(zon_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table spot
add constraint spot_fk_tipo_spot
foreign key (spo_tip_id) references tipo_spot(tip_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table checkin
add constraint checkin_fk_utilizador
foreign key (che_uti_id) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table checkin
add constraint checkin_fk_spot
foreign key (che_spo_id) references spot(spo_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table avaliacao_spot
add constraint avaliacao_spot_fk_checkin
foreign key (avs_che_id) references checkin(che_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table bebida_spot
add constraint bebida_spot_fk_spot
foreign key (bsp_spo_id) references spot(spo_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table bebida_spot
add constraint bebida_spot_fk_bebida
foreign key (bsp_beb_id) references bebida(beb_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table avaliacao_bebida
add constraint avaliacao_bebida_fk_checkin
foreign key (avb_che_id) references checkin(che_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table avaliacao_bebida
add constraint avaliacao_bebida_fk_bebida_spot
foreign key (avb_bsp_id) references bebida_spot(bsp_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table noite
add constraint noite_fk_utilizador
foreign key (noi_uti_id) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table consumo
add constraint consumo_fk_noite
foreign key (con_noi_id) references noite(noi_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table consumo
add constraint consumo_fk_bebida
foreign key (con_beb_id) references bebida(beb_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table consumo
add constraint consumo_fk_spot
foreign key (con_spo_id) references spot(spo_id)
ON DELETE SET NULL ON UPDATE NO ACTION;

alter table mensagem
add constraint mensagem_fk_spot
foreign key (men_spo_id) references spot(spo_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table mensagem
add constraint mensagem_fk_utilizador
foreign key (men_uti_id) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table denuncia
add constraint denuncia_fk_mensagem
foreign key (den_men_id) references mensagem(men_id)
ON DELETE SET NULL ON UPDATE NO ACTION;

alter table denuncia
add constraint denuncia_fk_utilizador_denunciante
foreign key (den_uti_id_denunciante) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table denuncia
add constraint denuncia_fk_utilizador_denunciado
foreign key (den_uti_id_denunciado) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table bloqueio
add constraint bloqueio_fk_utilizador
foreign key (blo_uti_id) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;

alter table bloqueio
add constraint bloqueio_fk_utilizador_bloqueado
foreign key (blo_uti_id_bloqueado) references utilizador(uti_id)
ON DELETE CASCADE ON UPDATE NO ACTION;
```

### 1.3 POPULATE: `database/populate_convencao.sql`

```sql
-- =============================================================
-- Spotted — dados de exemplo (TODOS FICTÍCIOS) segundo a convenção da UC
-- Mesmos dados de database/populate.sql; só mudam os nomes das colunas.
-- Correr depois de database/create_convencao.sql.
-- Palavra-passe de todos os utilizadores de teste: Spotted2026!
-- =============================================================

insert into zona (zon_nome) values
  ('Bairro Alto'), ('Cais do Sodré'), ('Príncipe Real'), ('Santos'), ('Intendente');

insert into tipo_spot (tip_nome) values
  ('Bar'), ('Discoteca'), ('Rooftop'), ('Bar de cocktails'), ('Tasca');

insert into spot (spo_nome, spo_descricao, spo_morada, spo_latitude, spo_longitude, spo_nivel_preco, spo_hora_abertura, spo_hora_fecho, spo_codigo_qr, spo_zon_id, spo_tip_id) values
  ('Terraço Lua Nova', 'Rooftop com vista para o Tejo e DJ ao fim de semana.', 'Rua Fictícia do Alecrim, 12', 38.708900, -9.143300, 3, '18:00', '02:00', '7c1e4b2a-0001-4a1b-9c00-000000000001', 2, 3),
  ('Copo Torto',       'Bar pequeno, imperiais baratas e música indie.',      'Travessa Inventada, 5',      38.712600, -9.145100, 1, '20:00', '02:00', '7c1e4b2a-0002-4a1b-9c00-000000000002', 1, 1),
  ('Cave 404',         'Discoteca de música eletrónica numa cave antiga.',   'Rua dos Bytes, 404',         38.706800, -9.144900, 2, '23:30', '06:00', '7c1e4b2a-0003-4a1b-9c00-000000000003', 2, 2),
  ('Alquimia',         'Bar de cocktails de autor.',                          'Praça Imaginária, 3',        38.716000, -9.148200, 4, '19:00', '02:00', '7c1e4b2a-0004-4a1b-9c00-000000000004', 3, 4),
  ('Tasca do Zé Noite','Petiscos e ginjinha até tarde.',                      'Rua da Madrugada, 21',       38.721800, -9.135400, 1, '19:00', '01:00', '7c1e4b2a-0005-4a1b-9c00-000000000005', 5, 5);

-- hash bcrypt de 'Spotted2026!' (cost 10)
insert into utilizador (uti_nome, uti_email, uti_password_hash, uti_data_nascimento, uti_peso_kg, uti_sexo, uti_aceitou_rgpd_em) values
  ('Inês Martins',  'ines@exemplo.pt',   '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2004-03-14', 58.0, 'F', '2026-09-20 20:00:00'),
  ('Lukas Becker',  'lukas@exemplo.pt',  '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2002-07-02', 80.0, 'M', '2026-09-20 20:05:00'),
  ('Ricardo Sousa', 'ricardo@exemplo.pt','$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1998-11-20', 75.0, 'M', '2026-09-20 20:10:00');

insert into bebida (beb_nome, beb_categoria, beb_volume_ml, beb_teor_alcool) values
  ('Imperial',          'Cerveja',    200,  5.0),
  ('Caneca',            'Cerveja',    500,  5.0),
  ('Copo de vinho',     'Vinho',      150, 13.0),
  ('Mojito',            'Cocktail',   250, 10.0),
  ('Gin tónico',        'Cocktail',   300,  9.0),
  ('Caipirinha',        'Cocktail',   200, 15.0),
  ('Shot de tequila',   'Shot',        40, 38.0),
  ('Ginjinha',          'Shot',        50, 20.0),
  ('Água',              'Sem alcool', 330,  0.0);

insert into bebida_spot (bsp_spo_id, bsp_beb_id, bsp_nome_na_carta, bsp_preco_eur) values
  (1, 4, 'Mojito da Casa', 9.00), (1, 5, 'Gin Lua Nova', 10.00),
  (2, 1, NULL, 1.50), (2, 2, NULL, 3.50),
  (3, 7, NULL, 3.00), (3, 5, NULL, 8.00),
  (4, 4, 'Mojito Alquímico', 12.00), (4, 6, 'Caipirinha de Maracujá', 11.00),
  (5, 8, 'Ginjinha com elas', 1.50), (5, 3, 'Tinto da casa', 2.50);

insert into checkin (che_uti_id, che_spo_id, che_metodo, che_feito_em, che_terminado_em) values
  (1, 1, 'QR',  '2026-09-26 22:10:00', '2026-09-27 01:30:00'),
  (2, 1, 'GPS', '2026-09-26 22:40:00', '2026-09-27 00:15:00'),
  (3, 2, 'QR',  '2026-09-26 23:05:00', '2026-09-27 02:00:00'),
  (1, 3, 'QR',  '2026-09-27 01:15:00', '2026-09-27 04:45:00');

insert into avaliacao_spot (avs_che_id, avs_ambiente, avs_musica, avs_preco, avs_servico, avs_comentario) values
  (1, 5, 4, 3, 5, 'Vista incrível, cocktails caros mas bons.'),
  (2, 4, 4, 3, 4, 'Muito cheio depois das 23h.'),
  (3, 4, 5, 5, 3, 'Imperiais a 1,50 € e boa música.');

insert into avaliacao_bebida (avb_che_id, avb_bsp_id, avb_nota, avb_comentario) values
  (1, 1, 5, 'Melhor mojito da zona.'),
  (2, 1, 4, NULL);

insert into noite (noi_uti_id, noi_iniciada_em, noi_terminada_em) values
  (3, '2026-09-26 22:30:00', '2026-09-27 03:00:00');

insert into consumo (con_noi_id, con_beb_id, con_spo_id, con_consumido_em) values
  (1, 2, 2, '2026-09-26 23:10:00'),
  (1, 2, 2, '2026-09-26 23:50:00'),
  (1, 9, 2, '2026-09-27 00:20:00'),
  (1, 7, 2, '2026-09-27 00:45:00');
```

---

## 2. Contexto do projeto

| | |
|---|---|
| **Projeto** | Spotted, Projeto Multidisciplinar Mobile, grupo g09 |
| **Instituição** | Universidade Europeia, IADE. Licenciatura em Engenharia Informática, 2.º ano, 2026/2027 |
| **Elementos** | José Caeiro (20231048), Ivanildo Durão (20252389), Martim Perfeito (20251863) |
| **SGBD** | **MySQL 8** (em desenvolvimento corre o MySQL 9.2 do Homebrew), MySQL Workbench, `utf8mb4` |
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

### 5.1 Linhas por tabela (`populate_convencao.sql`)

| Ordem | Tabela | INSERTs (instruções) | Linhas | Depende de |
|---|---|---|---|---|
| 1 | zona | 1 | 5 | — |
| 2 | tipo_spot | 1 | 5 | — |
| 3 | spot | 1 | 5 | zona, tipo_spot |
| 4 | utilizador | 1 | 3 | — |
| 5 | bebida | 1 | 9 | — |
| 6 | bebida_spot | 1 | 10 | spot, bebida |
| 7 | checkin | 1 | 4 | utilizador, spot |
| 8 | avaliacao_spot | 1 | 3 | checkin |
| 9 | avaliacao_bebida | 1 | 2 | checkin, bebida_spot |
| 10 | noite | 1 | 1 | utilizador |
| 11 | consumo | 1 | 4 | noite, bebida, spot |
| — | mensagem | 0 | **0** | spot, utilizador |
| — | denuncia | 0 | **0** | mensagem, utilizador |
| — | bloqueio | 0 | **0** | utilizador |
| | **Total** | **11** | **51** | |

A ordem respeita as dependências das chaves estrangeiras: primeiro as tabelas sem FK, depois as que dependem delas. Para povoar as 3 tabelas vazias, a ordem é mensagem → denuncia, e bloqueio pode ir em qualquer ponto depois de utilizador.

### 5.2 O que os dados representam (guia de dados)

- **5 zonas** de Lisboa: Bairro Alto, Cais do Sodré, Príncipe Real, Santos, Intendente. **5 tipos:** Bar, Discoteca, Rooftop, Bar de cocktails, Tasca.
- **5 spots fictícios**, com coordenadas reais de Lisboa e moradas inventadas:
  - Terraço Lua Nova: Rooftop, €€€
  - Copo Torto: Bar, €
  - Cave 404: Discoteca, €€
  - Alquimia: Bar de cocktails, €€€€
  - Tasca do Zé Noite: Tasca, €
- **3 utilizadores**, que são as personas da proposta: Inês (F, 58 kg), Lukas (M, 80 kg) e Ricardo (M, 75 kg). Todos têm a palavra-passe `Spotted2026!`, guardada como hash bcrypt.
- **9 bebidas no catálogo**, com volume e teor alcoólico, e **10 entradas nas cartas**, 2 por spot, algumas com nome próprio ("Mojito da Casa").
- **Uma noite de exemplo** (26–27/09/2026):
  - 4 check-ins, todos já terminados;
  - 3 avaliações de spots, com média 4,0 no Terraço Lua Nova e 4,25 no Copo Torto;
  - 2 avaliações do "Mojito da Casa", com média 4,5;
  - a noite do Ricardo, com 4 consumos no Copo Torto: 2 canecas, 1 água e 1 shot de tequila. É a entrada do cálculo de Widmark.

---

## 6. Extras

| Tipo | Existe? | Onde / notas |
|---|---|---|
| **Diagrama ER / domínio** | Só referenciado | A proposta (secção 7.6) usa `Documentos/img/dominio.png`, mas a imagem **não está no repositório** (`Documentos/img/` só tem `.gitkeep`). O relatório intermédio (secção 7.4) tem um **diagrama de classes em Mermaid**, em `Documentos/g09-relatorio-intermedio.md` (na `dev`). |
| **Views** | ❌ Não | |
| **Triggers** | ❌ Não | A limpeza das mensagens às 06:00 está prevista como tarefa no servidor (Q7) e não como trigger ou event. |
| **Procedures / functions** | ❌ Não | |
| **Queries de exemplo** | ✅ | `database/queries.sql`, com 7 consultas e **nomes antigos** (resumo abaixo). Na app, as consultas reais estão em `server/src/models/*.model.js`. |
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
1. ✅ **Todos os INSERTs do `populate_convencao.sql` respeitam as restrições:**
   - **Chaves estrangeiras:** todas apontam para ids que existem.
   - **CHECK:** as notas estão entre 1 e 5, o peso entre 30 e 300 e o nível de preço entre 1 e 4.
   - **UNIQUE:** os emails e os códigos QR não se repetem, e há 1 avaliação por check-in.

   Não foi possível correr o script numa BD de teste, porque o utilizador `spotted` não pode criar bases de dados. A verificação foi feita por leitura.
2. ⚠️ **Há 3 tabelas sem dados:** `mensagem`, `denuncia` e `bloqueio`. O chat é da 2.ª fase.
3. ⚠️ **A zona "Santos" não tem nenhum spot.** O tipo "Bar de cocktails" só tem um.
4. ⚠️ **A BD não garante que o spot da bebida avaliada é o spot do check-in.** Nada impede que um check-in no spot A avalie uma bebida da carta do spot B. Hoje isso fica a cargo da API. O mesmo acontece com o `consumo.con_spo_id`, que não é comparado com nenhum check-in.

**Scripts**

5. ❌ **O `database/create.sql` da branch `featue/database` está partido.** A tabela `utilizador` tem colunas `ut_…`, mas:
   - o `CHECK` usa `peso_kg`, que já não existe nessa tabela;
   - as chaves estrangeiras das outras tabelas usam `utilizador(id_utilizador)`, que também não existe.

   O script dá erro. A versão boa do `create.sql` é a da `dev`.
6. ⚠️ **`queries.sql` usa os nomes antigos.** Não corre sobre o esquema da convenção. Já está nos avisos do `database/README.md`.
7. ⚠️ **Q3 e Q6 não usam `terminado_em`.** Consideram ativo qualquer check-in das últimas 4 horas, mesmo que o utilizador já tenha feito checkout. O servidor (`checkin.model.js`) usa a regra completa: `terminado_em IS NULL` e nas últimas 4 horas.
8. ⚠️ **A Q4 filtra `categoria = 'Cocktail'`.** A ficha do spot na app mostra todas as bebidas avaliadas. Com os dados de agora, dá o mesmo resultado, porque só o Mojito está avaliado.
9. ℹ️ **O `create_convencao.sql` não tem `CREATE DATABASE`/`USE`**, tal como o exemplo da UC. Tem de ser corrido dentro de uma BD já selecionada.

**Diferenças em relação ao exemplo da UC**

10. ℹ️ **`bloqueio` não tem `blo_id`.** Mantém a PK composta do original, enquanto no exemplo todas as tabelas têm `<pref>_id`.
11. ℹ️ **O `ON DELETE` não é sempre `NO ACTION`,** como no exemplo. Mantêm-se o `CASCADE` e o `SET NULL` do original, porque a eliminação de conta (RF17) depende deles.
12. ℹ️ **Os tipos das chaves são `INT UNSIGNED`/`TINYINT`/`BIGINT`**, e não `int`, para ficarem iguais à BD real.

**Documentação**

13. ⚠️ **As imagens referidas na proposta não estão no repositório:** `dominio.png`, `arquitetura.png`, os mockups e outras.
14. ℹ️ **O relatório intermédio (secção 7.7) diz que** "o Dicionário de Dados, o Guia de Dados e o BD Report são entregues mais tarde". É o que este documento vai alimentar.
