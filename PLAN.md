# MCP Infrastructure Plan (WSL 2 • Centralized • Both Copilot Clients)

## Project Overview
Set up a centralized MCP infrastructure in WSL 2 that serves both GitHub Copilot CLI and GitHub Copilot in VS Code through a single MCP Gateway. The stack runs via one docker-compose.yml and hosts multiple MCP servers from the catalog. No application development is included.

- Environment: WSL 2 with Docker
- Architecture: Single MCP Gateway fronting multiple MCP servers
- Clients: GitHub Copilot CLI and GitHub Copilot in VS Code
- Location: ~/mcp-collection (inside WSL 2 home)

References:
- MCP Catalog: https://docs.docker.com/ai/mcp-catalog-and-toolkit/catalog/
- MCP Gateway: https://github.com/docker/mcp-gateway
- GitHub Copilot CLI: https://github.com/features/copilot/cli
- Copilot + MCP (GitHub Docs): https://docs.github.com/en/copilot/how-tos/provide-context/use-mcp/extend-copilot-chat-with-mcp
- VS Code Copilot MCP servers: https://code.visualstudio.com/docs/copilot/customization/mcp-servers

## Goals and Objectives
- Single, reproducible infrastructure for MCP in ~/mcp-collection
- One docker-compose.yml orchestrating gateway and all servers
- Secure, isolated configuration using .env files per server
- Interoperable client access for Copilot CLI and VS Code Copilot
- Clear phases from bootstrap to operations

## System Architecture
- Clients: Copilot CLI, VS Code Copilot
- Entry point: MCP Gateway (Docker container), exposed on localhost (e.g., 7350)
- Backends: Multiple MCP servers (Docker containers) from MCP Catalog
- Networking: Containers communicate on a Docker network; gateway resolves servers by service name
- Secrets: Stored in per-server .env files (not committed)

Data flow:
Clients → MCP Gateway → MCP Servers → External providers (per server)

## Client Support Matrix
- GitHub Copilot CLI: Connects to the gateway endpoint (ws/http) and uses registered servers
- GitHub Copilot in VS Code: Configured via VS Code settings to reach the same gateway and servers

## Directory Structure (target in WSL 2)
```
~/mcp-collection/
  PLAN.md
  TECH.md
  mcp/
    docker-compose.yml      # Single compose with gateway + all servers
    gateway/
      config/
        gateway.yaml        # Gateway configuration (declares servers)
    servers/
      <server-1>/
        .env                # Secrets/config (gitignored)
      <server-2>/
        .env
    scripts/
      up.sh                 # Start all
      down.sh               # Stop all
      status.sh             # Health checks
  clients/
    copilot-cli/            # CLI integration notes/config (see TECH.md)
    vscode/                 # VS Code settings guidance (see TECH.md)
```

## Implementation Phases
1) Bootstrap
- Create ~/mcp-collection and folders; initialize empty files

2) Author Core Config
- Write mcp/docker-compose.yml with gateway + chosen servers
- Write mcp/gateway/config/gateway.yaml declaring server transports/URLs

3) Add Servers from Catalog
- For each server, create mcp/servers/<name>/.env with required API keys/settings
- Update compose and gateway.yaml entries

4) Bring Up Infrastructure
- Start via docker compose; verify containers and logs

5) Configure Clients
- Point Copilot CLI and VS Code to the gateway endpoint (see TECH.md)

6) Validate
- Confirm servers register in gateway logs; run basic connectivity checks

7) Operate and Update
- Manage secrets via .env; pull image updates; add/remove servers as needed

This plan outlines the what and why. See TECH.md for commands, file templates, and troubleshooting.