# Gama P - AdonisJS API with Authentication, Roles & Permissions

A complete AdonisJS 6 API application with authentication, role-based access control (RBAC), and permissions management.

## Features

- ✅ User authentication (login, register, logout)
- ✅ Session-based authentication
- ✅ Role-based access control (RBAC)
- ✅ Permission management
- ✅ Middleware for role and permission checks
- ✅ RESTful API endpoints
- ✅ Database migrations and seeders
- ✅ Input validation with VineJS
- ✅ SQLite database (can be configured for PostgreSQL)

## Installation

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file (if not exists) with the following variables:
```env
APP_KEY=your-app-key-here
PORT=3333
HOST=0.0.0.0
NODE_ENV=development
APP_NAME=Gama P
SESSION_DRIVER=cookie
DB_CONNECTION=sqlite
DATABASE_URL=./tmp/db.sqlite3
```

3. Generate an APP_KEY:
```bash
npm run generate:key
```
Add the generated key to your `.env` file.

4. Run migrations:
```bash
npm run migration:run
```

5. Seed the database (creates default roles and permissions):
```bash
npm run db:seed
```

## Running the Server

```bash
# Development mode
npm run dev

# Production mode
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register a new user
- `POST /api/auth/login` - Login user
- `POST /api/auth/logout` - Logout user (requires auth)
- `GET /api/auth/me` - Get current user (requires auth)

### Dashboard
- `GET /api/dashboard` - Dashboard (requires auth)

### Roles
- `GET /api/roles` - List all roles (requires auth)
- `POST /api/roles` - Create a role (requires auth)
- `GET /api/roles/:id` - Get a role (requires auth)
- `PUT /api/roles/:id` - Update a role (requires auth)
- `DELETE /api/roles/:id` - Delete a role (requires auth)

### Permissions
- `GET /api/permissions` - List all permissions (requires auth)
- `POST /api/permissions` - Create a permission (requires auth)
- `GET /api/permissions/:id` - Get a permission (requires auth)
- `PUT /api/permissions/:id` - Update a permission (requires auth)
- `DELETE /api/permissions/:id` - Delete a permission (requires auth)

### User Roles
- `POST /api/users/:userId/roles` - Assign roles to user (requires auth)
- `GET /api/users/:userId/roles` - Get user roles (requires auth)

## Default Roles & Permissions

After seeding, the following are created:

### Roles:
- **Admin** - Full access to all permissions
- **Editor** - Can view dashboard, create and edit content
- **Viewer** - Can only view dashboard

### Permissions:
- `view-dashboard` - View Dashboard
- `manage-users` - Manage Users
- `manage-roles` - Manage Roles
- `manage-permissions` - Manage Permissions
- `create-content` - Create Content
- `edit-content` - Edit Content
- `delete-content` - Delete Content

## Project Structure

```
gama-p/
├── app/
│   ├── Controllers/
│   │   ├── Auth/
│   │   │   └── AuthController.ts
│   │   ├── DashboardController.ts
│   │   ├── RolesController.ts
│   │   ├── PermissionsController.ts
│   │   └── UserRolesController.ts
│   ├── Models/
│   │   ├── User.ts
│   │   ├── Role.ts
│   │   └── Permission.ts
│   ├── Middleware/
│   │   ├── AuthMiddleware.ts
│   │   ├── EnsureRoleMiddleware.ts
│   │   └── EnsurePermissionMiddleware.ts
│   ├── Validators/
│   │   ├── AuthValidator.ts
│   │   ├── RoleValidator.ts
│   │   ├── PermissionValidator.ts
│   │   └── UserValidator.ts
│   └── Exceptions/
│       └── Handler.ts
├── config/
│   ├── app.ts
│   ├── auth.ts
│   ├── database.ts
│   ├── hash.ts
│   ├── session.ts
│   ├── bodyparser.ts
│   ├── cors.ts
│   ├── shield.ts
│   └── logger.ts
├── database/
│   ├── migrations/
│   │   ├── 00000000000001_create_users_table.ts
│   │   ├── 00000000000002_create_roles_table.ts
│   │   ├── 00000000000003_create_permissions_table.ts
│   │   ├── 00000000000004_create_user_roles_table.ts
│   │   └── 00000000000005_create_role_permissions_table.ts
│   └── seeders/
│       └── RolePermissionSeeder.ts
├── start/
│   ├── kernel.ts
│   └── routes.ts
└── tmp/
    └── db.sqlite3 (created after migrations)
```

## Example Usage

### Register a User
```bash
curl -X POST http://localhost:3333/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "fullName": "John Doe"
  }'
```

### Login
```bash
curl -X POST http://localhost:3333/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

### Get Current User (with session cookie)
```bash
curl -X GET http://localhost:3333/api/auth/me \
  -H "Cookie: adonis-session=your-session-cookie"
```

### Create a Role
```bash
curl -X POST http://localhost:3333/api/roles \
  -H "Content-Type: application/json" \
  -H "Cookie: adonis-session=your-session-cookie" \
  -d '{
    "name": "Moderator",
    "slug": "moderator",
    "description": "Can moderate content",
    "permissionIds": [1, 2, 3]
  }'
```

### Assign Roles to User
```bash
curl -X POST http://localhost:3333/api/users/1/roles \
  -H "Content-Type: application/json" \
  -H "Cookie: adonis-session=your-session-cookie" \
  -d '{
    "roleIds": [1, 2]
  }'
```

## Middleware Usage

### Protecting Routes with Authentication
```typescript
router.get('/protected', controller.method).middleware(middleware.auth())
```

### Protecting Routes with Roles
```typescript
router.get('/admin-only', controller.method)
  .middleware([middleware.auth(), middleware.ensureRole('admin')])
```

### Protecting Routes with Permissions
```typescript
router.get('/content-edit', controller.method)
  .middleware([middleware.auth(), middleware.ensurePermission('edit-content')])
```

## Database Commands

```bash
# Run migrations
npm run migration:run

# Rollback migrations
npm run migration:rollback

# Seed database
npm run db:seed
```

## License

ISC
