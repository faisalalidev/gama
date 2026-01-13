# Gama P - AdonisJS API with AWS Lightsail Deployment

A complete AdonisJS 6 API application with authentication, role-based access control (RBAC), and permissions management, configured for deployment on AWS Lightsail Ubuntu instances.

## 🚀 Features

- ✅ User authentication (login, register, logout)
- ✅ Session-based authentication
- ✅ Role-based access control (RBAC)
- ✅ Permission management
- ✅ Middleware for role and permission checks
- ✅ RESTful API endpoints
- ✅ Database migrations and seeders
- ✅ Input validation with VineJS
- ✅ **PostgreSQL database** (optimized for AWS Lightsail)
- ✅ **PM2 process management** for production
- ✅ **Nginx reverse proxy** configuration
- ✅ **AWS Lightsail deployment** ready

## 📋 Prerequisites

### Local Development
- Node.js 20.x or higher
- npm or yarn
- SQLite (for local development) or PostgreSQL

### AWS Lightsail Deployment
- AWS Lightsail Ubuntu instance (20.04 LTS or 22.04 LTS recommended)
- Domain name (optional, for SSL)
- SSH access to your Lightsail instance

## 🏗️ Architecture Overview

### Backend Architecture
```
┌─────────────────────────────────────────────────────────┐
│                    AWS Lightsail                        │
│  ┌───────────────────────────────────────────────────┐  │
│  │              Nginx (Port 80/443)                   │  │
│  │         Reverse Proxy & SSL Termination            │  │
│  └──────────────────┬────────────────────────────────┘  │
│                     │                                    │
│  ┌──────────────────▼────────────────────────────────┐  │
│  │         AdonisJS API (Port 3333)                   │  │
│  │     PM2 Cluster Mode (2 instances)                 │  │
│  └──────────────────┬────────────────────────────────┘  │
│                     │                                    │
│  ┌──────────────────▼────────────────────────────────┐  │
│  │         PostgreSQL Database                        │  │
│  │         (Local or AWS RDS)                         │  │
│  └────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Component Details

1. **Nginx**: Acts as a reverse proxy, handling:
   - HTTP/HTTPS requests
   - SSL/TLS termination
   - Load balancing (if multiple app instances)
   - Static file serving (if needed)

2. **AdonisJS API**: The main application running:
   - On port 3333 (internal, not exposed)
   - Managed by PM2 in cluster mode
   - 2 instances for load balancing and redundancy

3. **PostgreSQL Database**: 
   - Can run locally on the Lightsail instance
   - Or connect to AWS RDS for managed database service
   - Configured with connection pooling

4. **PM2**: Process manager providing:
   - Automatic restarts on crashes
   - Log management
   - Cluster mode for load distribution
   - Startup script for system reboots

## 📦 Local Installation

1. **Clone the repository:**
```bash
git clone <repository-url>
cd gama-aws-lightsail
```

2. **Install dependencies:**
```bash
npm install
```

3. **Create `.env` file:**
```bash
cp .env.example .env
```

4. **Generate APP_KEY:**
```bash
npm run generate:key
```
Copy the generated key to your `.env` file.

5. **Configure database** (for local development, use SQLite):
```env
DB_CONNECTION=sqlite
DATABASE_URL=./tmp/db.sqlite3
```

6. **Run migrations:**
```bash
npm run migration:run
```

7. **Seed the database:**
```bash
npm run db:seed
```

8. **Start development server:**
```bash
npm run dev
```

## 🚀 Quick Start (One-Command Setup)

**For Ubuntu/Linux servers, simply run:**

```bash
# Clone the repository
git clone <your-repository-url>
cd gama-aws-lightsail

# Run the complete setup script (does everything automatically)
bash setup.sh
```

That's it! The script will:
- ✅ Install all dependencies (Node.js, PostgreSQL, Nginx, PM2)
- ✅ Setup PostgreSQL database automatically
- ✅ Configure environment variables
- ✅ Run migrations and seed data
- ✅ Configure Nginx reverse proxy
- ✅ Start the application with PM2
- ✅ Verify API endpoints

After setup, your API will be running at `http://your-server-ip` or `http://your-domain.com`

**To verify API is working:**
```bash
bash verify-api.sh
```

---

## 🌐 AWS Lightsail Deployment Guide

### Step 1: Create AWS Lightsail Instance

1. Log in to AWS Lightsail console
2. Click "Create instance"
3. Choose:
   - **Platform**: Linux/Unix
   - **Blueprint**: Ubuntu 22.04 LTS (or 20.04 LTS)
   - **Instance plan**: Choose based on your needs (minimum 1GB RAM recommended)
4. Name your instance (e.g., `gama-api-server`)
5. Click "Create instance"

### Step 2: Connect to Your Instance

