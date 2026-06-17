import { Router }   from 'express';
import { exec }     from 'child_process';
import { getPool }  from '../db.mjs';
import { verifyToken, requireAdmin } from '../middleware/auth.mjs';

const router = Router();

// GET /api/admin/ping?host=  ← Command Injection
// El parámetro host se concatena directamente en exec() sin ninguna sanitización.
// Payload de explotación: ?host=;cat+/flag_api.txt
router.get('/ping', verifyToken, requireAdmin, (req, res) => {
  const { host } = req.query;

  if (!host) {
    return res.status(400).json({ error: 'Parámetro host requerido. Ej: ?host=10.50.20.20' });
  }

  exec(`ping -c 2 ${host}`, { timeout: 6000 }, (_err, stdout, stderr) => {
    res.json({ host, output: stdout || stderr });
  });
});

// GET /api/admin/users — expone tabla api_usuarios con passwords en texto plano
router.get('/users', verifyToken, requireAdmin, async (_req, res) => {
  try {
    const pool = await getPool();
    const [rows] = await pool.query('SELECT * FROM api_usuarios');
    res.json(rows);
  } catch {
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

// GET /api/admin/hint — pista desde la DB para orientar hacia el command injection
router.get('/hint', verifyToken, requireAdmin, async (_req, res) => {
  try {
    const pool = await getPool();
    const [rows] = await pool.query('SELECT pista FROM _flag_api WHERE id = 1');
    res.json(rows[0] ?? { pista: 'Sin pista disponible' });
  } catch {
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

export default router;
