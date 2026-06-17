import { Router } from 'express';
import { getPool } from '../db.mjs';
import { verifyToken } from '../middleware/auth.mjs';

const router = Router();

// GET /api/employees — lista todos; no filtra campos sensibles (salario, teléfono)
router.get('/', verifyToken, async (_req, res) => {
  try {
    const pool = await getPool();
    const [rows] = await pool.query('SELECT * FROM empleados');
    res.json(rows);
  } catch {
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

// GET /api/employees/search?q=  ← SQL Injection por concatenación directa
router.get('/search', verifyToken, async (req, res) => {
  const q = req.query.q ?? '';
  try {
    const pool = await getPool();
    // Vulnerable: q se interpola directamente en la query sin parametrizar
    const [rows] = await pool.query(
      `SELECT id, nombre, apellido, cargo, departamento, email
         FROM empleados
        WHERE nombre LIKE '%${q}%'
           OR apellido LIKE '%${q}%'`
    );
    res.json(rows);
  } catch (err) {
    // Vulnerable: expone el mensaje de error SQL completo al cliente
    res.status(500).json({ error: err.message });
  }
});

// GET /api/employees/:id  ← IDOR: cualquier usuario autenticado accede a cualquier registro
router.get('/:id', verifyToken, async (req, res) => {
  try {
    const pool = await getPool();
    const [rows] = await pool.query(
      'SELECT * FROM empleados WHERE id = ?',
      [req.params.id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ error: 'Empleado no encontrado' });
    }
    // Sin verificar si req.user tiene permiso sobre este recurso
    res.json(rows[0]);
  } catch {
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

export default router;
