const db = require("../config/db");

exports.obteremail = async (email) => {
  const [rows] = await db.query(
    "SELECT uti_id FROM utilizador WHERE uti_email = ?",
    [email],
  );
  return rows[0] || null;
};

exports.criarutilizador = async (nome, email, passwordHash, datanascimento) => {
  const [resultado] = await db.query(
    "INSERT INTO utilizador (uti_nome, uti_email, uti_password_hash, uti_data_nascimento, uti_aceitou_rgpd_em) VALUES (?, ?, ?, ?,  NOW())",
    [nome, email, passwordHash, datanascimento],
  );
  return resultado.insertId;
};

exports.obterutilizador = async (email, password) => {
  const [rows] = await db.query(
    "SELECT uti_id AS id_utilizador, uti_password_hash AS password_hash FROM utilizador WHERE uti_email = ?",
    [email],
  );
  return rows[0] || null;
};

exports.obterPerfil = async (id) => {
  const [rows] = await db.query(
    `SELECT uti_peso_kg AS pesoKg, uti_sexo AS sexo
         FROM utilizador
         WHERE uti_id = ?`,
    [id],
  );
  return rows[0] || null;
};

exports.adicionarpeso = async (id, pesoKg) => {
  const [resultados] = await db.query(
    "UPDATE utilizador SET uti_peso_kg = ? WHERE uti_id = ?",
    [pesoKg, id],
  );
  return resultados.affectedRows > 0;
};

exports.adicionarsexo = async (id, sexo) => {
  const [resultado] = await db.query(
    "UPDATE utilizador SET uti_sexo = ? WHERE uti_id = ?",
    [sexo, id],
  );
  return resultado.affectedRows > 0;
};

exports.alterarEmail = async (id, email) => {
  const [resultado] = await db.query(
    "UPDATE utilizador SET uti_email = ? WHERE uti_id = ?",
    [email, id],
  );
  return resultado.affectedRows > 0;
};

exports.obterAccount = async (id) => {
  const [rows] = await db.query(
    `SELECT uti_nome            AS nome,
                uti_email           AS email,
                uti_peso_kg         AS pesoKg,
                uti_sexo            AS sexo,
                uti_data_nascimento AS dataNascimento
         FROM utilizador
         WHERE uti_id = ?`,

    [id],
  );
  return rows[0] || null;
};

exports.exportarDados = async (id) => {
  const [conta] = await db.query(
    `SELECT uti_nome AS nome, uti_email AS email, uti_data_nascimento AS dataNascimento,
            uti_peso_kg AS pesoKg, uti_sexo AS sexo, uti_criado_em AS criadoEm
     FROM utilizador WHERE uti_id = ?`, [id]);
  if (!conta[0]) return null;

  const [checkins] = await db.query(
    `SELECT s.spo_nome AS spot, c.che_metodo AS metodo, c.che_feito_em AS feitoEm, c.che_terminado_em AS terminadoEm
     FROM checkin c JOIN spot s ON s.spo_id = c.che_spo_id
     WHERE c.che_uti_id = ? ORDER BY c.che_feito_em DESC`, [id]);

  const [avaliacoes] = await db.query(
    `SELECT s.spo_nome AS spot, a.avs_ambiente AS ambiente, a.avs_musica AS musica,
            a.avs_preco AS preco, a.avs_servico AS servico,
            a.avs_comentario AS comentario, a.avs_criada_em AS criadaEm
     FROM avaliacao_spot a
     JOIN checkin c ON c.che_id = a.avs_che_id
     JOIN spot s ON s.spo_id = c.che_spo_id
     WHERE c.che_uti_id = ?`, [id]);

  const [avaliacoesBebidas] = await db.query(
    `SELECT COALESCE(bs.bsp_nome_na_carta, b.beb_nome) AS bebida, ab.avb_nota AS nota,
            ab.avb_comentario AS comentario, ab.avb_criada_em AS criadaEm
     FROM avaliacao_bebida ab
     JOIN checkin c ON c.che_id = ab.avb_che_id
     JOIN bebida_spot bs ON bs.bsp_id = ab.avb_bsp_id
     JOIN bebida b ON b.beb_id = bs.bsp_beb_id
     WHERE c.che_uti_id = ?`, [id]);

  const [consumos] = await db.query(
    `SELECT b.beb_nome AS bebida, co.con_consumido_em AS consumidoEm, n.noi_iniciada_em AS noite
     FROM consumo co
     JOIN noite n ON n.noi_id = co.con_noi_id
     JOIN bebida b ON b.beb_id = co.con_beb_id
     WHERE n.noi_uti_id = ? ORDER BY co.con_consumido_em DESC`, [id]);

  const [mensagens] = await db.query(
    `SELECT s.spo_nome AS spot, m.men_texto AS texto, m.men_enviada_em AS enviadaEm
     FROM mensagem m JOIN spot s ON s.spo_id = m.men_spo_id
     WHERE m.men_uti_id = ?`, [id]);

  return { conta: conta[0], checkins, avaliacoes, avaliacoesBebidas, consumos, mensagens };
};

exports.eliminar = async (id) => {
  const [resultado] = await db.query(
    "DELETE FROM utilizador WHERE uti_id = ?",
    [id],
  );
  return resultado.affectedRows > 0;
};
