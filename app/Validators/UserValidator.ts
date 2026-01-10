import vine from '@vinejs/vine'

export const assignRoleValidator = vine.compile(
  vine.object({
    roleIds: vine.array(vine.number()).minLength(1),
  })
)
