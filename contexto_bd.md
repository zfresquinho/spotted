# Contexto da base de dados: Spotted (g09)

Junta toda a informação sobre a BD do projeto para escrever o relatório. Os scripts estão copiados tal como estão no repositório, sem alterações. Gerado a 24/11/2026 e atualizado a 12/12/2026 a partir da branch `main`, depois da migração para a convenção e da troca dos dados de exemplo por spots reais.

---

## 1. Scripts da convenção

### 1.1 Ficheiros

| Caminho | Segue a convenção? | Notas |
|---|---|---|
| `database/create.sql` | ✅ **Sim** | Prefixo de 3 letras por tabela, PK `<pref>_id`, FK `<pref>_<pref>_id`, chaves estrangeiras no fim com `alter table … add constraint <tabela>_fk_<tabela>`. Segue o modelo da UC (`students27-creates-full.sql`). Apaga e cria a BD `spotted`. |
| `database/populate.sql` | ✅ **Sim** | 31 spots reais de Lisboa e 23 utilizadores fictícios, com check-ins, avaliações, noites, consumos e mensagens. |
| `database/queries.sql` | ✅ **Sim** | Consultas Q1–Q7 com os nomes da convenção. |

Os antigos `create_convencao.sql` e `populate_convencao.sql` passaram a ser o `create.sql` e o `populate.sql` (commit `58a4bd6`). A versão sem prefixos deixou de existir. É a BD que a API usa, em desenvolvimento e no Aiven.

### 1.2 CREATE: `database/create.sql`

```sql
-- =============================================================
-- Spotted — criação da base de dados (MySQL 8), segundo a convenção da UC
-- Uso: mysql -u root -p < database/create.sql
-- Prefixos:
--   utilizador uti · zona zon · tipo_spot tip · spot spo · checkin che
--   avaliacao_spot avs · bebida beb · bebida_spot bsp · avaliacao_bebida avb
--   noite noi · consumo con · mensagem men · denuncia den · bloqueio blo
-- =============================================================

set names utf8mb4;
drop database if exists spotted;
create database spotted character set utf8mb4 collate utf8mb4_0900_ai_ci;
use spotted;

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

### 1.3 POPULATE: `database/populate.sql`

```sql
-- =============================================================
-- Spotted — dados de exemplo segundo a convenção da UC
-- Os spots são sítios reais de Lisboa (coordenadas do OpenStreetMap).
-- As cartas, preços, horários, pessoas, avaliações e consumos são FICTÍCIOS.
-- Uso: mysql -u root -p spotted < database/populate.sql (depois do create.sql)
-- Palavra-passe de todos os utilizadores de teste: Spotted2026!
-- =============================================================

use spotted;
set names utf8mb4;

insert into zona (zon_nome) values
  ('Bairro Alto'), ('Cais do Sodré'), ('Príncipe Real'), ('Santos'), ('Intendente'), ('Chiado'), ('Baixa'), ('Graça'), ('Santa Apolónia'), ('Alcântara'), ('Avenida'), ('Parque das Nações');

insert into tipo_spot (tip_nome) values
  ('Bar'), ('Discoteca'), ('Rooftop'), ('Bar de cocktails'), ('Tasca'), ('Música ao vivo');

