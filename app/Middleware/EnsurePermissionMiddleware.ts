import { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'

export default class EnsurePermissionMiddleware {
  async handle(ctx: HttpContext, next: NextFn, guards?: string[]) {
    const user = ctx.auth.getUserOrFail()
    await user.load('roles')

    if (!guards || guards.length === 0) {
      return ctx.response.badRequest({ message: 'No permissions specified' })
    }

    for (const role of user.roles) {
      await role.load('permissions')
      const rolePermissions = role.permissions.map((perm) => perm.slug)
      
      const hasPermission = guards.some((guard) => rolePermissions.includes(guard))
      if (hasPermission) {
        return next()
      }
    }

    return ctx.response.forbidden({
      message: `Access denied. Required permission: ${guards.join(' or ')}`,
    })
  }
}
