#!/bin/bash

# Deployment script for AWS Lightsail Ubuntu instance
# Usage: bash scripts/deploy.sh

set -e

echo "🚀 Starting deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if .env file exists
if [ ! -f .env ]; then
    echo -e "${RED}❌ Error: .env file not found!${NC}"
    echo "Please create a .env file based on .env.example"
    exit 1
fi

# Install dependencies
echo -e "${YELLOW}📦 Installing dependencies...${NC}"
npm ci --production=false

# Run migrations
echo -e "${YELLOW}🗄️  Running database migrations...${NC}"
npm run migration:run

# Build the application (if needed)
# echo -e "${YELLOW}🔨 Building application...${NC}"
# npm run build

# Restart PM2
echo -e "${YELLOW}🔄 Restarting PM2...${NC}"
if pm2 list | grep -q "gama-api"; then
    npm run restart:pm2
else
    npm run start:pm2
fi

# Save PM2 configuration
pm2 save

echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
echo ""
echo "Application is running on: http://localhost:3333"
echo "PM2 Status:"
pm2 status
