// Model: operações SQL relacionadas com as avaliações de spots
const db = require('../config/db');

exports.criar = async ({ idCheckin, ambiente, musica, preco, servico, comentario }) => {
  const [resultado] = await db.query(
    `INSERT INTO avaliacao_spot (avs_che_id, avs_ambiente, avs_musica, avs_preco, avs_servico, avs_comentario)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [idCheckin, ambiente, musica, preco, servico, comentario || null]
  );
  return resultado.insertId;
};

// RF15: avaliação de uma bebida da carta, ligada ao check-in.
exports.criarBebida = async ({ idCheckin, idBebidaSpot, nota, comentario }) => {
  const [resultado] = await db.query(
    `INSERT INTO avaliacao_bebida (avb_che_id, avb_bsp_id, avb_nota, avb_comentario)
     VALUES (?, ?, ?, ?)`,
    [idCheckin, idBebidaSpot, nota, comentario || null]
  );
  return resultado.insertId;
};
