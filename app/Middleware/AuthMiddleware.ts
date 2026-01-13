import { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'

export default class AuthMiddleware {
  async handle(ctx: HttpContext, next: NextFn) {
    if (await ctx.auth.check()) {
      return next()
    }

    return ctx.response.unauthorized({
      message: 'Unauthorized. Please login first.',
    })
  }
}