insert into spot (spo_nome, spo_descricao, spo_morada, spo_latitude, spo_longitude, spo_nivel_preco, spo_hora_abertura, spo_hora_fecho, spo_codigo_qr, spo_zon_id, spo_tip_id) values
  ('Lux Frágil', 'Discoteca de referência à beira-rio, com terraço e música eletrónica.', 'Avenida Infante Dom Henrique, Armazém A', 38.714994, -9.120618, 3, '23:00', '06:00', '7c1e4b2a-0001-4a1b-9c00-000000000001', 9, 2),
  ('Musicbox', 'Clube debaixo do arco da Rua Nova do Carvalho, concertos e DJ sets.', 'Rua Nova do Carvalho, 24', 38.707167, -9.143434, 2, '22:00', '06:00', '7c1e4b2a-0002-4a1b-9c00-000000000002', 2, 2),
  ('Pensão Amor', 'Antiga pensão transformada em bar, decoração kitsch e cocktails.', 'Rua do Alecrim, 19', 38.707265, -9.143728, 3, '14:00', '03:00', '7c1e4b2a-0003-4a1b-9c00-000000000003', 2, 4),
  ('Park', 'Bar no topo de um parque de estacionamento, vista sobre o rio.', 'Calçada do Combro, 58', 38.711197, -9.147610, 3, '13:00', '02:00', '7c1e4b2a-0004-4a1b-9c00-000000000004', 1, 3),
  ('Red Frog', 'Speakeasy de cocktails de autor; toca-se à campainha para entrar.', 'Praça da Alegria, 66', 38.718276, -9.144706, 4, '18:00', '02:00', '7c1e4b2a-0005-4a1b-9c00-000000000005', 11, 4),
  ('Cinco Lounge', 'Bar de cocktails clássico do Príncipe Real.', 'Rua Ruben Alfredo Andresen Leitão, 17-A', 38.714213, -9.149675, 4, '21:00', '02:00', '7c1e4b2a-0006-4a1b-9c00-000000000006', 3, 4),
  ('Foxtrot', 'Bar art déco com salas escondidas e ambiente calmo.', 'Travessa de Santa Teresa, 28', 38.713917, -9.151876, 2, '18:00', '02:00', '7c1e4b2a-0007-4a1b-9c00-000000000007', 3, 1),
  ('Trumps', 'Discoteca LGBT+ histórica, pop e house até de manhã.', 'Rua da Imprensa Nacional, 104B', 38.717415, -9.151900, 2, '23:45', '06:00', '7c1e4b2a-0008-4a1b-9c00-000000000008', 3, 2),
  ('Casa Independente', 'Casa antiga com pátio, concertos e DJ no Intendente.', 'Largo do Intendente Pina Manique, 45', 38.720841, -9.134650, 2, '17:00', '02:00', '7c1e4b2a-0009-4a1b-9c00-000000000009', 5, 6),
  ('Damas', 'Bar e sala de concertos na Graça.', 'Rua da Voz do Operário, 60', 38.716460, -9.129356, 2, '19:00', '02:00', '7c1e4b2a-0010-4a1b-9c00-000000000010', 8, 6),
  ('Village Underground', 'Contentores e autocarros transformados em espaço de concertos.', 'Avenida da Índia, 52', 38.700823, -9.178114, 2, '19:00', '02:00', '7c1e4b2a-0011-4a1b-9c00-000000000011', 10, 6),
  ('Topo Chiado', 'Terraço sobre o Carmo com vista para o castelo.', 'Escadinhas do Carmo', 38.712545, -9.139991, 3, '12:30', '02:00', '7c1e4b2a-0012-4a1b-9c00-000000000012', 6, 3),
  ('Sol e Pesca', 'Antiga loja de pesca, conservas e vinho na Rua Cor-de-Rosa.', 'Rua Nova do Carvalho, 44', 38.707289, -9.143805, 2, '12:00', '02:00', '7c1e4b2a-0013-4a1b-9c00-000000000013', 2, 5),
  ('Povo', 'Bar com fado ao vivo e petiscos.', 'Rua Nova do Carvalho, 32', 38.707235, -9.143652, 2, '18:00', '02:00', '7c1e4b2a-0014-4a1b-9c00-000000000014', 2, 6),
  ('Titanic Sur Mer', 'Armazém junto ao rio com concertos e festas.', 'Cais do Gás, Armazém 1', 38.705325, -9.147028, 2, '23:00', '06:00', '7c1e4b2a-0015-4a1b-9c00-000000000015', 2, 2),
  ('A Ginjinha', 'Balcão minúsculo e histórico de ginjinha no Rossio.', 'Largo de São Domingos, 8', 38.714696, -9.139064, 1, '09:00', '22:00', '7c1e4b2a-0016-4a1b-9c00-000000000016', 7, 5),
  ('Tasca do Chico', 'Tasca de fado vadio, cheia e apertada.', 'Rua do Diário de Notícias, 39', 38.711631, -9.144132, 1, '19:00', '02:00', '7c1e4b2a-0017-4a1b-9c00-000000000017', 1, 5),
  ('Maria Caxuxa', 'Antiga padaria transformada em bar, sofás e DJ.', 'Rua da Barroca, 6', 38.711163, -9.144436, 2, '18:00', '02:00', '7c1e4b2a-0018-4a1b-9c00-000000000018', 1, 1),
  ('Portas Largas', 'Bar de esquina, sempre com gente cá fora.', 'Rua da Atalaia, 105', 38.712755, -9.145086, 1, '19:00', '03:00', '7c1e4b2a-0019-4a1b-9c00-000000000019', 1, 1),
  ('Lounge', 'Bar escuro de música alternativa no Cais do Sodré.', 'Rua da Moeda, 1', 38.707835, -9.147142, 1, '22:00', '04:00', '7c1e4b2a-0020-4a1b-9c00-000000000020', 2, 1),
  ('Incógnito', 'Clube de música indie e alternativa em São Bento.', 'Rua dos Poiais de São Bento, 37A', 38.710767, -9.150902, 2, '23:00', '04:00', '7c1e4b2a-0021-4a1b-9c00-000000000021', 4, 2),
  ('Hot Clube de Portugal', 'Clube de jazz histórico com concertos todas as noites.', 'Praça da Alegria, 48', 38.718149, -9.145647, 2, '21:00', '02:00', '7c1e4b2a-0022-4a1b-9c00-000000000022', 11, 6),
  ('Silk', 'Clube no último andar com vista sobre Lisboa.', 'Rua da Misericórdia, 14', 38.711383, -9.142757, 4, '22:00', '04:00', '7c1e4b2a-0023-4a1b-9c00-000000000023', 6, 3),
  ('Matiz Pombalina', 'Bar de cocktails num apartamento pombalino em Santos.', 'Rua das Trinas, 25', 38.707889, -9.156769, 3, '18:00', '02:00', '7c1e4b2a-0024-4a1b-9c00-000000000024', 4, 4),
  ('Lust in Rio', 'Discoteca junto ao rio, música brasileira e comercial.', 'Cais do Sodré, Armazém 7', 38.705949, -9.149986, 3, '23:30', '06:00', '7c1e4b2a-0025-4a1b-9c00-000000000025', 2, 2),
  ('Irish & Co', 'Pub irlandês no Parque das Nações, desporto na televisão.', 'Rua da Pimenta, 57', 38.771773, -9.092396, 2, '12:00', '02:00', '7c1e4b2a-0026-4a1b-9c00-000000000026', 12, 1),
  ('Bar Alto', 'Bar pequeno com rock e cerveja barata.', 'Rua da Atalaia, 26', 38.711217, -9.144789, 1, '20:00', '02:00', '7c1e4b2a-0027-4a1b-9c00-000000000027', 1, 1),
  ('Purex', 'Bar pequeno de DJ, pista minúscula e cheia.', 'Rua das Salgadeiras, 28', 38.710981, -9.144427, 1, '22:00', '04:00', '7c1e4b2a-0028-4a1b-9c00-000000000028', 1, 1),
  ('Galeria Zé dos Bois', 'Galeria e sala de concertos experimentais, bar no terraço.', 'Rua da Barroca, 59', 38.711765, -9.144561, 1, '20:00', '02:00', '7c1e4b2a-0029-4a1b-9c00-000000000029', 1, 6),
  ('B.Leza', 'Clube de música africana e kizomba junto ao rio.', 'Cais do Gás, 1', 38.705483, -9.147348, 2, '22:30', '04:00', '7c1e4b2a-0030-4a1b-9c00-000000000030', 2, 6),
  ('Bar do Oriente Green Campus', 'Bar do campus do IADE – Universidade Europeia, para o pós-aulas.', 'Rua Adão Manuel Ramos Barata, 3, Moscavide', 38.781803, -9.102507, 1, '10:00', '23:00', '7c1e4b2a-0031-4a1b-9c00-000000000031', 12, 1);

