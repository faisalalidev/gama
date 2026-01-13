#!/bin/bash

# Server setup script for AWS Lightsail Ubuntu instance
# Run this script once on a fresh Ubuntu server
# Usage: bash scripts/setup-server.sh

set -e

echo "🔧 Setting up AWS Lightsail Ubuntu server for Gama API..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Update system
echo -e "${YELLOW}📦 Updating system packages...${NC}"
sudo apt-get update
sudo apt-get upgrade -y

# Install Node.js 20.x
echo -e "${YELLOW}📦 Installing Node.js...${NC}"
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install PostgreSQL
echo -e "${YELLOW}📦 Installing PostgreSQL...${NC}"
sudo apt-get install -y postgresql postgresql-contrib

# Install Nginx
echo -e "${YELLOW}📦 Installing Nginx...${NC}"
sudo apt-get install -y nginx

# Install PM2 globally
echo -e "${YELLOW}📦 Installing PM2...${NC}"
sudo npm install -g pm2

# Install Git (if not already installed)
echo -e "${YELLOW}📦 Installing Git...${NC}"
sudo apt-get install -y git

# Setup PostgreSQL database
echo -e "${YELLOW}🗄️  Setting up PostgreSQL database...${NC}"
echo "Please run the following commands manually to create database and user:"
echo ""
echo "sudo -u postgres psql"
echo "CREATE DATABASE gama;"
echo "CREATE USER gama_user WITH PASSWORD 'your_secure_password';"
echo "GRANT ALL PRIVILEGES ON DATABASE gama TO gama_user;"
echo "ALTER USER gama_user CREATEDB;"
echo "\\q"
echo ""

# Setup firewall
echo -e "${YELLOW}🔥 Configuring firewall...${NC}"
sudo ufw allow 22/tcp   # SSH
sudo ufw allow 80/tcp   # HTTP
sudo ufw allow 443/tcp  # HTTPS
sudo ufw --force enable

# Create logs directory
echo -e "${YELLOW}📁 Creating directories...${NC}"
mkdir -p logs
mkdir -p tmp

# Setup PM2 startup script
echo -e "${YELLOW}⚙️  Setting up PM2 startup script...${NC}"
sudo pm2 startup systemd -u $USER --hp $HOME

echo -e "${GREEN}✅ Server setup completed!${NC}"
echo ""
echo "Next steps:"
echo "1. Create PostgreSQL database and user (see commands above)"
echo "2. Copy your .env file with database credentials"
echo "3. Run: npm install"
echo "4. Run: npm run migration:run"
echo "5. Run: npm run db:seed"
echo "6. Configure Nginx (copy nginx.conf.example to /etc/nginx/sites-available/)"
echo "7. Run: npm run start:pm2"
echo "8. Run: pm2 save"
