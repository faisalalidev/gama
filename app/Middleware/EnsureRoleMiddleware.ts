import { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'

export default class EnsureRoleMiddleware {
  async handle(ctx: HttpContext, next: NextFn, guards?: string[]) {
    const user = ctx.auth.getUserOrFail()
    await user.load('roles')

    if (!guards || guards.length === 0) {
      return ctx.response.badRequest({ message: 'No roles specified' })
    }

    const userRoles = user.roles.map((role) => role.slug)
    const hasRole = guards.some((guard) => userRoles.includes(guard))

    if (!hasRole) {
      return ctx.response.forbidden({
        message: `Access denied. Required role: ${guards.join(' or ')}`,
      })
    }

    return next()
  }
}
