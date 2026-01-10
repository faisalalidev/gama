import { config } from 'dotenv'
import { expand } from 'dotenv-expand'
import { defineConfig } from '@adonisjs/session'

expand(config())

const sessionConfig = defineConfig({
  enabled: true,
  cookieName: 'adonis-session',
  clearWithBrowser: false,
  age: '2h',
  cookie: {
    path: '/',
    httpOnly: true,
    sameSite: false,
    secure: process.env.NODE_ENV === 'production',
  },
  driver: process.env.SESSION_DRIVER || 'cookie',
  store: 'cookie',
})

export default sessionConfig
