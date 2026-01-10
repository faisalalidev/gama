import { HttpContext } from '@adonisjs/core/http'
import User from '#models/user'
import { assignRoleValidator } from '#validators/user_validator'

export default class UserRolesController {
  async assignRoles({ params, request, response }: HttpContext) {
    const payload = await request.validateUsing(assignRoleValidator)
    
    const user = await User.find(params.userId)
    if (!user) {
      return response.notFound({ message: 'User not found' })
    }

    await user.related('roles').sync(payload.roleIds)
    await user.load('roles')

    return response.ok({
      message: 'Roles assigned successfully!',
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        roles: user.roles,
      },
    })
  }

  async getUserRoles({ params, response }: HttpContext) {
    const user = await User.find(params.userId)
    if (!user) {
      return response.notFound({ message: 'User not found' })
    }

    await user.load('roles')
    return response.ok({
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        roles: user.roles,
      },
    })
  }
}
