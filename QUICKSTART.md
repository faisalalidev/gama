# 🚀 Quick Start Guide

## One-Command Setup for Ubuntu/Linux

After cloning the repository, simply run:

```bash
bash setup.sh
```

That's it! The script handles everything automatically.

## What the Setup Script Does

1. ✅ Installs Node.js 20.x
2. ✅ Installs PostgreSQL
3. ✅ Creates database and user automatically
4. ✅ Installs Nginx
5. ✅ Installs PM2
6. ✅ Installs npm dependencies
7. ✅ Configures environment variables
8. ✅ Runs database migrations
9. ✅ Seeds initial data (roles & permissions)
10. ✅ Configures Nginx reverse proxy
11. ✅ Sets up firewall rules
12. ✅ Starts application with PM2
13. ✅ Verifies API endpoints

## After Setup

Your API will be running at:
- **Local**: `http://localhost:3333`
- **Public**: `http://your-server-ip` or `http://your-domain.com`

## Verify API is Working

```bash
bash verify-api.sh
# or
npm run verify
```

## Important Credentials

After setup, the script will display:
- Database username
- Database password
- Database name

**Save these!** They're also saved in your `.env` file.

## Common Commands

```bash
# View application logs
pm2 logs gama-api

# Restart application
pm2 restart gama-api

# Stop application
pm2 stop gama-api

# Monitor resources
pm2 monit

# Check status
pm2 status
```

## Troubleshooting

**If setup fails:**
1. Check you have sudo privileges
2. Ensure you're on Ubuntu 20.04+ or similar Linux distro
3. Check internet connection
4. Review error messages in the script output

**If API doesn't respond:**
```bash
# Check if PM2 is running
pm2 status

# Check logs
pm2 logs gama-api --lines 50

# Check if port is in use
sudo netstat -tulpn | grep 3333

# Restart everything
pm2 restart gama-api
sudo systemctl restart nginx
```

**Database connection issues:**
```bash
# Check PostgreSQL status
sudo systemctl status postgresql

# Test connection
psql -h localhost -U gama_user -d gama
```

## Next Steps

1. **Setup SSL** (recommended):
   ```bash
   sudo apt-get install certbot python3-certbot-nginx -y
   sudo certbot --nginx -d your-domain.com
   ```

2. **Configure CORS** (if you have a frontend):
   Edit `.env` and add:
   ```env
   CORS_ORIGIN=https://your-frontend-domain.com
   ```

3. **Create your first admin user**:
   Use the registration endpoint or create via database.

## Need Help?

- Check the full [README.md](./README.md) for detailed documentation
- Review [DEPLOYMENT.md](./DEPLOYMENT.md) for deployment-specific info
- Check PM2 logs: `pm2 logs gama-api`
- Check Nginx logs: `sudo tail -f /var/log/nginx/error.log`
