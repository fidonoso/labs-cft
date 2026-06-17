import mysql from 'mysql2/promise';

let pool;

export async function getPool() {
  if (!pool) {
    pool = mysql.createPool({
      host:     process.env.DB_HOST || '10.50.20.20',
      user:     process.env.DB_USER || 'root',
      password: process.env.DB_PASS || 'root_compromised_pass',
      database: process.env.DB_NAME || 'cft_valparaiso',
      waitForConnections: true,
      connectionLimit: 10,
    });
  }
  return pool;
}

export async function waitForDB(retries = 15, delayMs = 3000) {
  for (let i = 1; i <= retries; i++) {
    try {
      const pool = await getPool();
      await pool.query('SELECT 1');
      console.log('[*] Conexión a MySQL establecida');
      return;
    } catch {
      console.log(`[!] MySQL no disponible, reintentando... (${i}/${retries})`);
      await new Promise(r => setTimeout(r, delayMs));
    }
  }
  throw new Error('No se pudo conectar a MySQL después de varios intentos');
}
