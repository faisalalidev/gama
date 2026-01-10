import { BaseSeeder } from '@adonisjs/lucid/seeders'
import Role from '#models/role'
import Permission from '#models/permission'

export default class extends BaseSeeder {
  async run() {
    // Check if permissions already exist
    const existingPermissions = await Permission.all()
    if (existingPermissions.length > 0) {
      console.log('Permissions already exist, skipping...')
      return
    }

    // Create permissions
    const permissions = await Permission.createMany([
      {
        name: 'View Dashboard',
        slug: 'view-dashboard',
        description: 'Can view the dashboard',
      },
      {
        name: 'Manage Users',
        slug: 'manage-users',
        description: 'Can manage users',
      },
      {
        name: 'Manage Roles',
        slug: 'manage-roles',
        description: 'Can manage roles',
      },
      {
        name: 'Manage Permissions',
        slug: 'manage-permissions',
        description: 'Can manage permissions',
      },
      {
        name: 'Create Content',
        slug: 'create-content',
        description: 'Can create content',
      },
      {
        name: 'Edit Content',
        slug: 'edit-content',
        description: 'Can edit content',
      },
      {
        name: 'Delete Content',
        slug: 'delete-content',
        description: 'Can delete content',
      },
    ])

    // Check if roles already exist
    const existingRoles = await Role.all()
    if (existingRoles.length > 0) {
      console.log('Roles already exist, skipping...')
      return
    }

    // Create roles
    const adminRole = await Role.create({
      name: 'Admin',
      slug: 'admin',
      description: 'Administrator with full access',
    })

    const editorRole = await Role.create({
      name: 'Editor',
      slug: 'editor',
      description: 'Editor with content management access',
    })

    const viewerRole = await Role.create({
      name: 'Viewer',
      slug: 'viewer',
      description: 'Viewer with read-only access',
    })

    // Assign permissions to roles
    await adminRole.related('permissions').attach(permissions.map((p) => p.id))

    const viewDashboard = permissions.find((p) => p.slug === 'view-dashboard')
    const createContent = permissions.find((p) => p.slug === 'create-content')
    const editContent = permissions.find((p) => p.slug === 'edit-content')

    if (viewDashboard && createContent && editContent) {
      await editorRole.related('permissions').attach([
        viewDashboard.id,
        createContent.id,
        editContent.id,
      ])
    }

    if (viewDashboard) {
      await viewerRole.related('permissions').attach([viewDashboard.id])
    }
  }
}
