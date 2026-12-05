-- =============================================================
-- Spotted — pesquisas relevantes (ilustram o uso da BD na app)
-- Uso: mysql -u root -p spotted < database/queries.sql
-- =============================================================
USE spotted;
SET NAMES utf8mb4;

-- Q1. Spots de uma zona com média global e n.º de avaliações (mapa / lista)
SELECT s.spo_id, s.spo_nome, t.tip_nome AS tipo, s.spo_nivel_preco,
       ROUND(AVG((a.avs_ambiente + a.avs_musica + a.avs_preco + a.avs_servico) / 4), 2) AS media,
       COUNT(a.avs_id) AS n_avaliacoes
FROM spot s
JOIN tipo_spot t        ON t.tip_id = s.spo_tip_id
LEFT JOIN checkin c     ON c.che_spo_id = s.spo_id
LEFT JOIN avaliacao_spot a ON a.avs_che_id = c.che_id
WHERE s.spo_zon_id = 2
GROUP BY s.spo_id, s.spo_nome, t.tip_nome, s.spo_nivel_preco
ORDER BY media DESC;

-- Q2. Top 5 spots por média bayesiana (C = 5 avaliações, m = média global)
WITH notas AS (
  SELECT c.che_spo_id AS id_spot, (a.avs_ambiente + a.avs_musica + a.avs_preco + a.avs_servico) / 4 AS nota
  FROM avaliacao_spot a JOIN checkin c ON c.che_id = a.avs_che_id
), global AS (SELECT AVG(nota) AS m FROM notas)
SELECT s.spo_nome,
       COUNT(n.nota) AS n,
       ROUND((5 * g.m + SUM(n.nota)) / (5 + COUNT(n.nota)), 2) AS media_bayesiana
FROM spot s JOIN notas n ON n.id_spot = s.spo_id CROSS JOIN global g
GROUP BY s.spo_id, s.spo_nome, g.m
ORDER BY media_bayesiana DESC
LIMIT 5;

-- Q3. Pessoas com check-in nas últimas 4 horas por spot ("quem está lá agora")
SELECT s.spo_nome, COUNT(DISTINCT c.che_uti_id) AS pessoas_agora
FROM spot s
JOIN checkin c ON c.che_spo_id = s.spo_id
WHERE c.che_feito_em >= NOW() - INTERVAL 4 HOUR
GROUP BY s.spo_id, s.spo_nome
ORDER BY pessoas_agora DESC;

-- Q4. Cocktail mais bem avaliado em cada spot
SELECT nome_spot, bebida, media FROM (
  SELECT s.spo_nome AS nome_spot,
         COALESCE(bs.bsp_nome_na_carta, b.beb_nome) AS bebida,
         ROUND(AVG(ab.avb_nota), 2) AS media,
         RANK() OVER (PARTITION BY s.spo_id ORDER BY AVG(ab.avb_nota) DESC) AS pos
  FROM avaliacao_bebida ab
  JOIN bebida_spot bs ON bs.bsp_id = ab.avb_bsp_id
  JOIN bebida b       ON b.beb_id = bs.bsp_beb_id
  JOIN spot s         ON s.spo_id = bs.bsp_spo_id
  WHERE b.beb_categoria = 'Cocktail'
  GROUP BY s.spo_id, s.spo_nome, bs.bsp_id, bebida
) r WHERE pos = 1;

-- Q5. Gramas de álcool por consumo numa noite (entrada do cálculo de Widmark na app)
SELECT c.con_consumido_em, b.beb_nome, b.beb_volume_ml, b.beb_teor_alcool,
       ROUND(b.beb_volume_ml * b.beb_teor_alcool / 100 * 0.789, 1) AS gramas_alcool
FROM consumo c JOIN bebida b ON b.beb_id = c.con_beb_id
WHERE c.con_noi_id = 1
ORDER BY c.con_consumido_em;

-- Q6. O utilizador tem check-in ativo no spot? (controlo de acesso ao chat)
SELECT EXISTS (
  SELECT 1 FROM checkin
  WHERE che_uti_id = 1 AND che_spo_id = 1 AND che_feito_em >= NOW() - INTERVAL 4 HOUR
) AS pode_entrar_no_chat;

-- Q7. Limpeza das mensagens expiradas (corre às 06:00 no servidor)
-- DELETE FROM mensagem WHERE men_enviada_em < CURDATE() + INTERVAL 6 HOUR;
