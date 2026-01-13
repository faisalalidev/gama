# Quick Deployment Guide - AWS Lightsail

This is a condensed deployment guide. For detailed information, see [README.md](./README.md).

## 🚀 Quick Start Deployment

### 1. Create Lightsail Instance
- Ubuntu 22.04 LTS
- Minimum 1GB RAM
- Note your static IP address

### 2. SSH into Instance
```bash
ssh ubuntu@your-static-ip
```

### 3. Clone Repository
```bash
git clone <your-repo-url>
cd gama-aws-lightsail
```

### 4. Run Setup Script
```bash
bash scripts/setup-server.sh
```

### 5. Setup PostgreSQL Database
```bash
sudo -u postgres psql
CREATE DATABASE gama;
CREATE USER gama_user WITH PASSWORD 'secure_password';
GRANT ALL PRIVILEGES ON DATABASE gama TO gama_user;
ALTER USER gama_user CREATEDB;
\q
```

### 6. Configure Environment
```bash
cp .env.example .env
nano .env
# Update DB_PASSWORD and generate APP_KEY with: npm run generate:key
```

### 7. Install & Setup
```bash
npm install
npm run migration:run
npm run db:seed
```

### 8. Configure Nginx
```bash
sudo cp nginx.conf.example /etc/nginx/sites-available/gama-api
sudo nano /etc/nginx/sites-available/gama-api
# Update server_name with your domain or IP
sudo ln -s /etc/nginx/sites-available/gama-api /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

### 9. Start Application
```bash
npm run start:pm2
pm2 save
```

### 10. Setup SSL (Optional)
```bash
sudo apt-get install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com
```

## ✅ Verify Deployment

```bash
# Check PM2 status
pm2 status

# Check application logs
pm2 logs gama-api

# Test API endpoint
curl http://your-domain.com/api/dashboard
```

## 🔄 Future Deployments

```bash
git pull origin main
npm run deploy
```

## 🆘 Common Issues

**Port already in use:**
```bash
sudo lsof -i :3333
# Kill the process or change PORT in .env
```

**Database connection failed:**
```bash
sudo systemctl status postgresql
sudo systemctl start postgresql
```

**Nginx 502 Bad Gateway:**
```bash
# Check if app is running
pm2 status
# Check nginx error logs
sudo tail -f /var/log/nginx/error.log
```
