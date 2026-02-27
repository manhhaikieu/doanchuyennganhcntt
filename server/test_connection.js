const sql = require('mssql');
require('dotenv').config();

const isWindowsAuth = (process.env.SQL_AUTH || '').toLowerCase() === 'windows';
const rawServer = process.env.SQL_SERVER || 'localhost';
const portEnv = process.env.SQL_PORT ? parseInt(process.env.SQL_PORT, 10) : undefined;
const hasInstance = rawServer.includes('\\');
const [serverHost, instanceName] = hasInstance ? rawServer.split('\\') : [rawServer, undefined];

const config = isWindowsAuth
  ? {
      // Windows Authentication requires msnodesqlv8 driver
      server: serverHost,
      database: process.env.SQL_DATABASE,
      driver: 'msnodesqlv8',
      options: {
        trustedConnection: true,
        trustServerCertificate: process.env.SQL_TRUST_SERVER_CERTIFICATE === 'true',
        ...(instanceName ? { instanceName } : {})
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

async function testConnection() {
  try {
    console.log('Testing connection with config:', {
      server: config.server,
      database: config.database,
      user: config.user,
      port: config.options?.port,
      instanceName: config.options?.instanceName
    });
    await sql.connect(config);
    console.log('✓ Connected to SQL Server successfully!');
    await sql.close();
    process.exit(0);
  } catch (err) {
    console.error('✗ Connection failed:', err.message);
    console.error('Full error:', err);
    process.exit(1);
  }
}

testConnection();
