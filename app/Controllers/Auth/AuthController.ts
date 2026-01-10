import { HttpContext } from '@adonisjs/core/http'
import User from '#models/user'
import { loginValidator, registerValidator } from '#validators/auth_validator'

export default class AuthController {
  async login({ request, response, auth }: HttpContext) {
    const { email, password } = await request.validateUsing(loginValidator)

    try {
      const user = await User.verifyCredentials(email, password)
      await auth.use('web').login(user)

      await user.load('roles')
      
      return response.ok({
        message: 'Login successful!',
        user: {
          id: user.id,
          email: user.email,
          fullName: user.fullName,
          roles: user.roles,
        },
      })
    } catch {
      return response.badRequest({
        message: 'Invalid email or password',
      })
    }
  }

  async register({ request, response, auth }: HttpContext) {
    const payload = await request.validateUsing(registerValidator)

    try {
      const user = await User.create({
        email: payload.email,
        password: payload.password,
        fullName: payload.fullName,
      })

      await auth.use('web').login(user)
      await user.load('roles')

      return response.created({
        message: 'Registration successful!',
        user: {
          id: user.id,
          email: user.email,
          fullName: user.fullName,
          roles: user.roles,
        },
      })
    } catch (error: any) {
      return response.badRequest({
        message: 'Email already exists',
        error: error.message || 'Unknown error',
      })
    }
  }

  async logout({ auth, response }: HttpContext) {
    await auth.use('web').logout()
    return response.ok({
      message: 'Logged out successfully!',
    })
  }

  async me({ auth, response }: HttpContext) {
    const user = auth.getUserOrFail()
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
