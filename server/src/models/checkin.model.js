
// Model: operações SQL relacionadas com os check-ins
const db = require('../config/db');

// Procurar um Spot pelo seu identificador
exports.obterSpotPorId = async (idSpot) => {
    const [rows] = await db.query(
        `SELECT spo_id AS id, spo_latitude AS latitude, spo_longitude AS longitude
         FROM spot
         WHERE spo_id = ?`,
        [idSpot]
    );

    return rows[0] || null;
};

// Procurar um Spot através do código QR
exports.obterSpotPorCodigoQR = async (codigoQR) => {
    const [rows] = await db.query(
        `SELECT spo_id AS id, spo_latitude AS latitude, spo_longitude AS longitude
         FROM spot
         WHERE spo_codigo_qr = ?`,
        [codigoQR]
    );

    return rows[0] || null;
};

// Consultar check-in ativo de um utilizador num Spot
exports.obterAtivo = async (idUtilizador, idSpot) => {
    const [rows] = await db.query(
        `SELECT che_id AS id_checkin, che_uti_id AS id_utilizador, che_spo_id AS id_spot,
                che_metodo AS metodo, che_feito_em AS feito_em, che_terminado_em AS terminado_em
         FROM checkin
         WHERE che_uti_id = ?
           AND che_spo_id = ?
           AND che_terminado_em IS NULL
           AND che_feito_em >= NOW() - INTERVAL 4 HOUR
         ORDER BY che_feito_em DESC
         LIMIT 1`,
        [idUtilizador, idSpot]
    );

    return rows[0] || null;
};

// Criar check-in, evitando duplicações concorrentes
exports.criar = async ({ idUtilizador, idSpot, metodo }) => {
    if (!['GPS', 'QR'].includes(metodo)) {
        throw Object.assign(
            new Error('Método de check-in inválido.'),
            { status: 400 }
        );
    }

    const connection = await db.getConnection();

    try {
        await connection.beginTransaction();

        // Bloquear temporariamente o registo do utilizador
        const [utilizadores] = await connection.query(
            `SELECT uti_id
             FROM utilizador
             WHERE uti_id = ?
             FOR UPDATE`,
            [idUtilizador]
        );

        if (utilizadores.length === 0) {
            throw Object.assign(
                new Error('Utilizador não encontrado.'),
                { status: 404 }
            );
        }

        // Verificar se já existe um check-in ativo no mesmo Spot
        const [ativos] = await connection.query(
            `SELECT che_id AS id_checkin
             FROM checkin
             WHERE che_uti_id = ?
               AND che_spo_id = ?
               AND che_terminado_em IS NULL
               AND che_feito_em >= NOW() - INTERVAL 4 HOUR
             LIMIT 1`,
            [idUtilizador, idSpot]
        );

        if (ativos.length > 0) {
            await connection.commit();

            return {
                criado: false,
                idCheckin: ativos[0].id_checkin
            };
        }

        const [resultado] = await connection.query(
            `INSERT INTO checkin
                (che_uti_id, che_spo_id, che_metodo)
             VALUES (?, ?, ?)`,
            [idUtilizador, idSpot, metodo]
        );

        await connection.commit();

        return {
            criado: true,
            idCheckin: resultado.insertId
        };

    } catch (error) {
        await connection.rollback();
        throw error;

    } finally {
        connection.release();
    }
};

// Listar todos os check-ins ativos de um utilizador
exports.listarAtivos = async (idUtilizador) => {
    const [rows] = await db.query(
        `SELECT
            c.che_id       AS id_checkin,
            c.che_spo_id   AS id_spot,
            c.che_metodo   AS metodo,
            c.che_feito_em AS feito_em,
            s.spo_nome     AS spot_nome,
            (a.avs_id IS NOT NULL) AS avaliado
         FROM checkin c
         JOIN spot s ON s.spo_id = c.che_spo_id
         LEFT JOIN avaliacao_spot a ON a.avs_che_id = c.che_id
         WHERE c.che_uti_id = ?
           AND c.che_terminado_em IS NULL
           AND c.che_feito_em >= NOW() - INTERVAL 4 HOUR
         ORDER BY c.che_feito_em DESC`,
        [idUtilizador]
    );

    return rows;
};

// Terminar um check-in pertencente ao utilizador autenticado
exports.terminar = async (idCheckin, idUtilizador) => {
    const [resultado] = await db.query(
        `UPDATE checkin
         SET che_terminado_em = CURRENT_TIMESTAMP
         WHERE che_id = ?
           AND che_uti_id = ?
           AND che_terminado_em IS NULL`,
        [idCheckin, idUtilizador]
    );

    return resultado.affectedRows > 0;
};

// Um registo por spot visitado: quantas vezes lá foi e quando foi a última,
// do mais recente para o mais antigo.
exports.listarSpotsVisitados = async (idUtilizador) => {
    const [rows] = await db.query(
        `SELECT
            s.spo_id            AS id_spot,
            s.spo_nome          AS nome,
            z.zon_nome          AS zona,
            COUNT(c.che_id)     AS visitas,
            MAX(c.che_feito_em) AS ultima_visita
         FROM checkin c
         JOIN spot s ON s.spo_id = c.che_spo_id
         JOIN zona z ON z.zon_id = s.spo_zon_id
         WHERE c.che_uti_id = ?
         GROUP BY s.spo_id, s.spo_nome, z.zon_nome
         ORDER BY ultima_visita DESC`,
        [idUtilizador]
    );
    return rows;
};
