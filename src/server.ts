process.on('uncaughtException', (error) => {
  console.error('Error no capturado:', error);
});
process.on('unhandledRejection', (reason) => {
  console.error('Promesa rechazada no manejada:', reason);
});

import express, { Request, Response, NextFunction } from 'express';
import path from 'path';
import cors from 'cors';
import fs from 'fs';
import { config, validarConfig } from './config/env';
import { inicializarBaseDatos } from './database/migrations';
import gastosRoutes from './routes/gastos.routes';

const app = express();

app.use(cors());
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));
app.use(express.static(path.resolve(process.cwd(), 'public')));
app.use('/uploads', express.static(path.resolve(process.cwd(), 'uploads')));

app.get('/health', (_req: Request, res: Response) => {
  res.json({ ok: true, status: 'running', timestamp: new Date().toISOString() });
});

app.use('/api', gastosRoutes);

app.use((err: Error, _req: Request, res: Response, _next: NextFunction) => {
  console.error('[error-handler]', err);
  res.status(500).json({ ok: false, error: 'Error interno del servidor' });
});

app.get('*', (_req: Request, res: Response) => {
  res.sendFile(path.resolve(process.cwd(), 'public', 'index.html'));
});

async function main(): Promise<void> {
  try {
    validarConfig();
    console.log('✅ Variables de entorno cargadas correctamente');
  } catch (error) {
    console.error('⚠️', error instanceof Error ? error.message : error);
  }

  if (!fs.existsSync(path.resolve(process.cwd(), 'data'))) {
    fs.mkdirSync(path.resolve(process.cwd(), 'data'), { recursive: true });
  }

  try {
    await inicializarBaseDatos();
    console.log('✅ Base de datos lista');
  } catch (error) {
    console.error('❌ Error al inicializar la base de datos:', error);
  }

  app.listen(config.port, () => {
    console.log(`🚀 Servidor GastoVoz corriendo en http://localhost:${config.port}`);
  });
}

void main();
