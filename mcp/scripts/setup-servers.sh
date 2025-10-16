#!/bin/bash

# setup-servers.sh - Clone and initialize all MCP servers
# This script clones the required MCP servers from their official repositories

set -e

echo "======================================"
echo "MCP Collection - Server Setup Script"
echo "======================================"
echo ""

SERVERS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../servers" && pwd)"
echo "Servers directory: $SERVERS_DIR"
echo ""

# Function to clone a server
clone_server() {
    local repo_url=$1
    local target_dir=$2
    local description=$3

    echo "📥 Setting up $description..."
    
    if [ -d "$target_dir" ]; then
        echo "   ✅ $description already exists at $target_dir"
    else
        echo "   ⬇️  Cloning from $repo_url..."
        git clone "$repo_url" "$target_dir"
        echo "   ✅ $description cloned successfully"
    fi
    echo ""
}

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Please install git first."
    exit 1
fi

echo "Starting server setup..."
echo ""

# Clone GitHub MCP Server
clone_server \
    "https://github.com/modelcontextprotocol/servers.git" \
    "$SERVERS_DIR/github-temp" \
    "GitHub MCP Server (temporary)"

if [ -d "$SERVERS_DIR/github-temp" ]; then
    if [ -d "$SERVERS_DIR/github-temp/src/github" ]; then
        mv "$SERVERS_DIR/github-temp/src/github" "$SERVERS_DIR/github"
        rm -rf "$SERVERS_DIR/github-temp"
        echo "✅ GitHub MCP Server extracted"
    else
        echo "❌ Could not find github server in cloned repo"
        rm -rf "$SERVERS_DIR/github-temp"
    fi
fi
echo ""

# Clone Playwright MCP Server
clone_server \
    "https://github.com/microsoft/playwright-mcp.git" \
    "$SERVERS_DIR/playwright" \
    "Playwright MCP Server"

# Clone Docker MCP Gateway
clone_server \
    "https://github.com/docker/mcp-gateway.git" \
    "$SERVERS_DIR/docker-gateway" \
    "Docker MCP Gateway"

echo "======================================"
echo "✅ Server setup complete!"
echo "======================================"
echo ""
echo "Next steps:"
echo "1. Build Docker images:"
echo "   cd $(dirname "$SERVERS_DIR")"
echo "   bash scripts/build-servers.sh"
echo ""
echo "2. Start the gateway:"
echo "   bash scripts/up.sh"
echo ""
echo "3. Verify it's running:"
echo "   curl http://localhost:7350/sse"
echo ""