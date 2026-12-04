const db = require("../config/db");

exports.obteremail = async (email) => {
  const [rows] = await db.query(
    "SELECT id_utilizador FROM utilizador WHERE email = ?",
    [email],
  );
  return rows[0] || null;
};

exports.criarutilizador = async (nome, email, passwordHash, datanascimento) => {
  const [resultado] = await db.query(
    "INSERT INTO utilizador (nome, email, password_hash, data_nascimento, aceitou_rgpd_em) VALUES (?, ?, ?, ?,  NOW())",
    [nome, email, passwordHash, datanascimento],
  );
  return resultado.insertId;
};

exports.obterutilizador = async (email, password) => {
  const [rows] = await db.query(
    "SELECT id_utilizador, password_hash FROM utilizador WHERE email = ?",
    [email],
  );
  return rows[0] || null;
};

exports.obterPerfil = async (id) => {
  const [rows] = await db.query(
    `SELECT peso_kg AS pesoKg, sexo
         FROM utilizador
         WHERE id_utilizador = ?`,
    [id],
  );
  return rows[0] || null;
};

exports.adicionarpeso = async (id, pesoKg) => {
  const [resultados] = await db.query(
    "UPDATE utilizador SET peso_kg = ? WHERE id_utilizador = ?",
    [pesoKg, id],
  );
  return resultados.affectedRows > 0;
};

exports.adicionarsexo = async (id, sexo) => {
  const [resultado] = await db.query(
    "UPDATE utilizador SET sexo = ? WHERE id_utilizador = ?",
    [sexo, id],
  );
  return resultado.affectedRows > 0;
};

exports.obterAccount = async (id) => {
  const [rows] = await db.query(
    `SELECT nome,
                email,
                peso_kg         AS pesoKg,
                sexo,
                data_nascimento AS dataNascimento
         FROM utilizador
         WHERE id_utilizador = ?`,

    [id],
  );
  return rows[0] || null;
};

exports.exportarDados = async (id) => {
  const [conta] = await db.query(
    `SELECT nome, email, data_nascimento AS dataNascimento, peso_kg AS pesoKg,
            sexo, criado_em AS criadoEm
     FROM utilizador WHERE id_utilizador = ?`, [id]);
  if (!conta[0]) return null;

  const [checkins] = await db.query(
    `SELECT s.nome AS spot, c.metodo, c.feito_em AS feitoEm, c.terminado_em AS terminadoEm
     FROM checkin c JOIN spot s ON s.id_spot = c.id_spot
     WHERE c.id_utilizador = ? ORDER BY c.feito_em DESC`, [id]);

  const [avaliacoes] = await db.query(
    `SELECT s.nome AS spot, a.ambiente, a.musica, a.preco, a.servico,
            a.comentario, a.criada_em AS criadaEm
     FROM avaliacao_spot a
     JOIN checkin c ON c.id_checkin = a.id_checkin
     JOIN spot s ON s.id_spot = c.id_spot
     WHERE c.id_utilizador = ?`, [id]);

  const [avaliacoesBebidas] = await db.query(
    `SELECT COALESCE(bs.nome_na_carta, b.nome) AS bebida, ab.nota,
            ab.comentario, ab.criada_em AS criadaEm
     FROM avaliacao_bebida ab
     JOIN checkin c ON c.id_checkin = ab.id_checkin
     JOIN bebida_spot bs ON bs.id_bebida_spot = ab.id_bebida_spot
     JOIN bebida b ON b.id_bebida = bs.id_bebida
     WHERE c.id_utilizador = ?`, [id]);

  const [consumos] = await db.query(
    `SELECT b.nome AS bebida, co.consumido_em AS consumidoEm, n.iniciada_em AS noite
     FROM consumo co
     JOIN noite n ON n.id_noite = co.id_noite
     JOIN bebida b ON b.id_bebida = co.id_bebida
     WHERE n.id_utilizador = ? ORDER BY co.consumido_em DESC`, [id]);

  const [mensagens] = await db.query(
    `SELECT s.nome AS spot, m.texto, m.enviada_em AS enviadaEm
     FROM mensagem m JOIN spot s ON s.id_spot = m.id_spot
     WHERE m.id_utilizador = ?`, [id]);

  return { conta: conta[0], checkins, avaliacoes, avaliacoesBebidas, consumos, mensagens };
};

exports.eliminar = async (id) => {
  const [resultado] = await db.query(
    "DELETE FROM utilizador WHERE id_utilizador = ?",
    [id],
  );
  return resultado.affectedRows > 0;
};
