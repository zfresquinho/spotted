// Controller: valida o pedido, chama o model e formata a resposta
const Spot = require('../models/spot.model');
const Checkin = require('../models/checkin.model');
const Avaliacao = require('../models/avaliacao.model');

exports.listar = async (req, res, next) => {
  try {
    const zona = req.query.zona ? Number(req.query.zona) : null;
    res.json(await Spot.listar({ zona }));
  } catch (e) { next(e); }
};

exports.obter = async (req, res, next) => {
  try {
    const spot = await Spot.obterPorId(Number(req.params.id));
    if (!spot) return res.status(404).json({ erro: 'Spot não encontrado' });
    res.json(spot);
  } catch (e) { next(e); }
};

exports.avaliar = async (req, res, next) => {
  try {
    const idSpot = Number(req.params.id);
    const { ambiente, musica, preco, servico, comentario } = req.body;

    const notas = [ambiente, musica, preco, servico];
    if (!notas.every((n) => Number.isInteger(n) && n >= 1 && n <= 5)) {
      return res.status(400).json({ erro: 'As notas têm de ser números inteiros de 1 a 5.' });
    }

    const checkin = await Checkin.obterAtivo(req.utilizadorId, idSpot);
    if (!checkin) {
      return res.status(403).json({ erro: 'Precisas de check-in neste spot para avaliar.' });
    }

    await Avaliacao.criar({ idCheckin: checkin.id_checkin, ambiente, musica, preco, servico, comentario });
    res.status(201).json({ mensagem: 'Avaliação publicada.' });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ erro: 'Já avaliaste esta visita.' });
    }
    next(e);
  }
};
