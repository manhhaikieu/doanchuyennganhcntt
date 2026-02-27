const sql = require('mssql');
require('dotenv').config();

const isWindowsAuth = (process.env.SQL_AUTH || '').toLowerCase() === 'windows';
const rawServer = process.env.SQL_SERVER || 'localhost';
const portEnv = process.env.SQL_PORT ? parseInt(process.env.SQL_PORT, 10) : undefined;
const hasInstance = rawServer.includes('\\');
const [serverHost, instanceName] = hasInstance ? rawServer.split('\\') : [rawServer, undefined];

const sqlConfig = isWindowsAuth
  ? {
      server: serverHost,
      database: process.env.SQL_DATABASE,
      driver: 'msnodesqlv8',
      options: {
        trustedConnection: true,
        trustServerCertificate: process.env.SQL_TRUST_SERVER_CERTIFICATE === 'true',
        ...(portEnv ? { port: portEnv } : {}),
        ...(!portEnv && instanceName ? { instanceName } : {})
      }
    }
  : {
      user: process.env.SQL_USER,
      password: process.env.SQL_PASSWORD,
      server: serverHost,
      database: process.env.SQL_DATABASE,
      options: {
        encrypt: process.env.SQL_ENCRYPT === 'true',
        trustServerCertificate: process.env.SQL_TRUST_SERVER_CERTIFICATE === 'true',
        ...(portEnv ? { port: portEnv } : {}),
        ...(!portEnv && instanceName ? { instanceName } : {})
      }
    };

let pool = null;

async function getPool() {
  if (!pool) {
    pool = await sql.connect(sqlConfig);
    console.log('✓ Connected to SQL Server');
  }
  return pool;
}

function parseJSON(str) {
  if (!str) return null;
  try {
    return JSON.parse(str);
  } catch {
    return null;
  }
}

module.exports = { getPool, sql, parseJSON };
