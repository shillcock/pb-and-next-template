#!/bin/bash

# PocketBase Setup Script
# This script can run PocketBase in dev, test, or setup modes with automatic download capability

set -e  # Exit on any error

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Load environment variables from .env.local if it exists
if [ -f "$SCRIPT_DIR/.env.local" ]; then
    set -a  # automatically export all variables
    source "$SCRIPT_DIR/.env.local"
    set +a
fi

# Parse mode argument
MODE="${1:-dev}"

# Configuration based on mode
case "$MODE" in
    "dev")
        POCKETBASE_DATA_DIR="$SCRIPT_DIR/dev/pb_data"
        POCKETBASE_MIGRATIONS_DIR="$SCRIPT_DIR/pb_migrations"
        POCKETBASE_PORT="${POCKETBASE_PORT:-8090}"
        ADMIN_EMAIL="${POCKETBASE_ADMIN_EMAIL:-admin@example.com}"
        ADMIN_PASSWORD="${POCKETBASE_ADMIN_PASSWORD}"
        LOG_FILE="$SCRIPT_DIR/dev/pocketbase.log"
        MODE_PREFIX="[DEV]"
        ;;
    "test")
        POCKETBASE_DATA_DIR="$SCRIPT_DIR/test/pb_data"
        POCKETBASE_MIGRATIONS_DIR="$SCRIPT_DIR/pb_migrations"
        POCKETBASE_PORT="${POCKETBASE_TEST_PORT:-8091}"
        ADMIN_EMAIL="${POCKETBASE_TEST_ADMIN_EMAIL:-test@example.com}"
        ADMIN_PASSWORD="${POCKETBASE_TEST_ADMIN_PASSWORD}"
        LOG_FILE="$SCRIPT_DIR/test/pocketbase.log"
        MODE_PREFIX="[TEST]"
        ;;
    *)
        echo "Invalid mode: $MODE"
        echo "Usage: $0 {dev|test} [command]"
        exit 1
        ;;
esac

POCKETBASE_URL="http://127.0.0.1:${POCKETBASE_PORT}"
POCKETBASE_VERSION="${POCKETBASE_VERSION:-0.22.20}"
COMMAND="${2:-start}"  # Default command is 'start'

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}${MODE_PREFIX}${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}${MODE_PREFIX}${NC} $1"
}

print_error() {
    echo -e "${RED}${MODE_PREFIX}${NC} $1"
}

# Function to detect OS and architecture
detect_platform() {
    local os=$(uname -s | tr '[:upper:]' '[:lower:]')
    local arch=$(uname -m)
    
    case $os in
        darwin)
            os="darwin"
            ;;
        linux)
            os="linux"
            ;;
        *)
            print_error "Unsupported OS: $os"
            exit 1
            ;;
    esac
    
    case $arch in
        x86_64)
            arch="amd64"
            ;;
        arm64|aarch64)
            arch="arm64"
            ;;
        *)
            print_error "Unsupported architecture: $arch"
            exit 1
            ;;
    esac
    
    echo "${os}_${arch}"
}

# Function to download PocketBase
download_pocketbase() {
    local platform=$(detect_platform)
    local filename="pocketbase_${POCKETBASE_VERSION}_${platform}.zip"
    local download_url="https://github.com/pocketbase/pocketbase/releases/download/v${POCKETBASE_VERSION}/${filename}"
    
    print_status "Downloading PocketBase v${POCKETBASE_VERSION} for ${platform}..."
    
    # Download and extract to script directory
    cd "$SCRIPT_DIR"
    curl -L -o "$filename" "$download_url"
    unzip -o "$filename"
    rm "$filename"
    
    # Make executable
    chmod +x pocketbase
    
    print_status "PocketBase downloaded successfully!"
}

# Function to check if PocketBase is available
check_pocketbase() {
    # First check if local binary exists in script directory
    if [ -f "$SCRIPT_DIR/pocketbase" ]; then
        print_status "Using local PocketBase binary: $SCRIPT_DIR/pocketbase"
        POCKETBASE_CMD="$SCRIPT_DIR/pocketbase"
        return 0
    fi
    
    # Then check if it's in PATH
    if command -v pocketbase &> /dev/null; then
        print_status "Using PocketBase from PATH: $(which pocketbase)"
        POCKETBASE_CMD="pocketbase"
        return 0
    fi
    
    # If neither, offer to download
    print_warning "PocketBase not found locally or in PATH."
    if [ "$COMMAND" = "start" ] || [ "$COMMAND" = "setup" ]; then
        print_status "Downloading PocketBase..."
        download_pocketbase
        POCKETBASE_CMD="$SCRIPT_DIR/pocketbase"
    else
        print_error "PocketBase is required. Run with 'start' or 'setup' to auto-download."
        exit 1
    fi
}

