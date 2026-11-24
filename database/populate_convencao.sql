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
