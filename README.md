# MCP Collection

A centralized, self-hosted Model Context Protocol (MCP) infrastructure running in **WSL 2 native Docker**, providing seamless integration between GitHub Copilot (VS Code and CLI) and powerful MCP servers built from source.

![Architecture](docs/architecture.png)

## 🎯 Overview

**MCP Collection** is a complete, production-ready MCP stack that allows you to:

- ✅ Run an **MCP Gateway** that orchestrates multiple MCP servers
- ✅ Build MCP servers **from source** as Docker containers
- ✅ Connect **VS Code GitHub Copilot** to access 46+ GitHub tools
- ✅ Connect **GitHub Copilot CLI** for AI-powered command-line assistance
- ✅ Use **WSL 2 native Docker** (no Windows Docker Desktop needed)
- ✅ Manage all infrastructure with simple scripts

## 📋 What You Get

### MCP Servers (Currently Included)

| Server | Tools | Status | Purpose |
|--------|-------|--------|---------|
| **GitHub** | 46 tools | ✅ Running | Repository management, issues, PRs, code search |
| **Playwright** | - | 🔧 Coming Soon | Browser automation and testing |
| **Desktop Commander** | - | 🔧 Coming Soon | File operations and system commands |

### AI Clients Supported

| Client | Status | Setup |
|--------|--------|-------|
| **VS Code GitHub Copilot** | ✅ Working | See [VS Code Setup](#-vs-code-setup) |
| **GitHub Copilot CLI** | 🔧 In Progress | See [Copilot CLI Setup](#-copilot-cli-setup) |
| **Claude Desktop** | 📋 Planned | Coming soon |
| **Other MCP Clients** | 📋 Planned | Generic SSE endpoint available |

## 🚀 Quick Start

### Prerequisites

- **Windows 11/10** with WSL 2 enabled
- **WSL 2 Ubuntu 22.04+** installed
- **Docker** installed in WSL 2 (native Linux Docker, NOT Docker Desktop)
- **VS Code** (for GitHub Copilot integration)
- **GitHub Personal Access Token** (see [Get Your Token](#-get-your-github-token))

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/yourusername/mcp-collection.git
cd mcp-collection
```

### 2️⃣ Set Up Your GitHub Token

Create or update the `.env` file in the project root:

```bash
# Copy the example
cp .env.example .env

# Edit with your GitHub token
nano .env
```

Add your GitHub Personal Access Token:

```env
GITHUB_PERSONAL_ACCESS_TOKEN=ghp_your_token_here
```

**Get your token:**
1. Go to https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Select these scopes:
   - ✅ `repo` (Full control of private repositories)
   - ✅ `read:user` (Read user profile data)
   - ✅ `read:org` (Read org and team membership)
   - ✅ `gist` (Create gists)
4. Copy the token to your `.env` file

⚠️ **IMPORTANT:** Never commit `.env` to version control!

### 3️⃣ Start the MCP Gateway

```bash
cd mcp
bash scripts/up.sh
```

This will:
- Build the custom MCP Gateway from source
- Launch the GitHub MCP Server with 46 tools
- Start the SSE endpoint on `http://localhost:7350/sse`

Verify it's running:

```bash
docker ps | grep mcp-gateway
curl http://localhost:7350/sse
```

Expected output:
```
event: endpoint
data: /sse?sessionid=...
```

### 4️⃣ Connect Your AI Client

**Choose your client:**

- **[VS Code GitHub Copilot](#-vs-code-setup)** - Full IDE integration
- **[GitHub Copilot CLI](#-copilot-cli-setup)** - Command-line AI assistance

## 📦 Installation & Setup

### Clone the Repository

```bash
git clone https://github.com/yourusername/mcp-collection.git
cd mcp-collection
```

### Pull MCP Server Source Code

Since MCP servers are not included in the repo (to avoid conflicts with upstream updates), you need to clone them:

```bash
cd mcp/servers

# Clone GitHub MCP Server
git clone https://github.com/modelcontextprotocol/servers.git github-temp
mv github-temp/src/github ./github
rm -rf github-temp

# Clone Playwright MCP Server
git clone https://github.com/microsoft/playwright-mcp.git playwright

# Clone Docker MCP Gateway
git clone https://github.com/docker/mcp-gateway.git docker-gateway

cd ../..
```

Or use the provided setup script:

```bash
bash mcp/scripts/setup-servers.sh
```

**Why are servers not in the repo?**
- ✅ Keeps your repo size small (~10MB instead of ~500MB)
- ✅ Allows you to pull upstream updates from original repos
- ✅ Prevents Git conflicts with server updates
- ✅ Each server can be updated independently

### Build Docker Images

```bash
cd mcp

# Build all server images
bash scripts/build-servers.sh

# Or build individually
docker build -t mcp-server-github:latest ./servers/github
docker build -t mcp-server-playwright:latest ./servers/playwright
docker build -t mcp-gateway-custom:latest ./servers/docker-gateway
```

## 🔧 VS Code Setup

### Step 1: Configure VS Code

The project already includes `.vscode/settings.json` with MCP Gateway configuration.

If you're opening a different project, add this to VS Code User Settings:

**Press `Ctrl+Shift+P` → "Preferences: Open User Settings (JSON)"**

Add or update:

```json
{
  "mcp": {
    "servers": {
      "mcp-gateway": {
        "type": "sse",
        "url": "http://localhost:7350/sse",
        "timeout": 600000
      }
    }
  }
}
```

### Step 2: Reload VS Code

```
Ctrl+Shift+P → Developer: Reload Window
```

### Step 3: Use GitHub Tools in Copilot Chat

Press `Ctrl+Alt+I` to open GitHub Copilot Chat and try

```

### Available GitHub Tools

#### Repository Management
- `list_repositories` - List your GitHub repositories
- `create_repository` - Create a new repository
- `get_repository` - Get repository details
- `fork_repository` - Fork a repository
- `search_repositories` - Search across GitHub

#### Issues
- `create_issue` - Create new issues
- `list_issues` - List issues in repositories
- `update_issue` - Update issue status, labels, etc.
- `add_issue_comment` - Comment on issues
- `search_issues` - Search issues

#### Pull Requests
- `create_pull_request` - Create new PRs
- `list_pull_requests` - List PRs
- `merge_pull_request` - Merge PRs
- `review_pull_request` - Review and comment on PRs
- `update_pull_request` - Update PR details

#### Code Operations
- `search_code` - Search code across repositories
- `get_file_contents` - Read file contents
- `push_files` - Push file changes

#### User & Organization
- `get_me` - Get your GitHub profile
- `get_authenticated_user` - Get authentication details
- `search_users` - Search GitHub users
- And 20+ more tools!

## 🛠️ Copilot CLI Setup

### Step 1: Install GitHub CLI (if not installed)

```bash
# WSL 2 Ubuntu
sudo apt update
sudo apt install gh -y

# Authenticate
gh auth login
```

### Step 2: Verify Copilot CLI

```bash
copilot --version
```

### Step 3: Configure MCP Gateway

Copilot CLI currently requires local MCP servers. You have two options:


**Option B: Use direct GitHub API** (without MCP)

For now, use GitHub CLI directly:

```bash
# List your repositories
gh repo list

# Search for repositories
gh repo search "machine learning"

# Create an issue
gh issue create --repo owner/repo --title "Bug fix" --body "Description"
```

## 🐳 Managing the Gateway

### Start the Gateway

```bash
cd mcp
bash scripts/up.sh
```

### Stop the Gateway

```bash
cd mcp
bash scripts/down.sh
```

### Check Gateway Status

```bash
cd mcp
bash scripts/status.sh
```

### View Gateway Logs

```bash
docker logs -f mcp-gateway
```

### Restart the Gateway

```bash
cd mcp
bash scripts/down.sh && bash scripts/up.sh
```

## 🔌 Architecture

```
┌─────────────────────────────────────────┐
│         Windows (Client Layer)          │
├─────────────────────────────────────────┤
│  VS Code Copilot / Copilot CLI          │
│      (localhost:7350/sse via             │
│       WSL 2 port forwarding)            │
└─────────────────┬───────────────────────┘
                  │ HTTP SSE
┌─────────────────▼───────────────────────┐
│    WSL 2 (Gateway & Server Layer)       │
├─────────────────────────────────────────┤
│  ┌─────────────────────────────────┐    │
│  │    MCP Gateway (Docker)         │    │
│  │  Port 7350/sse                  │    │
│  └──────────┬──────────────────────┘    │
│             │ stdio
│  ┌──────────▼──────────────────────┐    │
│  │  GitHub MCP Server (Docker)     │    │
│  │  46 tools, 2 prompts, 5 resources  │
│  └──────────┬──────────────────────┘    │
│             │ HTTPS
└─────────────▼───────────────────────────┘
              │
         GitHub.com API
```

## 🔐 Security & Token Management

### Token Storage

- **Workspace**: Stored in `/mnt/d/Projects/MCP Collection/.env`
- **Container**: Mounted as Docker secret to gateway
- **Transmission**: HTTPS to GitHub API only

### Best Practices

✅ **DO:**
- Store token in `.env` (already gitignored)
- Rotate tokens regularly
- Use minimal required scopes
- Keep token secure and private

❌ **DON'T:**
- Commit `.env` to version control
- Share your token
- Use personal account tokens for production
- Store tokens in plain text elsewhere

## 🐛 Troubleshooting

### Gateway Won't Start

```bash
# Check logs
docker logs mcp-gateway

# Restart
cd mcp
bash scripts/down.sh
bash scripts/up.sh
```

### "Connection Refused" on localhost:7350

```bash
# Check if gateway is running
docker ps | grep mcp-gateway

# Test connection
curl http://localhost:7350/sse
```

### "401 Bad Credentials" (GitHub Token Error)

1. Verify token in `.env` file:
   ```bash
   grep GITHUB_PERSONAL_ACCESS_TOKEN .env
   ```

2. Generate new token at https://github.com/settings/tokens

3. Update `.env` and restart gateway:
   ```bash
   cd mcp && bash scripts/down.sh && bash scripts/up.sh
   ```

### VS Code Copilot Not Finding MCP Server

1. Reload VS Code: `Ctrl+Shift+P` → "Developer: Reload Window"
2. Check settings JSON has correct URL: `http://localhost:7350/sse`
3. Verify gateway is running: `docker ps | grep mcp-gateway`

### Port 7350 Already in Use

```bash
# Find what's using port 7350
lsof -i :7350

# Or change port in docker-compose.yml and gateway.yaml
```

## 📚 Project Structure

```
mcp-collection/
├── README.md                 # This file
├── .env                      # Your GitHub token (gitignored)
├── .env.example              # Token template
├── project_vision.json       # Project architecture & goals
├── TECH.md                   # Technical details
├── mcp/
│   ├── docker-compose.yml    # Gateway orchestration
│   ├── gateway/
│   │   ├── config/
│   │   │   └── gateway.yaml  # MCP server catalog
│   │   └── README.md
│   ├── servers/
│   │   ├── docker-gateway/   # MCP Gateway source (Docker)
│   │   ├── github/           # GitHub MCP Server source
│   │   └── playwright/       # Playwright MCP Server (coming)
│   ├── scripts/
│   │   ├── up.sh            # Start gateway
│   │   ├── down.sh          # Stop gateway
│   │   ├── status.sh        # Check status
│   │   └── setup-forwarding.bat  # Windows port forwarding
│   └── clients/
│       ├── vscode/
│       │   └── README.md     # VS Code setup guide
│       └── copilot-cli/
│           └── README.md     # Copilot CLI setup guide
└── docs/
    ├── architecture.md
    ├── setup.md
    └── troubleshooting.md
```

## 🎓 Learning Resources

- **[MCP Specification](https://modelcontextprotocol.io/)** - Official MCP docs
- **[Docker MCP Gateway](https://github.com/docker/mcp-gateway)** - Gateway source
- **[GitHub MCP Server](https://github.com/modelcontextprotocol/servers/tree/main/src/github)** - GitHub integration
- **[VS Code MCP Support](https://code.visualstudio.com/docs/copilot/mcp)** - VS Code integration
- **[GitHub Copilot CLI](https://github.com/features/copilot/cli)** - CLI documentation

## 🤝 Contributing

We welcome contributions! Here's how to get involved:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** changes (`git commit -m 'Add amazing feature'`)
4. **Push** to branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

- 📖 **Documentation**: See `/docs` folder
- 🐛 **Issues**: Open an issue on GitHub
- 💬 **Discussions**: Use GitHub Discussions
- 📧 **Email**: [your-email@example.com]

## 🗺️ Roadmap

- [ ] ✅ GitHub MCP Server (Done!)
- [ ] ✅ MCP Gateway setup (Done!)
- [ ] ✅ VS Code integration (Done!)
- [ ] 🔄 Copilot CLI HTTP support
- [ ] 🔧 Playwright MCP Server
- [ ] 🔧 Desktop Commander MCP Server
- [ ] 📋 Claude Desktop integration
- [ ] 📋 Multiple MCP Gateway instances
- [ ] 📋 Custom MCP server templates
- [ ] 📋 Web dashboard for management

## ⭐ Acknowledgments

- [Docker](https://www.docker.com/) - Container orchestration
- [Model Context Protocol](https://modelcontextprotocol.io/) - MCP specification
- [GitHub](https://github.com) - API and tools
- [MCP GitHub Server](https://github.com/modelcontextprotocol/servers) - GitHub integration

---

**Made with ❤️ for the MCP community**

Last Updated: October 16, 2025