import { defineConfig } from '@adonisjs/core/logger'

const loggerConfig = defineConfig({
  default: 'app',
  loggers: {
    app: {
      enabled: true,
      name: 'app',
      level: 'info',
      transport: {
        targets: [
          {
            target: 'pino/file',
            level: 'info',
            options: {},
          },
        ],
      },
    },
  },
})

export default loggerConfig
