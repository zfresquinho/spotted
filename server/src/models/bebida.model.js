const db = require("../config/db");

exports.listar = async () => {
    const [rows] = await db.query (
        `SELECT beb_id AS id, beb_nome AS nome, beb_categoria AS categoria,
            beb_volume_ml AS volumeMl, beb_teor_alcool AS teorAlcool
     FROM bebida
     ORDER BY beb_categoria, beb_nome` 
    )
    return rows;
};


exports.obterporId = async (id) => {
    const [rows] = await db.query(
        `SELECT beb_id AS id, beb_nome AS nome, beb_categoria AS categoria,
            beb_volume_ml AS volumeMl, beb_teor_alcool AS teorAlcool
         FROM bebida
         WHERE beb_id = ?`,
        [id]
    );
    return rows[0] || null; // Retorna a primeira bebida encontrada ou null se não houver nenhuma
};
