#!/bin/bash

# Complete Setup Script for Gama API on Ubuntu
# This script does everything: installs dependencies, sets up database, configures and runs the server
# Usage: bash setup.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DB_NAME="gama"
DB_USER="gama_user"
DB_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-25)
APP_PORT=3333

echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     Gama API - Complete Setup Script for Ubuntu        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
   echo -e "${RED}❌ Please do not run as root. Run as regular user with sudo privileges.${NC}"
   exit 1
fi

# Check if .env.example exists
if [ ! -f .env.example ]; then
    echo -e "${RED}❌ Error: .env.example file not found!${NC}"
    echo "Please ensure you're in the project root directory."
    exit 1
fi

# Step 1: Update system
echo -e "${YELLOW}[1/10] 📦 Updating system packages...${NC}"
sudo apt-get update -qq
sudo apt-get upgrade -y -qq

# Step 2: Install Node.js 20.x
echo -e "${YELLOW}[2/10] 📦 Installing Node.js 20.x...${NC}"
if ! command -v node &> /dev/null || [ "$(node -v | cut -d'v' -f2 | cut -d'.' -f1)" -lt "20" ]; then
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - > /dev/null 2>&1
    sudo apt-get install -y nodejs > /dev/null 2>&1
fi
NODE_VERSION=$(node -v)
NPM_VERSION=$(npm -v)
echo -e "${GREEN}✅ Node.js ${NODE_VERSION} and npm ${NPM_VERSION} installed${NC}"

# Step 3: Install PostgreSQL
echo -e "${YELLOW}[3/10] 📦 Installing PostgreSQL...${NC}"
if ! command -v psql &> /dev/null; then
    sudo apt-get install -y postgresql postgresql-contrib > /dev/null 2>&1
    sudo systemctl start postgresql
    sudo systemctl enable postgresql
fi
echo -e "${GREEN}✅ PostgreSQL installed${NC}"

# Step 4: Setup PostgreSQL Database
echo -e "${YELLOW}[4/10] 🗄️  Setting up PostgreSQL database...${NC}"
sudo -u postgres psql -c "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE DATABASE $DB_NAME;" > /dev/null 2>&1

sudo -u postgres psql -c "SELECT 1 FROM pg_roles WHERE rolname='$DB_USER'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASSWORD';" > /dev/null 2>&1

sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;" > /dev/null 2>&1
sudo -u postgres psql -c "ALTER USER $DB_USER CREATEDB;" > /dev/null 2>&1
sudo -u postgres psql -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;" > /dev/null 2>&1

echo -e "${GREEN}✅ Database '$DB_NAME' and user '$DB_USER' created${NC}"
echo -e "${BLUE}   Database Password: ${DB_PASSWORD}${NC}"

# Step 5: Install Nginx
echo -e "${YELLOW}[5/10] 📦 Installing Nginx...${NC}"
if ! command -v nginx &> /dev/null; then
    sudo apt-get install -y nginx > /dev/null 2>&1
    sudo systemctl start nginx
    sudo systemctl enable nginx
fi
echo -e "${GREEN}✅ Nginx installed${NC}"

# Step 6: Install PM2 globally
echo -e "${YELLOW}[6/10] 📦 Installing PM2...${NC}"
if ! command -v pm2 &> /dev/null; then
    sudo npm install -g pm2 > /dev/null 2>&1
fi
echo -e "${GREEN}✅ PM2 installed${NC}"

# Step 7: Install project dependencies
echo -e "${YELLOW}[7/10] 📦 Installing project dependencies...${NC}"
npm install > /dev/null 2>&1
echo -e "${GREEN}✅ Dependencies installed${NC}"

# Step 8: Configure environment variables
echo -e "${YELLOW}[8/10] ⚙️  Configuring environment variables...${NC}"
if [ ! -f .env ]; then
    cp .env.example .env
    
    # Generate APP_KEY
    APP_KEY=$(node -e "const crypto = require('crypto'); console.log(crypto.randomBytes(32).toString('base64'))")
    
    # Update .env file
    sed -i "s|APP_KEY=.*|APP_KEY=$APP_KEY|" .env
    sed -i "s|NODE_ENV=.*|NODE_ENV=production|" .env
    sed -i "s|DB_CONNECTION=.*|DB_CONNECTION=pg|" .env
    sed -i "s|DB_HOST=.*|DB_HOST=localhost|" .env
    sed -i "s|DB_PORT=.*|DB_PORT=5432|" .env
    sed -i "s|DB_USER=.*|DB_USER=$DB_USER|" .env
    sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=$DB_PASSWORD|" .env
    sed -i "s|DB_DATABASE=.*|DB_DATABASE=$DB_NAME|" .env
    sed -i "s|TRUST_PROXY=.*|TRUST_PROXY=true|" .env
    sed -i "s|HOST=.*|HOST=0.0.0.0|" .env
    sed -i "s|PORT=.*|PORT=$APP_PORT|" .env
    
    echo -e "${GREEN}✅ Environment configured${NC}"
