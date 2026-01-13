# Installation Instructions

## For Ubuntu/Linux Servers (AWS Lightsail, DigitalOcean, etc.)

### Step 1: Clone the Repository
```bash
git clone <your-repository-url>
cd gama-aws-lightsail
```

### Step 2: Run Setup Script
```bash
bash setup.sh
```

**That's it!** The script will:
- Install all dependencies
- Setup PostgreSQL database
- Configure everything automatically
- Start the server
- Verify API endpoints

### Step 3: Verify Installation
```bash
bash verify-api.sh
```

## What You'll Get

After setup completes, you'll see:
- ✅ Database credentials (save these!)
- ✅ API URL (local and public)
- ✅ PM2 status
- ✅ API verification results

## Access Your API

- **Local**: `http://localhost:3333`
- **Public**: `http://your-server-ip` or `http://your-domain.com`

## Important Files

- `.env` - Contains all configuration (including database password)
- `setup.sh` - Complete setup script
- `verify-api.sh` - API verification script
- `QUICKSTART.md` - Quick reference guide
- `README.md` - Full documentation

## Troubleshooting

If something goes wrong:
1. Check the error messages in the script output
2. Review logs: `pm2 logs gama-api`
3. Check database: `sudo systemctl status postgresql`
4. Check nginx: `sudo nginx -t`

For more help, see `README.md` or `QUICKSTART.md`
