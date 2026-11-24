-- =============================================================
-- Spotted — criação das tabelas segundo a convenção da UC
-- (prefixo de 3 letras por tabela em todas as colunas,
--  <pref>_id como chave primária, FK = <pref>_<pref da tabela referida>_id,
--  chaves estrangeiras no fim com ALTER TABLE ... ADD CONSTRAINT <tabela>_fk_<tabela referida>)
--
-- Mesma estrutura de database/create.sql (a usada pela API); só mudam os nomes.
-- Ficheiro para validação: NÃO é usado pelo servidor.
--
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