1. In Lightsail console, click on your instance
2. Click "Connect using SSH" or use SSH from your terminal:
```bash
ssh ubuntu@your-instance-ip
```

### Step 3: Run Complete Setup

On your Lightsail instance, simply run:

```bash
# Clone your repository
git clone <your-repository-url>
cd gama-aws-lightsail

# Run the complete setup script (handles everything automatically)
bash setup.sh
```

The script will automatically:
- Install all required software
- Setup PostgreSQL database
- Configure everything
- Start the server

**OR use manual setup** (if you prefer step-by-step):

```bash
# Switch to postgres user
sudo -u postgres psql

# Create database and user
CREATE DATABASE gama;
CREATE USER gama_user WITH PASSWORD 'your_secure_password';
GRANT ALL PRIVILEGES ON DATABASE gama TO gama_user;
ALTER USER gama_user CREATEDB;
\q
```

### Step 4: Configure Environment Variables

```bash
# Copy example env file
cp .env.example .env

# Edit with your configuration
nano .env
```

**Required `.env` configuration for production:**

```env
# Application
APP_KEY=your-generated-app-key
PORT=3333
HOST=0.0.0.0
NODE_ENV=production
APP_NAME=Gama P
TRUST_PROXY=true

# Database (PostgreSQL)
DB_CONNECTION=pg
DB_HOST=localhost
DB_PORT=5432
DB_USER=gama_user
DB_PASSWORD=your_secure_database_password
DB_DATABASE=gama
DB_SSL=false

# CORS (if you have a frontend domain)
CORS_ORIGIN=https://yourdomain.com
```

**For AWS RDS Database:**

```env
DB_CONNECTION=pg
DB_HOST=your-rds-endpoint.amazonaws.com
DB_PORT=5432
DB_USER=your_rds_username
DB_PASSWORD=your_rds_password
DB_DATABASE=gama
DB_SSL=true
```

### Step 5: Install Dependencies and Setup Database

```bash
# Install npm dependencies
npm install

# Run migrations
npm run migration:run

# Seed initial data (roles and permissions)
npm run db:seed
```

### Step 6: Configure Nginx

```bash
# Copy nginx configuration
sudo cp nginx.conf.example /etc/nginx/sites-available/gama-api

# Edit configuration
sudo nano /etc/nginx/sites-available/gama-api
```

Update the `server_name` in the config:
```nginx
server_name your-domain.com www.your-domain.com;
# Or use your Lightsail static IP if no domain:
# server_name your-static-ip;
```

```bash
# Enable the site
sudo ln -s /etc/nginx/sites-available/gama-api /etc/nginx/sites-enabled/

# Remove default site (optional)
sudo rm /etc/nginx/sites-enabled/default

# Test nginx configuration
sudo nginx -t

# Reload nginx
sudo systemctl reload nginx
```

### Step 7: Start Application with PM2

```bash
# Start the application
npm run start:pm2

# Save PM2 configuration for auto-start on reboot
pm2 save

# Check status
pm2 status
pm2 logs gama-api
```

### Step 8: Configure Firewall (if not done by setup script)

```bash
# Allow HTTP, HTTPS, and SSH
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### Step 9: Setup SSL with Let's Encrypt (Optional but Recommended)

```bash
# Install Certbot
sudo apt-get install certbot python3-certbot-nginx -y

# Get SSL certificate (replace with your domain)
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Certbot will automatically configure nginx for HTTPS
# Certificates auto-renew via cron job
```

### Step 10: Configure Lightsail Networking

1. Go to your Lightsail instance → Networking tab
2. Add firewall rules:
   - **HTTP**: Port 80 (TCP)
   - **HTTPS**: Port 443 (TCP)
   - **Custom**: Port 3333 (TCP) - Only if you want direct access (not recommended)

## 🔄 Deployment Workflow

After initial setup, for future deployments:

```bash
# SSH into your server
ssh ubuntu@your-instance-ip

# Navigate to project directory
cd gama-aws-lightsail

# Pull latest changes
git pull origin main

# Run deployment script
npm run deploy

# Or manually:
npm ci
npm run migration:run
npm run restart:pm2
```

## 📡 API Endpoints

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

## 🔐 Default Roles & Permissions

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

## 🛠️ Management Commands

### PM2 Commands
```bash
# Start application
npm run start:pm2

# Stop application
npm run stop:pm2

# Restart application
npm run restart:pm2

# View logs
pm2 logs gama-api

# View status
pm2 status

# Monitor resources
pm2 monit
```

### Database Commands
```bash
# Run migrations
npm run migration:run

# Rollback migrations
npm run migration:rollback

# Seed database
npm run db:seed
```

### Nginx Commands
```bash
# Test configuration
sudo nginx -t

# Reload nginx
sudo systemctl reload nginx

# Restart nginx
sudo systemctl restart nginx

# View nginx logs
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

## 📁 Project Structure

