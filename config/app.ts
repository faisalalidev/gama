import { config } from 'dotenv'
import { expand } from 'dotenv-expand'
import { defineConfig } from '@adonisjs/core/app'

// Load .env file
expand(config())

const appConfig = defineConfig({
  http: {
    allowMethodSpoofing: false,
    trustProxy: process.env.NODE_ENV === 'production' || process.env.TRUST_PROXY === 'true',
    forceContentNegotiationTo: 'application/json',
  },
}) as any

// Set appKey from environment
appConfig.appKey = process.env.APP_KEY || ''

export default appConfig
