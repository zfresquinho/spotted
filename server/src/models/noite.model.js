const db = require("../config/db");

// Fecha as noites "esquecidas": ativas mas sem bebidas há mais de 6 horas.
// O fim fica a hora da última bebida (ou o início, se não houver nenhuma).
exports.fecharParadas = async (id_utilizador) => {
    await db.query(
        `UPDATE noite n
         SET n.noi_terminada_em = COALESCE(
               (SELECT MAX(c.con_consumido_em) FROM consumo c WHERE c.con_noi_id = n.noi_id),
               n.noi_iniciada_em)
         WHERE n.noi_uti_id = ?
           AND n.noi_terminada_em IS NULL
           AND COALESCE(
               (SELECT MAX(c.con_consumido_em) FROM consumo c WHERE c.con_noi_id = n.noi_id),
               n.noi_iniciada_em) < NOW() - INTERVAL 6 HOUR`,
        [id_utilizador]
    );
};

exports.obterAtiva = async (id_utilizador) => {
    const [rows] = await db.query(
        `SELECT noi_id AS id, noi_uti_id AS idUtilizador, noi_iniciada_em AS dataInicio, noi_terminada_em AS dataFim
         FROM noite
         WHERE noi_uti_id = ? AND noi_terminada_em IS NULL`,
        [id_utilizador]
    );
    return rows[0]; // Retorna a primeira noite ativa encontrada ou undefined se não houver nenhuma
};


exports.criarNoite = async (id_utilizador) => {
    const [resultado] = await db.query(
        `INSERT INTO noite (noi_uti_id, noi_iniciada_em) VALUES (?, NOW())`,
        [id_utilizador]
    );
    return resultado.insertId; // Retorna o ID da nova noite criada
};

exports.adicionarConsumo = async (id_noite, id_bebida, quantidade) => {
    const [resultado] = await db.query(
        `INSERT INTO consumo (con_noi_id, con_beb_id, con_consumido_em) VALUES (?, ?, NOW())`,
        [id_noite, id_bebida]
    );
    return resultado.insertId; // Retorna o ID do novo consumo criado
};

exports.obterConsumos = async (id_noite) => {
    const [rows] = await db.query(
        `SELECT c.con_id           AS id,
       c.con_consumido_em AS consumidoEm,
       b.beb_id           AS idBebida,
       b.beb_nome         AS nome,
       b.beb_categoria    AS categoria,
       b.beb_volume_ml    AS volumeMl,
       b.beb_teor_alcool  AS teorAlcool
FROM consumo c
JOIN bebida b ON b.beb_id = c.con_beb_id
WHERE c.con_noi_id = ?
ORDER BY c.con_consumido_em`,
        [id_noite]
    );
    return rows; // Retorna todos os consumos da noite especificada
};

exports.obterConsumo = async (id) => {
    const [rows] = await db.query(
        `SELECT c.con_id           AS id,
       c.con_consumido_em AS consumidoEm,
       b.beb_id           AS idBebida,
       b.beb_nome         AS nome,
       b.beb_categoria    AS categoria,
       b.beb_volume_ml    AS volumeMl,
       b.beb_teor_alcool  AS teorAlcool
FROM consumo c
JOIN bebida b ON b.beb_id = c.con_beb_id
WHERE c.con_id = ?`,
        [id]
    );
    return rows[0] || null; // Retorna o primeiro consumo da noite especificada ou null se não houver nenhum
};
// Todas as noites da pessoa, da mais recente para a mais antiga,
// com quantas bebidas teve cada uma (LEFT JOIN: uma noite sem consumos conta 0).
exports.listarNoites = async (id_utilizador) => {
    const [rows] = await db.query(
        `SELECT n.noi_id           AS id,
                n.noi_iniciada_em  AS iniciadaEm,
                n.noi_terminada_em AS terminadaEm,
                COUNT(c.con_id)    AS nBebidas
         FROM noite n
         LEFT JOIN consumo c ON c.con_noi_id = n.noi_id
         WHERE n.noi_uti_id = ?
         GROUP BY n.noi_id
         ORDER BY n.noi_iniciada_em DESC`,
        [id_utilizador]
    );
    return rows;
};
