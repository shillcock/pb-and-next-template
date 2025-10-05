# PocketBase Setup

This directory contains PocketBase - a lightweight, single-file backend with real-time database, authentication, file storage, and admin dashboard.

## Quick Start

### Development Mode (Default)

Run the setup script to start PocketBase for development:

```bash
./pb.sh dev start
# or simply
./pb.sh
```

### Test Mode

For integration tests, use test mode (always starts fresh):

```bash
./pb.sh test start
```


This will:
- Download PocketBase automatically if not found
- Start the server on the appropriate port
- Create a default admin user
- Set up organized data directories

## Admin Credentials

### Using .env.local (Recommended)

The easiest way to set admin credentials is to create a `.env.local` file in this directory:

```bash
# Copy the example file
cp .env.local.example .env.local

# Edit with your credentials
# POCKETBASE_ADMIN_EMAIL=admin@example.com
# POCKETBASE_ADMIN_PASSWORD=your_secure_password_here
```

The `.env.local` file is automatically loaded by `pb.sh` and is git-ignored for security.

### Using Environment Variables

You can also pass credentials directly via environment variables:

```bash
# For dev mode
POCKETBASE_ADMIN_EMAIL="admin@example.com" POCKETBASE_ADMIN_PASSWORD="your_password" ./pb.sh dev

# For test mode  
POCKETBASE_TEST_ADMIN_EMAIL="test@example.com" POCKETBASE_TEST_ADMIN_PASSWORD="your_password" ./pb.sh test
```

**Note**: If no password is provided, PocketBase will start without creating an admin user. You can then create one manually via the admin UI.

## Available Commands

The script supports multiple modes and commands:

### Modes
- `dev` - Development mode (port 8090, `./dev/pb_data`, persistent data)
- `test` - Test mode (port 8091, `./test/pb_data`, fresh data each run)