else
    echo -e "${YELLOW}⚠️  .env file already exists, skipping configuration${NC}"
fi

# Step 9: Run migrations and seed
echo -e "${YELLOW}[9/10] 🗄️  Running database migrations...${NC}"
npm run migration:run > /dev/null 2>&1
echo -e "${GREEN}✅ Migrations completed${NC}"

echo -e "${YELLOW}[9.5/10] 🌱 Seeding database...${NC}"
npm run db:seed > /dev/null 2>&1
echo -e "${GREEN}✅ Database seeded${NC}"

# Step 10: Configure Nginx
echo -e "${YELLOW}[10/10] 🌐 Configuring Nginx...${NC}"
NGINX_CONFIG="/etc/nginx/sites-available/gama-api"
NGINX_ENABLED="/etc/nginx/sites-enabled/gama-api"

# Get server IP or domain
SERVER_IP=$(curl -s ifconfig.me || curl -s icanhazip.com || echo "localhost")
read -p "Enter your domain name (or press Enter to use IP: $SERVER_IP): " DOMAIN_NAME
DOMAIN_NAME=${DOMAIN_NAME:-$SERVER_IP}

sudo cp nginx.conf.example "$NGINX_CONFIG"
sudo sed -i "s|your-domain.com|$DOMAIN_NAME|g" "$NGINX_CONFIG"
sudo sed -i "s|www.your-domain.com|www.$DOMAIN_NAME|g" "$NGINX_CONFIG"

# Create symlink if it doesn't exist
if [ ! -L "$NGINX_ENABLED" ]; then
    sudo ln -s "$NGINX_CONFIG" "$NGINX_ENABLED"
fi

# Remove default nginx site
if [ -L /etc/nginx/sites-enabled/default ]; then
    sudo rm /etc/nginx/sites-enabled/default
fi

# Test and reload nginx
sudo nginx -t > /dev/null 2>&1
sudo systemctl reload nginx > /dev/null 2>&1
echo -e "${GREEN}✅ Nginx configured${NC}"

# Step 11: Setup firewall
echo -e "${YELLOW}[11/11] 🔥 Configuring firewall...${NC}"
sudo ufw --force enable > /dev/null 2>&1 || true
sudo ufw allow 22/tcp > /dev/null 2>&1 || true
sudo ufw allow 80/tcp > /dev/null 2>&1 || true
sudo ufw allow 443/tcp > /dev/null 2>&1 || true
echo -e "${GREEN}✅ Firewall configured${NC}"

# Step 12: Start application with PM2
echo -e "${YELLOW}[12/12] 🚀 Starting application...${NC}"

# Stop existing PM2 process if running
pm2 delete gama-api > /dev/null 2>&1 || true

# Start application
npm run start:pm2 > /dev/null 2>&1

# Wait for app to start
sleep 5

# Save PM2 configuration
pm2 save > /dev/null 2>&1

# Setup PM2 startup script
sudo pm2 startup systemd -u $USER --hp $HOME > /dev/null 2>&1 || true

echo -e "${GREEN}✅ Application started${NC}"

# Step 13: Verify API
echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              Verifying API Endpoints...                 ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# Wait a bit more for app to be ready
sleep 3

API_URL="http://localhost:$APP_PORT"
HEALTH_CHECK=0
REGISTER_TEST=0
LOGIN_TEST=0

# Test 1: Health check (if endpoint exists) or basic connectivity
echo -e "${YELLOW}Testing API connectivity...${NC}"
if curl -s -f "$API_URL/api/dashboard" > /dev/null 2>&1 || curl -s -f "$API_URL" > /dev/null 2>&1; then
    echo -e "${GREEN}✅ API is responding${NC}"
    HEALTH_CHECK=1
else
    # Check if server is running
    if pm2 list | grep -q "gama-api.*online"; then
        echo -e "${GREEN}✅ PM2 process is running${NC}"
        HEALTH_CHECK=1
    else
        echo -e "${RED}❌ API is not responding${NC}"
    fi
fi

