import { config } from 'dotenv'
import { expand } from 'dotenv-expand'
import { defineConfig } from '@adonisjs/lucid'

expand(config())

const dbConfig = defineConfig({
  connection: process.env.DB_CONNECTION || 'pg',
  connections: {
    sqlite: {
      client: 'better-sqlite3',
      connection: {
        filename: process.env.DATABASE_URL || './tmp/db.sqlite3',
      },
      useNullAsDefault: true,
      migrations: {
        naturalSort: true,
        paths: ['database/migrations'],
      },
    },
    pg: {
      client: 'pg',
      connection: {
        host: process.env.DB_HOST || process.env.DATABASE_HOST || 'localhost',
        port: Number(process.env.DB_PORT) || Number(process.env.DATABASE_PORT) || 5432,
        user: process.env.DB_USER || process.env.DATABASE_USER || 'postgres',
        password: process.env.DB_PASSWORD || process.env.DATABASE_PASSWORD || '',
        database: process.env.DB_DATABASE || process.env.DATABASE_NAME || 'gama',
        ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
      },
      migrations: {
        naturalSort: true,
        paths: ['database/migrations'],
      },
      pool: {
        min: 2,
        max: 10,
      },
    },
    mysql: {
      client: 'mysql2',
      connection: {
        host: process.env.DB_HOST || 'localhost',
        port: Number(process.env.DB_PORT) || 3306,
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_DATABASE || 'gama',
      },
      migrations: {
        naturalSort: true,
        paths: ['database/migrations'],
      },
    },
  },
})

export default dbConfig
