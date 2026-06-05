#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

case "$1" in
  start)
      echo -e "${BLUE}Starting Hermes Agent...${NC}"
          docker compose up -d
              sleep 2
                  docker compose logs -f hermes
                      ;;
                        stop)
                            echo -e "${BLUE}Stopping Hermes Agent...${NC}"
                                docker compose down
                                    echo -e "${GREEN}✓ Stopped${NC}"
                                        ;;
                                          restart)
                                              echo -e "${BLUE}Restarting Hermes Agent...${NC}"
                                                  docker compose restart hermes
                                                      sleep 2
                                                          docker compose logs -f hermes
                                                              ;;
                                                                logs)
                                                                    docker compose logs -f hermes
                                                                        ;;
                                                                          cli)
                                                                              echo -e "${BLUE}Opening Hermes CLI...${NC}"
                                                                                  docker exec -it hermes-agent /opt/hermes/.venv/bin/hermes
                                                                                      ;;
                                                                                        backup)
                                                                                            BACKUP_FILE="hermes-backup-$(date +%F_%H-%M-%S).tgz"
                                                                                                echo -e "${BLUE}Creating backup: $BACKUP_FILE${NC}"
                                                                                                    tar -czf "$BACKUP_FILE" data/
                                                                                                        echo -e "${GREEN}✓ Backup created: $BACKUP_FILE${NC}"
                                                                                                            ls -lh "$BACKUP_FILE"
                                                                                                                ;;
                                                                                                                  reset)
                                                                                                                      echo -e "${RED}⚠ This will delete ALL agent data. Continue? (y/N)${NC}"
                                                                                                                          read -r response
                                                                                                                              if [ "$response" = "y" ]; then
                                                                                                                                    docker compose down
                                                                                                                                          rm -rf data/
                                                                                                                                                echo -e "${GREEN}✓ Reset complete. Run 'bash setup.sh' to reinitialize.${NC}"
                                                                                                                                                    else
                                                                                                                                                          echo "Cancelled."
                                                                                                                                                              fi
                                                                                                                                                                  ;;
                                                                                                                                                                    test-api)
                                                                                                                                                                        echo -e "${BLUE}Testing API endpoint...${NC}"
                                                                                                                                                                            if [ -f .env ]; then
                                                                                                                                                                                  source .env
                                                                                                                                                                                        if [ -z "$API_SERVER_KEY" ]; then
                                                                                                                                                                                                echo -e "${RED}✗ API_SERVER_KEY not found in .env${NC}"
                                                                                                                                                                                                        exit 1
                                                                                                                                                                                                              fi
                                                                                                                                                                                                                    echo -e "${BLUE}Requesting available models...${NC}"
                                                                                                                                                                                                                          curl -s http://localhost:8642/v1/models \
                                                                                                                                                                                                                                  -H "Authorization: Bearer $API_SERVER_KEY" | jq . || echo "API not responding yet. Check logs."
                                                                                                                                                                                                                                      else
                                                                                                                                                                                                                                            echo -e "${RED}✗ .env file not found${NC}"
                                                                                                                                                                                                                                                  exit 1
                                                                                                                                                                                                                                                      fi
                                                                                                                                                                                                                                                          ;;
                                                                                                                                                                                                                                                            status)
                                                                                                                                                                                                                                                                echo -e "${BLUE}Hermes Agent Status:${NC}"
                                                                                                                                                                                                                                                                    docker compose ps
                                                                                                                                                                                                                                                                        ;;
                                                                                                                                                                                                                                                                          *)
                                                                                                                                                                                                                                                                              echo "Hermes Agent Operations"
                                                                                                                                                                                                                                                                                  echo ""
                                                                                                                                                                                                                                                                                      echo "Usage: $0 {start|stop|restart|logs|cli|backup|reset|test-api|status}"
                                                                                                                                                                                                                                                                                          echo ""
                                                                                                                                                                                                                                                                                              echo "Commands:"
                                                                                                                                                                                                                                                                                                  echo "  start      - Start container and show logs"
                                                                                                                                                                                                                                                                                                      echo "  stop       - Stop container"
                                                                                                                                                                                                                                                                                                          echo "  restart    - Restart container"
                                                                                                                                                                                                                                                                                                              echo "  logs       - View live logs"
                                                                                                                                                                                                                                                                                                                  echo "  cli        - Access Hermes CLI"
                                                                                                                                                                                                                                                                                                                      echo "  backup     - Create compressed backup"
                                                                                                                                                                                                                                                                                                                          echo "  reset      - Delete all data (careful!)"
                                                                                                                                                                                                                                                                                                                              echo "  test-api   - Test API endpoint"
                                                                                                                                                                                                                                                                                                                                  echo "  status     - Show container status"
                                                                                                                                                                                                                                                                                                                                      exit 1
                                                                                                                                                                                                                                                                                                                                          ;;
                                                                                                                                                                                                                                                                                                                                          esac
