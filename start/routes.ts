import router from '@adonisjs/core/services/router'
import { middleware } from './kernel.js'

const AuthController = () => import('#controllers/auth_controller')
const DashboardController = () => import('#controllers/dashboard_controller')
const RolesController = () => import('#controllers/roles_controller')
const PermissionsController = () => import('#controllers/permissions_controller')
const UserRolesController = () => import('#controllers/user_roles_controller')

router.get('/', async ({ response }) => {
  return response.json({
    message: 'Welcome to Gama P API!',
    status: 'Server is running',
    endpoints: {
      auth: {
        login: 'POST /api/auth/login',
        register: 'POST /api/auth/register',
        logout: 'POST /api/auth/logout',
        me: 'GET /api/auth/me',
      },
      dashboard: 'GET /api/dashboard',
      roles: {
        list: 'GET /api/roles',
        create: 'POST /api/roles',
        show: 'GET /api/roles/:id',
        update: 'PUT /api/roles/:id',
        delete: 'DELETE /api/roles/:id',
      },
      permissions: {
        list: 'GET /api/permissions',
        create: 'POST /api/permissions',
        show: 'GET /api/permissions/:id',
        update: 'PUT /api/permissions/:id',
        delete: 'DELETE /api/permissions/:id',
      },
      userRoles: {
        assign: 'POST /api/users/:userId/roles',
        get: 'GET /api/users/:userId/roles',
      },
    },
  })
})

// Authentication routes
router.group(() => {
  router.post('/register', [AuthController, 'register']).as('auth.register')
  router.post('/login', [AuthController, 'login']).as('auth.login')
  router.post('/logout', [AuthController, 'logout']).middleware(middleware.auth()).as('auth.logout')
  router.get('/me', [AuthController, 'me']).middleware(middleware.auth()).as('auth.me')
}).prefix('/api/auth')

// Dashboard route (protected)
router.get('/api/dashboard', [DashboardController, 'index']).middleware(middleware.auth()).as('dashboard')

// Roles routes (protected)
router.group(() => {
  router.get('/', [RolesController, 'index']).as('roles.index')
  router.post('/', [RolesController, 'store']).as('roles.store')
  router.get('/:id', [RolesController, 'show']).as('roles.show')
  router.put('/:id', [RolesController, 'update']).as('roles.update')
  router.delete('/:id', [RolesController, 'destroy']).as('roles.destroy')
}).prefix('/api/roles').middleware([middleware.auth()])

// Permissions routes (protected)
router.group(() => {
  router.get('/', [PermissionsController, 'index']).as('permissions.index')
  router.post('/', [PermissionsController, 'store']).as('permissions.store')
  router.get('/:id', [PermissionsController, 'show']).as('permissions.show')
  router.put('/:id', [PermissionsController, 'update']).as('permissions.update')
  router.delete('/:id', [PermissionsController, 'destroy']).as('permissions.destroy')
}).prefix('/api/permissions').middleware([middleware.auth()])

// User roles routes (protected)
router.group(() => {
  router.post('/:userId/roles', [UserRolesController, 'assignRoles']).as('user-roles.assign')
  router.get('/:userId/roles', [UserRolesController, 'getUserRoles']).as('user-roles.get')
}).prefix('/api/users').middleware([middleware.auth()])
