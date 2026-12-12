// Model: único sítio onde se escreve SQL para a entidade Spot
const db = require('../config/db');

const BASE = `
  SELECT s.spo_id AS id, s.spo_nome AS nome, s.spo_descricao AS descricao, s.spo_morada AS morada,
         s.spo_latitude AS latitude, s.spo_longitude AS longitude, s.spo_nivel_preco AS nivelPreco,
         s.spo_hora_abertura AS horaAbertura, s.spo_hora_fecho AS horaFecho,
         z.zon_nome AS zona, t.tip_nome AS tipo,
         ROUND(AVG((a.avs_ambiente + a.avs_musica + a.avs_preco + a.avs_servico) / 4), 2) AS media,
         COUNT(a.avs_id) AS nAvaliacoes,
         -- RF18: pessoas com check-in ativo agora (mesma regra da ficha: sem checkout e < 4 h)
         (SELECT COUNT(*) FROM checkin c2
           WHERE c2.che_spo_id = s.spo_id
             AND c2.che_terminado_em IS NULL
             AND c2.che_feito_em > NOW() - INTERVAL 4 HOUR) AS pessoasAgora
  FROM spot s
  JOIN zona z ON z.zon_id = s.spo_zon_id
  JOIN tipo_spot t ON t.tip_id = s.spo_tip_id
  LEFT JOIN checkin c ON c.che_spo_id = s.spo_id
  LEFT JOIN avaliacao_spot a ON a.avs_che_id = c.che_id`;

const GROUP = ' GROUP BY s.spo_id, z.zon_nome, t.tip_nome';

exports.listar = async ({ zona }) => {
  const sql = BASE + (zona ? ' WHERE s.spo_zon_id = ?' : '') + GROUP + ' ORDER BY s.spo_nome';
  const [rows] = await db.query(sql, zona ? [zona] : []);
  return rows;
};

exports.obterPorId = async (id) => {
  const [rows] = await db.query(BASE + ' WHERE s.spo_id = ?' + GROUP, [id]);
  const spot = rows[0];
  if(!spot) return null;
  const [detalhe] = await db.query(`
    SELECT ROUND(AVG(a.avs_ambiente), 1) AS mediaAmbiente,
           ROUND(AVG(a.avs_musica), 1)   AS mediaMusica,
           ROUND(AVG(a.avs_preco), 1)    AS mediaPreco,
           ROUND(AVG(a.avs_servico), 1)  AS mediaServico,
           (SELECT COUNT(*) FROM checkin c2
             WHERE c2.che_spo_id = ?
               AND c2.che_terminado_em IS NULL
               AND c2.che_feito_em > NOW() - INTERVAL 4 HOUR) AS pessoasAgora
    FROM checkin c
    LEFT JOIN avaliacao_spot a ON a.avs_che_id = c.che_id
    WHERE c.che_spo_id = ?`, [id, id]);

    const [cocktails] = await db.query(`
  SELECT COALESCE(bs.bsp_nome_na_carta, b.beb_nome) AS nome,
         ROUND(AVG(ab.avb_nota), 1)                  AS media
  FROM bebida_spot bs
  JOIN bebida b            ON b.beb_id = bs.bsp_beb_id
  JOIN avaliacao_bebida ab ON ab.avb_bsp_id = bs.bsp_id
  WHERE bs.bsp_spo_id = ?
  GROUP BY bs.bsp_id, nome
  ORDER BY media DESC
  LIMIT 3`, [id]);

  return  {...spot, ...detalhe[0], cocktails };
};