# Function to check if PocketBase is already running
is_pocketbase_running() {
    if curl -s "$POCKETBASE_URL/api/health" > /dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

# Function to wait for PocketBase to start
wait_for_pocketbase() {
    local max_attempts=30
    local attempt=1
    
    print_status "Waiting for PocketBase to start..."
    
    while [ $attempt -le $max_attempts ]; do
        if curl -s "$POCKETBASE_URL/api/health" > /dev/null 2>&1; then
            print_status "PocketBase is ready!"
            return 0
        fi
        
        echo -n "."
        sleep 1
        attempt=$((attempt + 1))
    done
    
    print_error "PocketBase failed to start within ${max_attempts} seconds"
    return 1
}

# Function to create admin user
create_admin_user() {
    # Check if password is set
    if [ -z "$ADMIN_PASSWORD" ]; then
        print_warning "ADMIN_PASSWORD not set, skipping admin user creation"
        print_warning "Set POCKETBASE_ADMIN_PASSWORD (dev) or POCKETBASE_TEST_ADMIN_PASSWORD (test)"
        return 0
    fi
    
    print_status "Creating admin user..."
    
    # First, check if admin user already exists by trying to authenticate
    if curl -s -X POST "$POCKETBASE_URL/api/admins/auth-with-password" \
        -H "Content-Type: application/json" \
        -d "{\"identity\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" > /dev/null 2>&1; then
        print_warning "Admin user already exists!"
        return 0
    fi
    
    # Create the admin user
    local response=$(curl -s -X POST "$POCKETBASE_URL/api/admins" \
        -H "Content-Type: application/json" \
        -d "{
            \"email\":\"$ADMIN_EMAIL\",
            \"password\":\"$ADMIN_PASSWORD\",
            \"passwordConfirm\":\"$ADMIN_PASSWORD\"
        }")
    
    if echo "$response" | grep -q "email"; then
        print_status "Admin user created successfully!"
        print_status "Email: $ADMIN_EMAIL"
        print_status "Password: $ADMIN_PASSWORD"
        if [ "$MODE" != "test" ]; then
            print_warning "Please change the default password after first login!"
        fi
    else
        print_error "Failed to create admin user"
        print_error "Response: $response"
        return 1
    fi
}

# Function to stop PocketBase
stop_pocketbase() {
    print_status "Stopping PocketBase..."
    
    # Kill processes on the specific port
    if lsof -ti:$POCKETBASE_PORT > /dev/null 2>&1; then
        lsof -ti:$POCKETBASE_PORT | xargs kill -9 2>/dev/null || true
        sleep 2
        print_status "PocketBase stopped"
    else
        print_status "PocketBase not running on port $POCKETBASE_PORT"
    fi
}

# Function to clean data
clean_data() {
    print_status "Cleaning data..."
    if [ -d "$POCKETBASE_DATA_DIR" ]; then
        rm -rf "$POCKETBASE_DATA_DIR"
        print_status "Data directory cleaned: $POCKETBASE_DATA_DIR"
    else
        print_status "No data directory to clean: $POCKETBASE_DATA_DIR"
    fi
    
    # Also remove log file
    if [ -f "$LOG_FILE" ]; then
        rm -f "$LOG_FILE"
        print_status "Log file removed: $LOG_FILE"
    fi
}

# Function to start PocketBase
start_pocketbase() {
    print_status "Starting PocketBase on port $POCKETBASE_PORT..."
    
    # Create required directories if they don't exist
    mkdir -p "$(dirname "$POCKETBASE_DATA_DIR")"
    mkdir -p "$(dirname "$LOG_FILE")"
    mkdir -p "$POCKETBASE_MIGRATIONS_DIR"
    
    # Start PocketBase with configuration
    nohup $POCKETBASE_CMD serve \
        --dir="$POCKETBASE_DATA_DIR" \
        --migrationsDir="$POCKETBASE_MIGRATIONS_DIR" \
        --http="127.0.0.1:$POCKETBASE_PORT" > "$LOG_FILE" 2>&1 &
    
    # Wait for it to start
    wait_for_pocketbase
}

# Function to get auth token
get_auth_token() {
    print_status "Getting auth token..."
    
    local response=$(curl -s -X POST "$POCKETBASE_URL/api/admins/auth-with-password" \
        -H "Content-Type: application/json" \
        -d "{\"identity\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}")
    
    local token=$(echo "$response" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    
    if [ -n "$token" ]; then
        print_status "Auth token: $token"
        echo "$token"
    else
        print_error "Failed to get auth token"
        print_error "Response: $response"
        return 1
    fi
}

# Function to show status
show_status() {
    if is_pocketbase_running; then
        print_status "PocketBase is running on port $POCKETBASE_PORT"
        print_status "Admin UI: $POCKETBASE_URL/_/"
        print_status "API: $POCKETBASE_URL/api/"
        print_status "Data Directory: $POCKETBASE_DATA_DIR"
        print_status "Migrations Directory: $POCKETBASE_MIGRATIONS_DIR"
        print_status "Log File: $LOG_FILE"
    else
        print_status "PocketBase is not running on port $POCKETBASE_PORT"
    fi
}

# Main setup function
setup_pocketbase() {
    print_status "Setting up PocketBase in $MODE mode..."
    
    # Check/download PocketBase
    check_pocketbase
    
    # For test mode, always start fresh
    if [ "$MODE" = "test" ]; then
        stop_pocketbase
        clean_data
    fi
    
    # Check if already running
    if is_pocketbase_running; then
        print_warning "PocketBase is already running on port $POCKETBASE_PORT!"
    else
        start_pocketbase
    fi
    
    # Create admin user
    create_admin_user
    
    print_status "Setup complete!"
    show_status
}

# Handle commands
case "$COMMAND" in
    "start"|"setup")
        setup_pocketbase
        ;;
    "stop")
        stop_pocketbase
        ;;
    "restart")
        stop_pocketbase
        sleep 1
        check_pocketbase
        start_pocketbase
        create_admin_user
        ;;
    "clean")
        stop_pocketbase
        clean_data
        ;;
    "reset")
        stop_pocketbase
        clean_data
        setup_pocketbase
        ;;
    "status")
        show_status
        ;;
    "token"|"auth")
        get_auth_token
        ;;
    "download")
        download_pocketbase
        ;;
    *)
        echo "Usage: $0 {dev|test} {start|stop|restart|clean|reset|status|token|download}"
        echo ""
        echo "Modes:"
        echo "  dev   - Development mode (port 8090, ./dev/pb_data, persistent data)"
        echo "  test  - Test mode (port 8091, ./test/pb_data, fresh data each run)"
        echo ""
        echo "Commands:"
        echo "  start/setup - Start PocketBase and create admin user"
        echo "  stop        - Stop PocketBase"
        echo "  restart     - Stop and start PocketBase"
        echo "  clean       - Stop and remove data"
        echo "  reset       - Clean and setup fresh"
        echo "  status      - Show running status"
        echo "  token/auth  - Get admin auth token"
        echo "  download    - Download PocketBase binary"
        echo ""
        echo "Environment variables:"
        echo "  POCKETBASE_VERSION           - Version to download (default: 0.22.20)"
        echo ""
        echo "Dev mode variables:"
        echo "  POCKETBASE_PORT              - Port (default: 8090)"
        echo "  POCKETBASE_ADMIN_EMAIL       - Admin email (default: admin@example.com)"
        echo "  POCKETBASE_ADMIN_PASSWORD    - Admin password (required)"
        echo ""
        echo "Test mode variables:"
        echo "  POCKETBASE_TEST_PORT         - Port (default: 8091)"
        echo "  POCKETBASE_TEST_ADMIN_EMAIL  - Admin email (default: test@example.com)"
        echo "  POCKETBASE_TEST_ADMIN_PASSWORD - Admin password (required)"
        echo ""
        echo "Examples:"
        echo "  $0 dev start              # Start development server"
        echo "  $0 test reset             # Setup fresh test environment"
        echo "  $0 dev status             # Check dev server status"
        echo "  TOKEN=\$($0 test token)     # Get test auth token"
        exit 1
        ;;
esac
