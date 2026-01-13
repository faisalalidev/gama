import { HttpContext } from '@adonisjs/core/http'

export default class DashboardController {
  async index({ response, auth }: HttpContext) {
    const user = auth.getUserOrFail()
    await user.load('roles')
    
    return response.ok({
      message: 'Welcome to the dashboard!',
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        roles: user.roles,
      },
    })
  }
}
