import express       from 'express';
import { waitForDB } from './db.mjs';
import authRouter     from './routes/auth.mjs';
import employeesRouter from './routes/employees.mjs';
import adminRouter    from './routes/admin.mjs';

const app  = express();
const PORT = process.env.PORT || 3000;

// Vulnerable: CORS completamente abierto
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin',  '*');
  res.setHeader('Access-Control-Allow-Headers', '*');
  res.setHeader('Access-Control-Allow-Methods', '*');
  next();
});

// Vulnerable: header X-Powered-By revela stack tecnológico
app.use((req, res, next) => {
  res.setHeader('X-Powered-By', 'Node.js/Express empresa-api v1.0');
  next();
});

app.use(express.json());

// Índice de endpoints — útil para reconocimiento
app.get('/', (_req, res) => {
  res.json({
    servicio: 'CFT Valparaíso — API REST Empresarial',
    version:  '1.0.0',
    endpoints: [
      'POST /api/auth/login',
      'POST /api/auth/register',
      'GET  /api/employees',
      'GET  /api/employees/search?q=<nombre>',
      'GET  /api/employees/:id',
      'GET  /api/admin/ping?host=<ip>',
      'GET  /api/admin/users',
      'GET  /api/admin/hint',
    ],
  });
});

app.use('/api/auth',      authRouter);
app.use('/api/employees', employeesRouter);
app.use('/api/admin',     adminRouter);

await waitForDB();
app.listen(PORT, '0.0.0.0', () => {
  console.log(`[*] API REST escuchando en 0.0.0.0:${PORT}`);
});
