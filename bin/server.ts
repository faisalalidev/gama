import 'reflect-metadata'
import { config } from 'dotenv'
import { expand } from 'dotenv-expand'
import { Ignitor, prettyPrintError } from '@adonisjs/core'

// Load .env file
expand(config())

const APP_ROOT = new URL('../', import.meta.url)

new Ignitor(APP_ROOT, { importer: (fileUrl) => import(fileUrl) })
  .tap((app) => {
    app.listen('SIGTERM', () => app.terminate())
    app.listenIf(app.managedByPm2, 'SIGINT', () => app.terminate())
  })
  .httpServer()
  .start()
  .catch((error) => {
    process.exitCode = 1
    console.error('Server error:', error)
    prettyPrintError(error)
  })
