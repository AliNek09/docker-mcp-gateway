# MCP Infrastructure Technical Guide (WSL 2 • Single Gateway • Both Copilot Clients)

This guide provides concrete commands, file templates, and operational notes to implement a centralized MCP stack in WSL 2 under ~/mcp-collection. It supports both GitHub Copilot CLI and GitHub Copilot in VS Code via a single MCP Gateway.

## Prerequisites
- WSL 2 Linux distro (Ubuntu recommended)
- Docker Desktop with WSL 2 integration enabled; docker and docker compose usable inside WSL
- Git installed in WSL
- GitHub Copilot CLI already installed (do not install here)
- VS Code with GitHub Copilot extension (for VS Code client usage)

Reference links:
- MCP Catalog: https://docs.docker.com/ai/mcp-catalog-and-toolkit/catalog/
- MCP Gateway: https://github.com/docker/mcp-gateway
- GitHub Copilot CLI: https://github.com/features/copilot/cli
- Extend Copilot Chat with MCP: https://docs.github.com/en/copilot/how-tos/provide-context/use-mcp/extend-copilot-chat-with-mcp
- VS Code Copilot MCP servers: https://code.visualstudio.com/docs/copilot/customization/mcp-servers

## WSL 2 Setup Commands
Create the directory layout and placeholder files.

```bash
# 1) Create folders
mkdir -p \
  ~/mcp-collection/mcp/gateway/config \
  ~/mcp-collection/mcp/servers \
  ~/mcp-collection/mcp/scripts \
  ~/mcp-collection/clients/copilot-cli \
  ~/mcp-collection/clients/vscode

# 2) Optional: initialize empty placeholders
touch ~/mcp-collection/mcp/docker-compose.yml \
      ~/mcp-collection/mcp/gateway/config/gateway.yaml

# 3) Enter project root
cd ~/mcp-collection
```

## Docker Compose Configuration
Single compose file for the gateway and all selected MCP servers.

```yaml
# ~/mcp-collection/mcp/docker-compose.yml
services:
  mcp-gateway:
    image: ghcr.io/docker/mcp-gateway:latest   # verify tag/version in repo
    container_name: mcp-gateway
    ports:
      - "7350:7350"           # Gateway endpoint exposed to clients
    volumes:
      - ./gateway/config:/app/config:ro
    environment:
      - GATEWAY_CONFIG=/app/config/gateway.yaml
    restart: unless-stopped

  # Example MCP servers (replace with actual catalog images and settings)
  mcp-server-example1:
    image: <catalog-image-1>:<tag>
    container_name: mcp-server-example1
    env_file:
      - ./servers/example1/.env
    # If the server provides WS/HTTP endpoint for the gateway, expose its port:
    # ports:
    #   - "8081:8081"
    restart: unless-stopped

  mcp-server-example2:
    image: <catalog-image-2>:<tag>
    container_name: mcp-server-example2
    env_file:
      - ./servers/example2/.env
    # ports:
    #   - "8082:8082"
    restart: unless-stopped

# networks:
#   mcpnet:
#     driver: bridge
```

Notes:
- Define each server as a Compose service; keep secrets in per-server .env files under mcp/servers/<name>/.env (never commit).
- If a server requires stdio/process transport only, prefer running it outside Docker or use an image that exposes WS/HTTP.
- If using a custom network, add networks and attach services accordingly.

## MCP Gateway Setup
Declare servers and transports in gateway.yaml.

```yaml
# ~/mcp-collection/mcp/gateway/config/gateway.yaml
servers:
  # Containerized server via WS/HTTP (adjust url and port to match service)
  - id: example1
    transport: ws          # or http
    url: http://mcp-server-example1:8081

  - id: example2
    transport: ws
    url: http://mcp-server-example2:8082

  # For local stdio (non-container) servers, pattern example:
  # - id: local-stdio
  #   transport: process
  #   command: ["bash", "-lc", "your-mcp-server --stdio"]
  #   env:
  #     API_KEY: ${API_KEY}
```

Guidance:
- Ensure service names (mcp-server-example1) match Compose services, enabling gateway-to-server resolution on the Docker network.
- Use ports only when servers expose a TCP endpoint; otherwise use process transport.

## Client Configuration Files
Both clients should target the gateway endpoint. Configure them to connect to ws/http on localhost:7350 (adjust if you change the port).

- GitHub Copilot CLI
  - Configure the CLI to use the MCP Gateway endpoint per your installed version’s documentation. Common approaches include a CLI config entry or environment variable to set the MCP endpoint.
  - Suggested placeholder file to store your team’s agreed configuration or notes:
    - ~/mcp-collection/clients/copilot-cli/README.md (describe how to point the CLI at ws://localhost:7350)
  - Refer to: https://github.com/features/copilot/cli and the “Extend Copilot Chat with MCP” page for the most current steps.

- GitHub Copilot in VS Code
  - Add a user/workspace setting pointing to the gateway as the single MCP server. Example settings.json snippet:

```json
{
  "github.copilot.chat.mcpServers": {
    "mcp-gateway": {
      "transport": "ws",
      "url": "ws://localhost:7350"
    }
  }
}
```

  - See: https://code.visualstudio.com/docs/copilot/customization/mcp-servers

## Environment Variables
Example per-server .env file (do not commit):

```
# ~/mcp-collection/mcp/servers/example1/.env
API_KEY=your-api-key
MODEL_NAME=your-model
OTHER_SETTING=value
```

Recommendations:
- Store only non-secret defaults in repo; keep secrets in .env files or a secrets manager.
- If multiple environments exist, prefix files (e.g., .env.dev, .env.prod) and switch via env_file in Compose.

## Management Scripts
Create helper scripts under mcp/scripts/.

up.sh
```bash
#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="${SCRIPT_DIR%/scripts}"
docker compose -f "$ROOT_DIR/docker-compose.yml" up -d
```

down.sh
```bash
#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="${SCRIPT_DIR%/scripts}"
docker compose -f "$ROOT_DIR/docker-compose.yml" down
```

status.sh
```bash
#!/usr/bin/env bash
set -euo pipefail
# Container status
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' | sed '1q;d;'; docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
# Gateway port check (adjust if changed)
if command -v ss >/dev/null 2>&1; then ss -ltn | grep ":7350" || true; else netstat -ltn | grep ":7350" || true; fi
```

Make executable:
```bash
chmod +x ~/mcp-collection/mcp/scripts/*.sh
```

## Troubleshooting
- Docker not available in WSL: Ensure Docker Desktop is running and WSL integration enabled; `docker info` inside WSL should succeed.
- Port 7350 in use: Change the published port in docker-compose.yml and VS Code/Copilot CLI configs to match.
- Gateway cannot reach servers: Verify service names, ports, and that servers expose WS/HTTP endpoints; check `docker logs mcp-gateway` and server logs.
- Missing secrets: Ensure per-server .env files exist and env_file paths are correct.
- DNS/network issues: If using custom networks, ensure all services share the same network or add explicit `networks:`.
- Version drift: Pull latest images (`docker compose -f mcp/docker-compose.yml pull`) and restart; review upstream release notes.

---
With these templates and commands, you can bring up a centralized MCP stack in WSL 2, expose it through a single MCP Gateway, and connect both GitHub Copilot CLI and VS Code Copilot to the same endpoint.