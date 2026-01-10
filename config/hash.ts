import { defineConfig, drivers } from '@adonisjs/core/hash'

const hashConfig = defineConfig({
  default: 'argon2',
  list: {
    argon2: drivers.argon2({
      version: 0x13,
      memory: 65536,
      iterations: 3,
      parallelism: 4,
    }),
    bcrypt: drivers.bcrypt({
      rounds: 10,
    }),
  },
})

export default hashConfig
