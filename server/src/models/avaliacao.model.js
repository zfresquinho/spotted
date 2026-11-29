// Model: operações SQL relacionadas com as avaliações de spots
const db = require('../config/db');

exports.criar = async ({ idCheckin, ambiente, musica, preco, servico, comentario }) => {
  const [resultado] = await db.query(
    `INSERT INTO avaliacao_spot (id_checkin, ambiente, musica, preco, servico, comentario)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [idCheckin, ambiente, musica, preco, servico, comentario || null]
  );
  return resultado.insertId;
};
