import { HttpContext } from '@adonisjs/core/http'
import Permission from '#models/permission'
import { createPermissionValidator, updatePermissionValidator } from '#validators/permission_validator'

export default class PermissionsController {
  async index({ response }: HttpContext) {
    const permissions = await Permission.query().orderBy('name', 'asc')
    return response.ok({
      permissions,
    })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createPermissionValidator)

    const permission = await Permission.create({
      name: payload.name,
      slug: payload.slug,
      description: payload.description,
    })

    return response.created({
      message: 'Permission created successfully!',
      permission,
    })
  }

  async show({ params, response }: HttpContext) {
    const permission = await Permission.find(params.id)
    if (!permission) {
      return response.notFound({ message: 'Permission not found' })
    }

    await permission.load('roles')
    return response.ok({ permission })
  }

  async update({ params, request, response }: HttpContext) {
    const permission = await Permission.find(params.id)
    if (!permission) {
      return response.notFound({ message: 'Permission not found' })
    }

    const payload = await request.validateUsing(updatePermissionValidator)

    permission.merge({
      name: payload.name ?? permission.name,
      slug: payload.slug ?? permission.slug,
      description: payload.description ?? permission.description,
    })
    await permission.save()

    return response.ok({
      message: 'Permission updated successfully!',
      permission,
    })
  }

  async destroy({ params, response }: HttpContext) {
    const permission = await Permission.find(params.id)
    if (!permission) {
      return response.notFound({ message: 'Permission not found' })
    }

    await permission.delete()
    return response.ok({
      message: 'Permission deleted successfully!',
    })
  }
}