**Production**: Uses [PocketHost.io](https://pockethost.io) for hosted PocketBase

### Commands
```bash
./pb.sh {mode} start    # Start PocketBase (default command)
./pb.sh {mode} stop     # Stop PocketBase
./pb.sh {mode} restart  # Restart PocketBase
./pb.sh {mode} clean    # Stop and remove data
./pb.sh {mode} reset    # Clean and setup fresh
./pb.sh {mode} status   # Show running status
./pb.sh {mode} token    # Get admin auth token
./pb.sh {mode} download # Download PocketBase binary
```

## URLs

After setup, you can access:

### Development Mode
- **Admin Dashboard**: `http://127.0.0.1:8090/_/`
- **API Base URL**: `http://127.0.0.1:8090/api/`
- **Health Check**: `http://127.0.0.1:8090/api/health`

### Test Mode
- **Admin Dashboard**: `http://127.0.0.1:8091/_/`
- **API Base URL**: `http://127.0.0.1:8091/api/`
- **Health Check**: `http://127.0.0.1:8091/api/health`

## Manual Operations

### Start PocketBase Manually
```bash
./pocketbase serve
```

### Start with Custom Port
```bash
./pocketbase serve --http="127.0.0.1:8080"
```

### View Help
```bash
./pocketbase --help
```

## File Structure

After initialization, this directory will contain:

```
pocketbase/
├── README.md              # This file
├── pb.sh                  # PocketBase runner script
├── pocketbase             # PocketBase binary (after download)
├── pb_migrations/         # Shared database migrations (version controlled)
│   └── README.md         # Migration documentation
├── dev/                   # Development environment
│   ├── pb_data/           # Dev database and files (git-ignored)
│   │   ├── data.db       # SQLite database
│   │   ├── logs.db       # Application logs
│   │   └── storage/      # File uploads
│   └── pocketbase.log     # Dev server logs (git-ignored)
└── test/                  # Test environment
    ├── pb_data/           # Test database and files (git-ignored)
    │   ├── data.db       # SQLite database
    │   ├── logs.db       # Application logs
    │   └── storage/      # File uploads
    └── pocketbase.log     # Test server logs (git-ignored)
```

## Logs

When PocketBase runs in the background (via setup script), logs are written to:
```bash
tail -f pocketbase.log
```

For real-time logs when running manually:
```bash
./pocketbase serve --debug
```

## Stop PocketBase

To stop the background server:
```bash
pkill -f "pocketbase serve"
```

Or use the script:
```bash
./setup-pocketbase.sh stop
```

## Development Tips

### Environment Variables
```bash
# Dev mode custom credentials
export POCKETBASE_ADMIN_EMAIL="dev@example.com"
export POCKETBASE_ADMIN_PASSWORD="your_secure_password"
./pb.sh dev

# Test mode custom credentials
export POCKETBASE_TEST_ADMIN_EMAIL="test@example.com"
export POCKETBASE_TEST_ADMIN_PASSWORD="your_test_password"
./pb.sh test
```

### API Usage Examples

#### Authentication (Dev Mode)
```bash
# Admin login (use your configured password)
curl -X POST http://127.0.0.1:8090/api/admins/auth-with-password \
  -H "Content-Type: application/json" \
  -d '{"identity":"admin@example.com","password":"YOUR_PASSWORD"}'
```

#### Authentication (Test Mode)
```bash
# Test admin login (use your configured password)
curl -X POST http://127.0.0.1:8091/api/admins/auth-with-password \
  -H "Content-Type: application/json" \
  -d '{"identity":"test@example.com","password":"YOUR_PASSWORD"}'
```

#### Create Collection
```bash
# First get admin token, then:
curl -X POST http://127.0.0.1:8090/api/collections \
  -H "Authorization: Bearer YOUR_ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"posts","type":"base","schema":[{"name":"title","type":"text","required":true}]}'
```

## Database Migrations

PocketBase uses JavaScript migrations stored in `pb_migrations/` directory. These migrations:
- **Are shared** between all environments (dev, test, setup)
- **Should be version controlled** (committed to git)
- **Define your database schema** (collections, fields, indexes)

### Creating Migrations

**Via Admin UI (Recommended):**
```bash
./pb.sh dev start
# Visit http://127.0.0.1:8090/_/
# Create collections/fields through UI
# Migrations are auto-generated
```

**Manual Migration Files:**
Create timestamped files in `pb_migrations/`:
```javascript
// 1674567890_create_posts.js
migrate((db) => {
  const collection = new Collection({
    "name": "posts",
    "type": "base",
    "schema": [{
      "name": "title",
      "type": "text",
      "required": true
    }]
  })
  return Dao(db).saveCollection(collection)
})
```

See `pb_migrations/README.md` for detailed migration documentation.

## Production Deployment

This project uses [PocketHost.io](https://pockethost.io) for production PocketBase hosting.

### PocketHost Benefits
- **Zero configuration** - batteries included setup
- **99.964% uptime** with no server management
- **Built-in features**: database, auth, email, SSL, cloud functions
- **Easy migration export** when ready to self-host
- **30-second setup time**

### Deployment Process
1. **Develop locally** with `./pb.sh dev`
2. **Test migrations** with `./pb.sh test reset`
3. **Deploy to PocketHost** - upload your `pb_migrations/` directory
4. **Configure production** settings in PocketHost dashboard

### Migration Sync
Your local `pb_migrations/` directory can be uploaded to PocketHost to keep schemas in sync between local development and production.

## Integration Testing

The test mode is designed for integration tests:

```bash
# In your test setup
./pb.sh test reset    # Fresh test environment

# Get auth token for tests
TOKEN=$(./pb.sh test token)

# Use in tests
curl -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8091/api/collections

# Clean up after tests
./pb.sh test clean
```

### Test Script Example
```bash
#!/bin/bash
set -e

# Setup test environment
./pocketbase/pb.sh test reset

# Get auth token
TOKEN=$(./pocketbase/pb.sh test token)

# Run your tests here
npm test

# Cleanup
./pocketbase/pb.sh test clean
```

### Backup

To backup your data:
```bash
# Copy the entire pb_data directory
cp -r pb_data/ pb_data_backup_$(date +%Y%m%d_%H%M%S)/
```

### Reset Database

To start fresh (⚠️ **This deletes all data**):
```bash
./setup-pocketbase.sh stop
rm -rf pb_data/
./setup-pocketbase.sh setup
```

## Troubleshooting

### Port Already in Use
If port 8090 is busy, you can start PocketBase on a different port:
```bash
./pocketbase serve --http="127.0.0.1:8091"
```

### Permission Issues
Make sure the script is executable:
```bash
chmod +x setup-pocketbase.sh
```

### Server Won't Start
Check if another instance is running:
```bash
ps aux | grep pocketbase
```

Kill existing processes:
```bash
pkill -f pocketbase
```

### Check Server Status
```bash
curl http://127.0.0.1:8090/api/health
```

## Useful Links

- [PocketBase Documentation](https://pocketbase.io/docs/)
- [JavaScript SDK](https://github.com/pocketbase/js-sdk)
- [Go SDK](https://github.com/pocketbase/pocketbase)
- [API Reference](https://pocketbase.io/docs/api-records/)
- [Admin UI Guide](https://pocketbase.io/docs/admin-ui/)

## Git Integration

This entire `pocketbase/` directory is git-ignored to prevent committing:
- Binary files
- Database files
- User-uploaded content
- Logs

Only this README and the setup script should be version controlled if needed.