import { Router } from 'express';
import { gastosController } from '../controllers/gastos.controller';
import { upload } from '../services/audio.service';

const router = Router();

router.get('/categorias', gastosController.obtenerCategorias);
router.get('/metodos-pago', gastosController.obtenerMetodosPago);
router.get('/estadisticas', gastosController.obtenerEstadisticas);
router.post('/gasto-voz', upload.single('audio'), gastosController.procesarAudio);
router.get('/gastos', gastosController.listarGastos);
router.post('/gastos', gastosController.crearGasto);
router.get('/gastos/:id', gastosController.obtenerGasto);
router.put('/gastos/:id', gastosController.actualizarGasto);
router.delete('/gastos/:id', gastosController.eliminarGasto);

export default router;