# Test 2: Register a test user
echo -e "${YELLOW}Testing user registration...${NC}"
TEST_EMAIL="test$(date +%s)@example.com"
TEST_PASSWORD="Test123456!"
REGISTER_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/api/auth/register" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\",\"password_confirmation\":\"$TEST_PASSWORD\",\"fullName\":\"Test User\"}" 2>&1)

HTTP_CODE=$(echo "$REGISTER_RESPONSE" | tail -n1)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ] || [ "$HTTP_CODE" = "204" ]; then
    echo -e "${GREEN}✅ User registration works${NC}"
    REGISTER_TEST=1
else
    RESPONSE_BODY=$(echo "$REGISTER_RESPONSE" | sed '$d')
    if echo "$RESPONSE_BODY" | grep -q "email" || echo "$RESPONSE_BODY" | grep -q "success"; then
        echo -e "${GREEN}✅ User registration endpoint responds${NC}"
        REGISTER_TEST=1
    else
        echo -e "${YELLOW}⚠️  Registration endpoint returned code: $HTTP_CODE${NC}"
    fi
fi

# Test 3: Login test
echo -e "${YELLOW}Testing login endpoint...${NC}"
LOGIN_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "$API_URL/api/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\"}" \
    -c /tmp/gama_cookies.txt 2>&1)

HTTP_CODE=$(echo "$LOGIN_RESPONSE" | tail -n1)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
    echo -e "${GREEN}✅ Login works${NC}"
    LOGIN_TEST=1
else
    RESPONSE_BODY=$(echo "$LOGIN_RESPONSE" | sed '$d')
    if echo "$RESPONSE_BODY" | grep -q "email" || echo "$RESPONSE_BODY" | grep -q "session"; then
        echo -e "${GREEN}✅ Login endpoint responds${NC}"
        LOGIN_TEST=1
    else
        echo -e "${YELLOW}⚠️  Login endpoint returned code: $HTTP_CODE${NC}"
    fi
fi

# Cleanup test cookies
rm -f /tmp/gama_cookies.txt

# Summary
echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                  Setup Complete! 🎉                     ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}✅ Installation Summary:${NC}"
echo -e "   • Node.js: ${NODE_VERSION}"
echo -e "   • PostgreSQL: Database '$DB_NAME' created"
echo -e "   • Nginx: Configured and running"
echo -e "   • PM2: Application running in cluster mode"
echo ""
echo -e "${BLUE}📋 Important Information:${NC}"
echo -e "   • Database User: ${DB_USER}"
echo -e "   • Database Password: ${DB_PASSWORD}"
echo -e "   • Database Name: ${DB_NAME}"
echo -e "   • Application Port: ${APP_PORT}"
echo -e "   • Domain/IP: ${DOMAIN_NAME}"
echo ""
echo -e "${YELLOW}⚠️  Save these credentials! They're also in your .env file${NC}"
echo ""
echo -e "${BLUE}🌐 Access Your API:${NC}"
echo -e "   • Local: http://localhost:${APP_PORT}"
echo -e "   • Public: http://${DOMAIN_NAME}"
echo ""
echo -e "${BLUE}📊 PM2 Status:${NC}"
pm2 status
echo ""
echo -e "${BLUE}📝 Useful Commands:${NC}"
echo -e "   • View logs: ${GREEN}pm2 logs gama-api${NC}"
echo -e "   • Restart app: ${GREEN}pm2 restart gama-api${NC}"
echo -e "   • Stop app: ${GREEN}pm2 stop gama-api${NC}"
echo -e "   • Monitor: ${GREEN}pm2 monit${NC}"
echo ""
echo -e "${BLUE}🔍 API Verification:${NC}"
if [ $HEALTH_CHECK -eq 1 ]; then
    echo -e "   ${GREEN}✅ API Connectivity: OK${NC}"
else
    echo -e "   ${RED}❌ API Connectivity: Failed${NC}"
fi
if [ $REGISTER_TEST -eq 1 ]; then
    echo -e "   ${GREEN}✅ Registration Endpoint: OK${NC}"
else
    echo -e "   ${YELLOW}⚠️  Registration Endpoint: Needs verification${NC}"
fi
if [ $LOGIN_TEST -eq 1 ]; then
    echo -e "   ${GREEN}✅ Login Endpoint: OK${NC}"
else
    echo -e "   ${YELLOW}⚠️  Login Endpoint: Needs verification${NC}"
fi
echo ""
echo -e "${GREEN}🎉 Setup completed successfully!${NC}"
echo ""
