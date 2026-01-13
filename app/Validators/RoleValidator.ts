import vine from '@vinejs/vine'

export const createRoleValidator = vine.compile(
  vine.object({
    name: vine.string().trim().minLength(2),
    slug: vine.string().trim().minLength(2),
    description: vine.string().trim().optional(),
    permissionIds: vine.array(vine.number()).optional(),
  })
)

export const updateRoleValidator = vine.compile(
  vine.object({
    name: vine.string().trim().minLength(2).optional(),
    slug: vine.string().trim().minLength(2).optional(),
    description: vine.string().trim().optional(),
    permissionIds: vine.array(vine.number()).optional(),
  })
)
