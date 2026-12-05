const router = require('express').Router();
const spotController = require('../controllers/spot.controller');
const auth = require('../middleware/auth.middleware.js');

router.get('/', spotController.listar);       // GET /api/spots?zona=2
router.get('/:id', spotController.obter);     // GET /api/spots/1
router.post('/:id/avaliacoes', auth, spotController.avaliar);   // POST /api/spots/1/avaliacoes

module.exports = router;