insert into utilizador (uti_nome, uti_email, uti_password_hash, uti_data_nascimento, uti_peso_kg, uti_sexo, uti_aceitou_rgpd_em) values
  ('Inês Martins', 'ines@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2004-03-14', 58.0, 'F', '2026-09-20 20:00:00'),
  ('Lukas Becker', 'lukas@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2002-07-02', 80.0, 'M', '2026-09-20 20:05:00'),
  ('Ricardo Sousa', 'ricardo@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1998-11-20', 75.0, 'M', '2026-09-20 20:10:00'),
  ('Beatriz Costa', 'beatriz@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2005-05-09', 55.0, 'F', '2026-09-22 18:30:00'),
  ('Tiago Ferreira', 'tiago@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1995-01-27', 82.0, 'M', '2026-09-23 21:00:00'),
  ('Mariana Lopes', 'mariana@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1999-08-15', 62.0, 'F', '2026-09-24 19:45:00'),
  ('Duarte Almeida', 'duarte@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2001-12-03', 70.0, 'M', '2026-09-25 23:10:00'),
  ('Sofia Ribeiro', 'sofia@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1996-04-21', 60.0, 'F', '2026-09-26 18:00:00'),
  ('Afonso Pereira', 'afonso@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2003-02-11', 78.0, 'M', '2026-09-27 20:20:00'),
  ('Carolina Santos', 'carolina@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2000-06-30', 57.0, 'F', '2026-09-28 17:30:00'),
  ('Chloé Martin', 'chloe@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2003-10-05', 54.0, 'F', '2026-10-01 22:00:00'),
  ('João Rodrigues', 'joao@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1997-03-18', 85.0, 'M', '2026-10-02 20:00:00'),
  ('Rita Carvalho', 'rita@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2002-11-07', 59.0, 'F', '2026-10-03 21:30:00'),
  ('Miguel Oliveira', 'miguel@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1993-09-12', 90.0, 'M', '2026-10-04 19:00:00'),
  ('Ana Gomes', 'ana@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2001-01-23', 64.0, 'F', '2026-10-05 18:40:00'),
  ('Pedro Marques', 'pedro@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1999-05-02', 77.0, 'M', '2026-10-06 20:15:00'),
  ('Leonor Silva', 'leonor@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2008-10-02', 52.0, 'F', '2026-10-08 19:00:00'),
  ('Gonçalo Matos', 'goncalo@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1998-07-19', 74.0, 'M', '2026-10-09 21:00:00'),
  ('Marta Fonseca', 'marta@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2000-02-14', NULL, NULL, '2026-10-10 18:00:00'),
  ('Rafael Teixeira', 'rafael@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1996-12-25', 81.0, 'M', '2026-10-11 22:30:00'),
  ('Joana Pires', 'joana@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2004-08-08', 61.0, 'F', '2026-10-12 20:45:00'),
  ('Diogo Correia', 'diogo@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '2002-04-16', 72.0, 'M', '2026-10-13 23:00:00'),
  ('Emma Johnson', 'emma@exemplo.pt', '$2b$10$2otjpP3T8JIKjUjtttg.JOM3EGifTusd.VQKMvawWuXCVXqd2C5ge', '1994-06-11', 66.0, 'F', '2026-10-15 16:00:00');

insert into bebida (beb_nome, beb_categoria, beb_volume_ml, beb_teor_alcool) values
  ('Imperial', 'Cerveja', 200, 5.0),
  ('Caneca', 'Cerveja', 500, 5.0),
  ('Copo de vinho', 'Vinho', 150, 13.0),
  ('Mojito', 'Cocktail', 250, 10.0),
  ('Gin tónico', 'Cocktail', 300, 9.0),
  ('Caipirinha', 'Cocktail', 200, 15.0),
  ('Shot de tequila', 'Shot', 40, 38.0),
  ('Ginjinha', 'Shot', 50, 20.0),
  ('Água', 'Sem alcool', 330, 0.0),
  ('Espresso Martini', 'Cocktail', 120, 15.0),
  ('Negroni', 'Cocktail', 90, 24.0),
  ('Sangria', 'Vinho', 250, 9.0),
  ('Whisky', 'Destilado', 40, 40.0),
  ('Sumo de laranja', 'Sem alcool', 250, 0.0);

insert into bebida_spot (bsp_spo_id, bsp_beb_id, bsp_nome_na_carta, bsp_preco_eur) values
  (1, 2, NULL, 6.00),
  (1, 5, NULL, 10.00),
  (1, 7, NULL, 4.00),
  (1, 9, NULL, 3.00),
  (2, 1, NULL, 2.50),
  (2, 5, NULL, 8.00),
  (2, 7, NULL, 3.50),
  (3, 4, 'Mojito da Pensão', 10.00),
  (3, 10, 'Martini do Quarto 7', 11.00),
  (3, 5, NULL, 10.00),
  (4, 1, NULL, 3.00),
  (4, 5, 'Gin do Terraço', 10.00),
  (4, 6, NULL, 9.00),
  (4, 12, NULL, 7.00),
  (5, 11, 'Negroni Fumado', 13.00),
  (5, 10, 'Sapo Martini', 13.00),
  (5, 4, 'Mojito de Autor', 12.00),
  (6, 11, NULL, 12.00),
  (6, 10, NULL, 12.00),
  (6, 6, 'Caipirinha de Lima e Gengibre', 12.00),
  (7, 5, NULL, 9.00),
  (7, 13, NULL, 8.00),
  (7, 3, NULL, 5.00),
  (8, 1, NULL, 3.00),
  (8, 5, NULL, 9.00),
  (8, 7, NULL, 4.00),
  (9, 1, NULL, 2.00),
  (9, 3, NULL, 3.50),
  (9, 6, NULL, 7.00),
  (10, 1, NULL, 2.00),
  (10, 3, NULL, 3.50),
  (10, 5, NULL, 7.00),
  (11, 1, NULL, 2.50),
  (11, 2, NULL, 4.50),
  (11, 14, NULL, 3.00),
  (12, 12, 'Sangria do Carmo', 8.00),
  (12, 5, NULL, 10.00),
  (12, 4, NULL, 10.00),
  (13, 3, 'Vinho verde da casa', 4.00),
  (13, 1, NULL, 2.50),
  (14, 3, NULL, 4.00),
  (14, 8, NULL, 2.00),
  (14, 1, NULL, 2.50),
  (15, 2, NULL, 5.00),
  (15, 7, NULL, 3.50),
  (15, 5, NULL, 8.00),
  (16, 8, 'Ginjinha com elas', 1.60),
  (16, 8, 'Ginjinha sem elas', 1.60),
  (17, 3, 'Tinto da casa', 2.50),
  (17, 1, NULL, 1.50),
  (17, 8, NULL, 1.50),
  (18, 1, NULL, 2.00),
  (18, 4, NULL, 7.00),
  (18, 6, NULL, 7.00),
  (19, 6, 'Caipirinha de Morango', 5.00),
  (19, 1, NULL, 1.50),
  (19, 12, NULL, 4.00),
  (20, 1, NULL, 2.00),
  (20, 7, NULL, 2.50),
  (21, 1, NULL, 2.50),
  (21, 5, NULL, 7.00),
  (21, 13, NULL, 6.00),
  (22, 3, NULL, 4.50),
  (22, 13, NULL, 8.00),
  (22, 1, NULL, 3.00),
  (23, 10, NULL, 14.00),
  (23, 5, 'Gin Silk', 15.00),
  (23, 9, NULL, 4.00),
  (24, 11, 'Negroni Pombalino', 11.00),
  (24, 10, NULL, 11.00),
  (24, 4, NULL, 10.00),
  (25, 6, 'Caipirinha Carioca', 9.00),
  (25, 2, NULL, 6.00),
  (25, 7, NULL, 4.00),
  (26, 2, NULL, 5.00),
  (26, 13, NULL, 6.00),
  (26, 14, NULL, 3.00),
  (27, 1, NULL, 1.50),
  (27, 2, NULL, 3.50),
  (27, 7, NULL, 2.00),
  (28, 1, NULL, 2.00),
  (28, 5, NULL, 6.00),
  (29, 1, NULL, 2.00),
  (29, 3, NULL, 3.00),
  (30, 6, NULL, 7.00),
  (30, 2, NULL, 4.50),
  (30, 9, NULL, 2.00),
  (31, 1, NULL, 1.20),
  (31, 14, NULL, 1.50),
  (31, 9, NULL, 0.80),
  (31, 12, NULL, 3.00);

insert into checkin (che_uti_id, che_spo_id, che_metodo, che_feito_em, che_terminado_em) values
  (1, 4, 'QR', '2026-10-02 19:30:00', '2026-10-02 21:30:00'),
  (1, 18, 'QR', '2026-10-02 22:00:00', '2026-10-03 01:00:00'),
  (1, 3, 'QR', '2026-10-30 22:00:00', '2026-10-31 00:30:00'),
  (2, 2, 'GPS', '2026-10-03 23:30:00', '2026-10-04 03:30:00'),
  (2, 20, 'GPS', '2026-10-04 03:45:00', '2026-10-04 05:00:00'),
  (2, 15, 'QR', '2026-11-08 00:00:00', '2026-11-08 04:00:00'),
  (3, 1, 'QR', '2026-10-11 00:30:00', '2026-10-11 06:00:00'),
  (3, 1, 'QR', '2026-11-22 01:00:00', '2026-11-22 05:30:00'),
  (4, 31, 'GPS', '2026-10-14 17:30:00', '2026-10-14 19:30:00'),
  (4, 26, 'GPS', '2026-10-14 20:00:00', '2026-10-14 22:30:00'),
  (4, 31, 'QR', '2026-11-18 18:00:00', '2026-11-18 20:00:00'),
  (5, 17, 'QR', '2026-10-09 21:30:00', '2026-10-10 00:30:00'),
  (5, 14, 'GPS', '2026-10-10 00:45:00', '2026-10-10 02:00:00'),
  (6, 22, 'QR', '2026-10-16 22:00:00', '2026-10-17 01:00:00'),
  (6, 10, 'GPS', '2026-11-13 21:30:00', '2026-11-14 00:30:00'),
  (7, 8, 'QR', '2026-10-25 00:30:00', '2026-10-25 05:30:00'),
  (7, 1, 'GPS', '2026-11-29 01:00:00', '2026-11-29 06:00:00'),
  (8, 5, 'QR', '2026-10-08 21:00:00', '2026-10-08 23:30:00'),
  (8, 6, 'QR', '2026-10-22 21:30:00', '2026-10-23 00:00:00'),
  (8, 24, 'QR', '2026-11-12 21:00:00', '2026-11-12 23:30:00'),
  (8, 3, 'QR', '2026-11-26 22:00:00', '2026-11-27 00:00:00'),
  (9, 27, 'GPS', '2026-10-17 22:00:00', '2026-10-17 23:00:00'),
  (9, 19, 'GPS', '2026-10-17 23:00:00', '2026-10-18 00:30:00'),
  (9, 28, 'GPS', '2026-10-18 00:30:00', '2026-10-18 02:30:00'),
  (10, 12, 'QR', '2026-10-04 18:00:00', '2026-10-04 20:30:00'),
  (10, 4, 'QR', '2026-11-01 17:00:00', '2026-11-01 19:00:00'),
  (10, 23, 'QR', '2026-11-01 23:00:00', '2026-11-02 02:00:00'),
  (11, 3, 'GPS', '2026-10-10 22:30:00', '2026-10-11 00:30:00'),
  (11, 15, 'GPS', '2026-10-11 00:45:00', '2026-10-11 04:00:00'),
  (12, 19, 'GPS', '2026-10-17 23:00:00', '2026-10-18 01:00:00'),
  (12, 11, 'QR', '2026-11-14 20:00:00', '2026-11-14 23:30:00'),
  (13, 23, 'QR', '2026-11-07 22:30:00', '2026-11-08 01:30:00'),
  (13, 25, 'QR', '2026-11-08 01:45:00', '2026-11-08 05:00:00'),
  (14, 2, 'GPS', '2026-10-11 23:30:00', '2026-10-12 01:30:00'),
  (14, 25, 'GPS', '2026-11-01 00:00:00', '2026-11-01 02:00:00'),
  (15, 9, 'QR', '2026-10-15 20:00:00', '2026-10-15 23:00:00'),
  (15, 29, 'QR', '2026-11-20 21:30:00', '2026-11-21 00:30:00'),
  (15, 10, 'GPS', '2026-11-21 00:45:00', '2026-11-21 02:00:00'),
  (16, 26, 'GPS', '2026-10-18 19:00:00', '2026-10-18 23:00:00'),
  (16, 31, 'GPS', '2026-11-25 18:30:00', '2026-11-25 20:00:00'),
  (17, 16, 'GPS', '2026-10-03 20:00:00', '2026-10-03 20:30:00'),
  (18, 11, 'QR', '2026-10-25 20:30:00', '2026-10-26 00:00:00'),
  (19, 7, 'QR', '2026-10-24 21:00:00', '2026-10-24 23:30:00'),
  (19, 22, 'QR', '2026-11-21 22:00:00', '2026-11-22 00:30:00'),
  (20, 25, 'QR', '2026-11-01 00:30:00', '2026-11-01 05:00:00'),
  (21, 13, 'GPS', '2026-10-23 20:00:00', '2026-10-23 22:00:00'),
  (21, 30, 'GPS', '2026-10-23 23:00:00', '2026-10-24 03:00:00'),
  (22, 21, 'QR', '2026-11-07 00:00:00', '2026-11-07 03:30:00'),
  (23, 16, 'GPS', '2026-10-20 18:00:00', '2026-10-20 18:20:00'),
  (23, 4, 'GPS', '2026-10-20 18:45:00', '2026-10-20 21:00:00');

insert into avaliacao_spot (avs_che_id, avs_ambiente, avs_musica, avs_preco, avs_servico, avs_comentario) values
  (1, 5, 4, 3, 4, 'Pôr do sol incrível, chega cedo.'),
  (2, 4, 5, 4, 4, 'Sofás bons e o DJ acertou.'),
  (3, 5, 4, 3, 4, 'Decoração única, cocktails bons.'),
  (4, 4, 5, 4, 3, 'Great DJ, small dance floor.'),
  (6, 4, 4, 4, 3, 'Big room, good live band.'),
  (7, 5, 5, 2, 4, 'O terraço ao nascer do sol vale tudo.'),
  (8, 5, 5, 2, 3, 'Fila enorme à entrada, mas lá dentro é outra coisa.'),
  (9, 4, 3, 5, 4, 'Imperial a 1,20 € depois das aulas, perfeito.'),
  (10, 4, 3, 4, 4, 'Bom para ver o jogo.'),
  (11, 4, 3, 5, 5, 'O pessoal do bar já me conhece.'),
  (12, 5, 5, 5, 3, 'Fado vadio a sério. Chega antes das 22h.'),
  (13, 4, 5, 4, 4, NULL),
  (14, 5, 5, 2, 4, 'Trio de jazz fantástico; bebidas caras para o que são.'),
  (15, 4, 4, 4, 4, 'Concerto intimista, sala pequena.'),
  (16, 4, 4, 3, 3, 'Pista cheia até de manhã.'),
  (17, 5, 5, 2, 3, NULL),
  (18, 5, 4, 2, 5, 'Os bartenders explicam cada cocktail.'),
  (19, 4, 3, 2, 5, 'Clássicos bem feitos, carta enorme.'),
  (20, 5, 4, 3, 5, 'Parece que estamos em casa de alguém.'),
  (21, 4, 4, 3, 3, 'Bonito mas demorado no serviço.'),
  (22, 3, 4, 5, 3, 'Cerveja barata, rock alto.'),
  (23, 4, 3, 5, 3, 'Caipirinha de morango obrigatória.'),
  (24, 4, 5, 4, 3, 'Pista minúscula mas a música é top.'),
  (25, 5, 3, 3, 4, 'Vista para o castelo ao pôr do sol.'),
  (26, 5, 4, 3, 3, 'Muita gente ao fim de semana.'),
  (27, 5, 4, 1, 4, 'Vista linda, preços de outro planeta.'),
  (28, 5, 4, 3, 4, 'Très joli, on dirait un film.'),
  (29, 4, 5, 4, 3, NULL),
  (30, 4, 3, 4, 3, 'Fui o condutor da noite, sumo sempre gelado.'),
  (31, 4, 5, 4, 4, 'Concerto ótimo num sítio diferente.'),
  (32, 5, 5, 2, 5, 'Aniversário perfeito, trataram-nos super bem.'),
  (33, 5, 5, 3, 4, 'Dancei a noite toda.'),
  (34, 2, 3, 2, 1, 'Meia hora para ser atendido ao balcão.'),
  (35, 2, 2, 1, 2, 'Caro e com música repetida.'),
  (36, 5, 5, 4, 4, 'O pátio é o melhor sítio do Intendente.'),
  (37, 4, 5, 5, 3, 'Concerto estranho e incrível.'),
  (38, 4, 4, 4, 4, NULL),
  (39, 4, 3, 3, 4, 'Bom para o futebol, Guinness bem tirada.'),
  (40, 3, 2, 5, 4, 'Simples mas barato.'),
  (41, 4, 2, 5, 4, 'Primeira ginjinha, com elas!'),
  (42, 5, 5, 4, 4, 'Sala pequena, som excelente.'),
  (43, 4, 4, 4, 5, 'Ambiente calmo para conversar.'),
  (44, 5, 5, 3, 4, NULL),
  (45, 4, 5, 3, 3, 'Parece o Rio, só faltava a praia.'),
  (46, 4, 3, 4, 4, 'Conservas e vinho verde, combinação top.'),
  (47, 5, 5, 4, 4, 'Aulas de kizomba no início, depois festa.'),
  (48, 4, 5, 4, 3, 'Indie a sério, nada de reggaeton.'),
  (49, 5, 2, 5, 4, 'Tiny bar, must try!'),
  (50, 5, 4, 3, 4, 'Hidden on top of a car park, amazing view.');

insert into avaliacao_bebida (avb_che_id, avb_bsp_id, avb_nota, avb_comentario) values
  (1, 12, 4, NULL),
  (3, 8, 5, 'Melhor mojito do Cais.'),
  (11, 91, 4, NULL),
  (18, 15, 5, 'Equilíbrio perfeito.'),
  (18, 16, 4, NULL),
  (19, 20, 4, NULL),
  (19, 18, 3, 'Demasiado amargo.'),
  (20, 69, 5, 'Melhor que o do Red Frog.'),
  (21, 9, 3, NULL),
  (23, 55, 5, NULL),
  (25, 36, 4, NULL),
  (32, 67, 5, 'Caro mas valeu.'),
  (33, 72, 4, NULL),
  (35, 72, 2, 'Só gelo.'),
  (41, 47, 5, NULL),
  (45, 72, 4, 'Quase como em casa.'),
  (46, 39, 4, NULL),
  (49, 47, 5, NULL);

insert into noite (noi_uti_id, noi_iniciada_em, noi_terminada_em) values
  (1, '2026-10-02 19:40:00', '2026-10-03 02:40:00'),
  (1, '2026-10-30 22:10:00', '2026-10-31 02:30:00'),
  (2, '2026-10-03 23:40:00', '2026-10-04 07:00:00'),
  (2, '2026-11-08 00:05:00', '2026-11-08 05:30:00'),
  (3, '2026-10-11 00:40:00', '2026-10-11 07:30:00'),
  (3, '2026-11-22 01:10:00', '2026-11-22 07:00:00'),
  (4, '2026-10-14 17:40:00', '2026-10-15 00:30:00'),
  (4, '2026-11-18 18:05:00', '2026-11-18 22:00:00'),
  (5, '2026-10-09 21:35:00', '2026-10-10 04:00:00'),
  (6, '2026-10-16 22:10:00', '2026-10-17 02:45:00'),
  (6, '2026-11-13 21:40:00', '2026-11-14 02:00:00'),
  (7, '2026-10-25 00:35:00', '2026-10-25 06:30:00'),
  (7, '2026-11-29 01:05:00', '2026-11-29 07:00:00'),
  (8, '2026-10-08 21:10:00', '2026-10-09 01:30:00'),
  (8, '2026-10-22 21:40:00', '2026-10-23 02:00:00'),
  (8, '2026-11-12 21:10:00', '2026-11-13 01:30:00'),
  (8, '2026-11-26 22:05:00', '2026-11-27 01:10:00'),
  (9, '2026-10-17 22:05:00', '2026-10-18 04:00:00'),
  (10, '2026-10-04 18:10:00', '2026-10-04 22:30:00'),
  (10, '2026-11-01 17:10:00', '2026-11-02 02:15:00'),
  (11, '2026-10-10 22:40:00', '2026-10-11 05:30:00'),
  (12, '2026-10-17 23:05:00', '2026-10-18 03:15:00'),
  (12, '2026-11-14 20:10:00', '2026-11-15 01:00:00'),
  (13, '2026-11-07 22:40:00', '2026-11-08 06:30:00'),
  (14, '2026-10-11 23:40:00', '2026-10-12 02:45:00'),
  (14, '2026-11-01 00:10:00', '2026-11-01 03:15:00'),
  (15, '2026-10-15 20:10:00', '2026-10-16 00:30:00'),
  (15, '2026-11-20 21:40:00', '2026-11-21 04:00:00'),
  (16, '2026-10-18 19:10:00', '2026-10-19 00:45:00'),
  (16, '2026-11-25 18:40:00', '2026-11-25 21:45:00'),
  (17, '2026-10-03 20:05:00', '2026-10-03 23:10:00'),
  (18, '2026-10-25 20:40:00', '2026-10-26 01:15:00'),
  (20, '2026-11-01 00:40:00', '2026-11-01 06:30:00'),
  (21, '2026-10-23 20:10:00', '2026-10-24 04:00:00'),
  (22, '2026-11-07 00:10:00', '2026-11-07 05:45:00'),
  (23, '2026-10-20 18:00:00', '2026-10-20 23:15:00');

insert into consumo (con_noi_id, con_beb_id, con_spo_id, con_consumido_em) values
  (1, 5, 4, '2026-10-02 19:45:00'),
  (1, 12, 4, '2026-10-02 21:00:00'),
  (1, 4, 18, '2026-10-02 22:30:00'),
  (1, 9, 18, '2026-10-02 23:40:00'),
  (2, 4, 3, '2026-10-30 22:15:00'),
  (2, 10, 3, '2026-10-30 23:30:00'),
  (3, 1, 2, '2026-10-03 23:45:00'),
  (3, 1, 2, '2026-10-04 00:30:00'),
  (3, 1, 2, '2026-10-04 01:30:00'),
  (3, 7, 2, '2026-10-04 02:30:00'),
  (3, 1, 20, '2026-10-04 04:00:00'),
  (4, 2, 15, '2026-11-08 00:10:00'),
  (4, 2, 15, '2026-11-08 01:20:00'),
  (4, 9, 15, '2026-11-08 02:30:00'),
  (5, 2, 1, '2026-10-11 00:45:00'),
  (5, 5, 1, '2026-10-11 02:00:00'),
  (5, 9, 1, '2026-10-11 03:30:00'),
  (5, 9, 1, '2026-10-11 04:30:00'),
  (6, 5, 1, '2026-11-22 01:15:00'),
  (6, 7, 1, '2026-11-22 03:00:00'),
  (6, 9, 1, '2026-11-22 04:00:00'),
  (7, 1, 31, '2026-10-14 17:45:00'),
  (7, 2, 26, '2026-10-14 20:15:00'),
  (7, 14, 26, '2026-10-14 21:30:00'),
  (8, 12, 31, '2026-11-18 18:10:00'),
  (8, 9, 31, '2026-11-18 19:00:00'),
  (9, 3, 17, '2026-10-09 21:40:00'),
  (9, 3, 17, '2026-10-09 22:30:00'),
  (9, 8, 17, '2026-10-09 23:30:00'),
  (9, 3, 14, '2026-10-10 01:00:00'),
  (10, 3, 22, '2026-10-16 22:15:00'),
  (10, 3, 22, '2026-10-16 23:45:00'),
  (11, 1, 10, '2026-11-13 21:45:00'),
  (11, 1, 10, '2026-11-13 23:00:00'),
  (12, 7, 8, '2026-10-25 00:40:00'),
  (12, 7, 8, '2026-10-25 00:45:00'),
  (12, 5, 8, '2026-10-25 01:15:00'),
  (12, 7, 8, '2026-10-25 02:00:00'),
  (12, 5, 8, '2026-10-25 02:45:00'),
  (12, 9, 8, '2026-10-25 03:30:00'),
  (13, 2, 1, '2026-11-29 01:10:00'),
  (13, 2, 1, '2026-11-29 02:00:00'),
  (13, 7, 1, '2026-11-29 03:00:00'),
  (13, 2, 1, '2026-11-29 04:00:00'),
  (14, 11, 5, '2026-10-08 21:15:00'),
  (14, 10, 5, '2026-10-08 22:30:00'),
  (15, 6, 6, '2026-10-22 21:45:00'),
  (15, 11, 6, '2026-10-22 23:00:00'),
  (16, 11, 24, '2026-11-12 21:15:00'),
  (16, 4, 24, '2026-11-12 22:30:00'),
  (17, 10, 3, '2026-11-26 22:10:00'),
  (18, 1, 27, '2026-10-17 22:10:00'),
  (18, 1, 27, '2026-10-17 22:40:00'),
  (18, 6, 19, '2026-10-17 23:15:00'),
  (18, 1, 19, '2026-10-18 00:00:00'),
  (18, 5, 28, '2026-10-18 01:00:00'),
  (19, 12, 12, '2026-10-04 18:15:00'),
  (19, 9, 12, '2026-10-04 19:30:00'),
  (20, 1, 4, '2026-11-01 17:15:00'),
  (20, 10, 23, '2026-11-01 23:15:00'),
  (21, 4, 3, '2026-10-10 22:45:00'),
  (21, 2, 15, '2026-10-11 01:00:00'),
  (21, 7, 15, '2026-10-11 02:30:00'),
  (22, 9, 19, '2026-10-17 23:10:00'),
  (22, 9, 19, '2026-10-18 00:15:00'),
  (23, 14, 11, '2026-11-14 20:15:00'),
  (23, 9, 11, '2026-11-14 22:00:00'),
  (24, 5, 23, '2026-11-07 22:45:00'),
  (24, 10, 23, '2026-11-07 23:45:00'),
  (24, 6, 25, '2026-11-08 02:00:00'),
  (24, 9, 25, '2026-11-08 03:30:00'),
  (25, 1, 2, '2026-10-11 23:45:00'),
  (26, 6, 25, '2026-11-01 00:15:00'),
  (27, 1, 9, '2026-10-15 20:15:00'),
  (27, 3, 9, '2026-10-15 21:30:00'),
  (28, 1, 29, '2026-11-20 21:45:00'),
  (28, 1, 10, '2026-11-21 01:00:00'),
  (29, 2, 26, '2026-10-18 19:15:00'),
  (29, 2, 26, '2026-10-18 20:30:00'),
  (29, 13, 26, '2026-10-18 21:45:00'),
  (30, 1, 31, '2026-11-25 18:45:00'),
  (31, 8, 16, '2026-10-03 20:10:00'),
  (32, 2, 11, '2026-10-25 20:45:00'),
  (32, 2, 11, '2026-10-25 22:15:00'),
  (33, 6, 25, '2026-11-01 00:45:00'),
  (33, 6, 25, '2026-11-01 02:00:00'),
  (33, 9, 25, '2026-11-01 03:30:00'),
  (34, 3, 13, '2026-10-23 20:15:00'),
  (34, 3, 13, '2026-10-23 21:30:00'),
  (34, 6, 30, '2026-10-23 23:30:00'),
  (34, 9, 30, '2026-10-24 01:00:00'),
  (35, 1, 21, '2026-11-07 00:15:00'),
  (35, 5, 21, '2026-11-07 01:30:00'),
  (35, 1, 21, '2026-11-07 02:45:00'),
  (36, 8, 16, '2026-10-20 18:05:00'),
  (36, 12, 4, '2026-10-20 19:00:00'),
  (36, 1, 4, '2026-10-20 20:15:00');

insert into mensagem (men_spo_id, men_uti_id, men_texto, men_enviada_em) values
  (1, 3, 'Alguém no terraço? Está a começar o set.', '2026-11-21 04:10:00'),
  (1, 7, 'Estou lá em cima, junto à grade!', '2026-11-21 04:12:00'),
  (25, 14, 'Isto está uma seca, a música é sempre a mesma.', '2026-10-31 01:00:00'),
  (25, 20, 'Pede uma caipirinha e relaxa 😄', '2026-10-31 01:02:00'),
  (25, 14, 'Quem pediu a tua opinião?', '2026-10-31 01:05:00'),
  (4, 23, 'Is it always this busy at sunset?', '2026-10-20 19:10:00'),
  (4, 1, 'Ao fim de semana sim, durante a semana é mais calmo.', '2026-10-20 19:12:00');

insert into denuncia (den_men_id, den_uti_id_denunciante, den_uti_id_denunciado, den_texto_copia, den_motivo, den_criada_em) values
  (5, 20, 14, 'Quem pediu a tua opinião?', 'Comentário agressivo', '2026-10-31 01:06:00');

insert into bloqueio (blo_uti_id, blo_uti_id_bloqueado, blo_criado_em) values
  (20, 14, '2026-10-31 01:07:00');
```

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
