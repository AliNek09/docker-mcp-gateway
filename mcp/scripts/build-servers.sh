#!/bin/bash

# build-servers.sh - Build all MCP server Docker images
# This script builds Docker images for all MCP servers

set -e

echo "======================================"
echo "MCP Collection - Build Servers Script"
echo "======================================"
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MCP_DIR="$(dirname "$SCRIPT_DIR")"
SERVERS_DIR="$MCP_DIR/servers"

echo "MCP directory: $MCP_DIR"
echo "Servers directory: $SERVERS_DIR"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Clean up old dangling images
echo "🧹 Cleaning up old dangling images..."
DANGLING_COUNT=$(docker images -f "dangling=true" -q | wc -l)
if [ "$DANGLING_COUNT" -gt 0 ]; then
    docker image prune -f --filter "dangling=true"
    echo "✅ Removed $DANGLING_COUNT dangling image(s)"
else
    echo "ℹ️  No dangling images to remove"
fi
echo ""

echo "Starting Docker builds..."
echo ""

# Build GitHub MCP Server
if [ -d "$SERVERS_DIR/github" ]; then
    echo "🔨 Building GitHub MCP Server..."
    docker build -t mcp-server-github:latest "$SERVERS_DIR/github"
    echo "✅ GitHub MCP Server built successfully"
    echo ""
else
    echo "⚠️  GitHub server not found at $SERVERS_DIR/github"
    echo "   Run: bash scripts/setup-servers.sh"
    echo ""
fi

# Build Playwright MCP Server
if [ -d "$SERVERS_DIR/playwright" ]; then
    echo "🔨 Building Playwright MCP Server..."
    docker build -t mcp-server-playwright:latest "$SERVERS_DIR/playwright"
    echo "✅ Playwright MCP Server built successfully"
    echo ""
else
    echo "⚠️  Playwright server not found at $SERVERS_DIR/playwright"
    echo "   Run: bash scripts/setup-servers.sh"
    echo ""
fi

# Build Docker MCP Gateway
if [ -d "$SERVERS_DIR/docker-gateway" ]; then
    echo "🔨 Building Docker MCP Gateway..."
    docker build -t mcp-gateway-custom:latest "$SERVERS_DIR/docker-gateway"
    echo "✅ Docker MCP Gateway built successfully"
    echo ""
else
    echo "⚠️  Docker Gateway not found at $SERVERS_DIR/docker-gateway"
    echo "   Run: bash scripts/setup-servers.sh"
    echo ""
fi

echo "======================================"
echo "✅ Build complete!"
echo "======================================"
echo ""
echo "Verify images were built:"
echo "docker images | grep mcp"
echo ""
echo "Next steps:"
echo "1. Start the gateway:"
echo "   bash scripts/up.sh"
echo ""
echo "2. Verify it's running:"
echo "   curl http://localhost:7350/sse"
echo ""