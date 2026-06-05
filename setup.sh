#!/bin/bash
set -e

echo "🚀 Hermes Agent Docker Setup - Automated Installation"
echo "===================================================="

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

error() { echo -e "${RED}✗ Error: $1${NC}"; exit 1; }
success() { echo -e "${GREEN}✓ $1${NC}"; }
info() { echo -e "${BLUE}ℹ $1${NC}"; }

# Step 1: Create data directory
info "[1/6] Creating data directory..."
mkdir -p data
success "Data directory ready"
echo ""

# Step 2: Generate .env
info "[2/6] Generating secure .env file..."
if [ -f .env ]; then
  echo -e "${YELLOW}⚠ .env already exists - skipping${NC}"
  else
    cp .env.example .env
      API_KEY=$(openssl rand -hex 24)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/CHANGE_ME_openssl_rand_hex_24/$API_KEY/" .env
              else
                  sed -i "s/CHANGE_ME_openssl_rand_hex_24/$API_KEY/" .env
                    fi
                      success ".env generated with secure API_SERVER_KEY"
                      fi
                      echo ""

                      # Step 3: Verify Docker
                      info "[3/6] Checking Docker..."
                      ! command -v docker &> /dev/null && error "Docker not installed"
                      ! docker ps &> /dev/null && error "Docker daemon not running"
                      success "Docker is ready"
                      echo ""

                      # Step 4: Pull image
                      info "[4/6] Pulling Hermes Agent Docker image..."
                      docker pull nousresearch/hermes-agent:latest || error "Failed to pull image"
                      success "Docker image pulled"
                      echo ""

                      # Step 5: Run wizard
                      info "[5/6] Running Hermes Agent setup wizard..."
                      echo -e "${YELLOW}Follow the prompts to configure your AI provider${NC}"
                      echo ""
                      docker run -it --rm -v "$PWD/data:/opt/data" nousresearch/hermes-agent setup || error "Wizard failed"
                      success "Setup wizard completed"
                      echo ""

                      # Step 6: Start container
                      info "[6/6] Starting Docker container..."
                      docker compose up -d || error "Failed to start container"
                      sleep 5
                      success "Docker container started"
                      echo ""

                      echo -e "${GREEN}╔════════════════════════════════════╗${NC}"
                      echo -e "${GREEN}║ ✓ Hermes Agent is ready!          ║${NC}"
                      echo -e "${GREEN}╚════════════════════════════════════╝${NC}"
                      echo ""
                      echo -e "${BLUE}Access Points:${NC}"
                      echo "  Dashboard:     http://localhost:9119"
                      echo "  API Endpoint:  http://localhost:8642/v1"
                      echo ""
                      echo -e "${BLUE}Next Steps:${NC}"
                      echo "  1. Update .env with your OpenAI API key"
                      echo "  2. Restart: docker compose restart hermes"
                      echo "  3. Test API: bash operations.sh test-api"
                      echo ""
                      echo -e "${YELLOW}Commands:${NC}"
                      echo "  bash operations.sh start|stop|restart|logs|backup|reset|test-api"
                      echo ""