```
gama-aws-lightsail/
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
│   ├── app.ts (configured for production)
│   ├── auth.ts
│   ├── database.ts (PostgreSQL ready)
│   ├── cors.ts (production CORS config)
│   └── ...
├── database/
│   ├── migrations/
│   └── seeders/
├── scripts/
│   ├── deploy.sh (deployment automation)
│   └── setup-server.sh (initial server setup)
├── logs/ (PM2 logs)
├── ecosystem.config.cjs (PM2 configuration)
├── nginx.conf.example (Nginx configuration template)
├── .env.example (Environment variables template)
└── README.md
```

## 🔧 Configuration Details

### Database Configuration
- **Default**: PostgreSQL (optimized for AWS)
- **Connection Pooling**: Enabled (min: 2, max: 10 connections)
- **SSL Support**: Configurable for AWS RDS
- **Fallback**: SQLite for local development

### Application Configuration
- **Trust Proxy**: Enabled in production (for Nginx reverse proxy)
- **Port**: 3333 (internal, proxied by Nginx)
- **Host**: 0.0.0.0 (listens on all interfaces)

### CORS Configuration
- **Development**: Allows all origins
- **Production**: Configured via `CORS_ORIGIN` environment variable
- **Credentials**: Enabled for session cookies

### PM2 Configuration
- **Instances**: 2 (cluster mode)
- **Memory Limit**: 1GB per instance
- **Auto-restart**: Enabled
- **Logs**: Stored in `./logs/` directory

## 🐛 Troubleshooting

### Application won't start
```bash
# Check PM2 logs
pm2 logs gama-api --lines 100

# Check if port is in use
sudo netstat -tulpn | grep 3333

# Restart PM2
pm2 restart gama-api
```

### Database connection errors
```bash
# Test PostgreSQL connection
psql -h localhost -U gama_user -d gama

# Check PostgreSQL status
sudo systemctl status postgresql

# View PostgreSQL logs
sudo tail -f /var/log/postgresql/postgresql-*.log
```

### Nginx errors
```bash
# Test configuration
sudo nginx -t

# Check error logs
sudo tail -f /var/log/nginx/error.log

# Check if nginx is running
sudo systemctl status nginx
```

### High memory usage
```bash
# Monitor PM2
pm2 monit

# Reduce PM2 instances (edit ecosystem.config.cjs)
# Change instances: 2 to instances: 1
```

## 🔒 Security Best Practices

1. **Environment Variables**: Never commit `.env` file
2. **Database Passwords**: Use strong, unique passwords
3. **Firewall**: Only open necessary ports (22, 80, 443)
4. **SSL/TLS**: Always use HTTPS in production
5. **Regular Updates**: Keep system and dependencies updated
6. **Backups**: Regularly backup your database
7. **APP_KEY**: Keep your APP_KEY secret and secure

## 📊 Monitoring & Logs

### PM2 Monitoring
```bash
# Real-time monitoring
pm2 monit

# View logs
pm2 logs gama-api

# View specific log file
tail -f logs/pm2-out.log
tail -f logs/pm2-error.log
```

### System Monitoring
```bash
# System resources
htop

# Disk usage
df -h

# Memory usage
free -h
```

## 🔄 Backup Strategy

### Database Backup
```bash
# Create backup
pg_dump -U gama_user -d gama > backup_$(date +%Y%m%d).sql

# Restore backup
psql -U gama_user -d gama < backup_YYYYMMDD.sql
```

### Automated Backups (cron job)
```bash
# Edit crontab
crontab -e

# Add daily backup at 2 AM
0 2 * * * pg_dump -U gama_user -d gama > /home/ubuntu/backups/gama_$(date +\%Y\%m\%d).sql
```

## 📝 Example API Usage

### Register a User
```bash
curl -X POST http://your-domain.com/api/auth/register \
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
curl -X POST http://your-domain.com/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

### Get Current User (with session cookie)
```bash
curl -X GET http://your-domain.com/api/auth/me \
  -H "Cookie: adonis-session=your-session-cookie"
```

## 🚀 Performance Optimization

1. **PM2 Cluster Mode**: Already configured (2 instances)
2. **Database Connection Pooling**: Enabled
3. **Nginx Caching**: Can be added for static assets
4. **CDN**: Consider CloudFront for static assets
5. **Database Indexing**: Ensure proper indexes on frequently queried columns

## 📚 Additional Resources

- [AdonisJS Documentation](https://docs.adonisjs.com/)
- [PM2 Documentation](https://pm2.keymetrics.io/docs/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [AWS Lightsail Documentation](https://docs.aws.amazon.com/lightsail/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

## 📄 License

ISC

## 🤝 Support

For issues and questions:
1. Check the troubleshooting section
2. Review PM2 and Nginx logs
3. Check application logs in `./logs/` directory

---

**Built with ❤️ for AWS Lightsail deployment**
