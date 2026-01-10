import { defineConfig } from '@adonisjs/auth'
import { sessionGuard, sessionUserProvider } from '@adonisjs/auth/session'
import type { InferAuthenticators } from '@adonisjs/auth/types'

const authConfig = defineConfig({
  default: 'web',
  guards: {
    web: sessionGuard({
      provider: sessionUserProvider({
        model: () => import('#models/user'),
      }),
      useRememberMeTokens: false,
      rememberMeTokensAge: '2 years',
    }),
  },
})

export default authConfig
declare module '@adonisjs/auth/types' {
  interface Authenticators extends InferAuthenticators<typeof authConfig> {}
}
