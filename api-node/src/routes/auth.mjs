import { Router } from 'express';
import jwt from 'jsonwebtoken';
import { getPool } from '../db.mjs';

const router = Router();
const JWT_SECRET = process.env.JWT_SECRET || 'secret';

// Vulnerable: sin rate limiting → fuerza bruta posible
// Vulnerable: passwords almacenadas en texto plano en la DB
router.post('/login', async (req, res) => {
  const { username, password } = req.body ?? {};

  if (!username || !password) {
    return res.status(400).json({ error: 'username y password son requeridos' });
  }

  try {
    const pool = await getPool();
    const [rows] = await pool.query(
      'SELECT * FROM api_usuarios WHERE username = ? AND password = ? AND activo = 1',
      [username, password]
    );

    if (rows.length === 0) {
      return res.status(401).json({ error: 'Credenciales incorrectas' });
    }

    const user = rows[0];
    // Vulnerable: JWT_SECRET débil ("secret") — crackeable con hashcat / jwt.io
    const token = jwt.sign(
      { id: user.id, username: user.username, role: user.role },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({ token, role: user.role, message: `Bienvenido, ${user.username}` });
  } catch (err) {
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

// Vulnerable: mass assignment — el cliente puede enviar role:"admin" y se acepta sin validar
router.post('/register', async (req, res) => {
  const { username, password, role } = req.body ?? {};

  if (!username || !password) {
    return res.status(400).json({ error: 'username y password son requeridos' });
  }

  try {
    const pool = await getPool();
    const assignedRole = role ?? 'user';   // <-- acepta role del body directamente

    await pool.query(
      'INSERT INTO api_usuarios (username, password, role) VALUES (?, ?, ?)',
      [username, password, assignedRole]
    );

    res.status(201).json({ message: 'Usuario creado', username, role: assignedRole });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ error: 'El usuario ya existe' });
    }
    res.status(500).json({ error: 'Error interno del servidor' });
  }
});

export default router;
