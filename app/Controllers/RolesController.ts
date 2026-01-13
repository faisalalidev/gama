import { HttpContext } from '@adonisjs/core/http'
import Role from '#models/role'
import Permission from '#models/permission'
import { createRoleValidator, updateRoleValidator } from '#validators/role_validator'

export default class RolesController {
  async index({ response }: HttpContext) {
    const roles = await Role.query().preload('permissions').orderBy('name', 'asc')
    return response.ok({
      roles,
    })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createRoleValidator)

    const role = await Role.create({
      name: payload.name,
      slug: payload.slug,
      description: payload.description,
    })

    if (payload.permissionIds && payload.permissionIds.length > 0) {
      await role.related('permissions').attach(payload.permissionIds)
    }

    await role.load('permissions')

    return response.created({
      message: 'Role created successfully!',
      role,
    })
  }

  async show({ params, response }: HttpContext) {
    const role = await Role.find(params.id)
    if (!role) {
      return response.notFound({ message: 'Role not found' })
    }

    await role.load('permissions')
    return response.ok({ role })
  }

  async update({ params, request, response }: HttpContext) {
    const role = await Role.find(params.id)
    if (!role) {
      return response.notFound({ message: 'Role not found' })
    }

    const payload = await request.validateUsing(updateRoleValidator)

    role.merge({
      name: payload.name ?? role.name,
      slug: payload.slug ?? role.slug,
      description: payload.description ?? role.description,
    })
    await role.save()

    if (payload.permissionIds) {
      await role.related('permissions').sync(payload.permissionIds)
    }

    await role.load('permissions')

    return response.ok({
      message: 'Role updated successfully!',
      role,
    })
  }

  async destroy({ params, response }: HttpContext) {
    const role = await Role.find(params.id)
    if (!role) {
      return response.notFound({ message: 'Role not found' })
    }

    await role.delete()
    return response.ok({
      message: 'Role deleted successfully!',
    })
  }
}
