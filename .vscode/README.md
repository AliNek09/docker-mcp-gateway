# VS Code Copilot Integration Notes

Purpose: Point GitHub Copilot in VS Code to the local MCP Gateway so Copilot can use your MCP servers.

Gateway endpoint: ws://localhost:7350 (change if you modify docker-compose.yml)

Suggested workspace setting (add to .vscode/settings.json in your project):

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

Tips
- Ensure the MCP stack is running before testing (gateway + servers)
- Check VS Code Output: “GitHub Copilot” channel for MCP connection diagnostics
- Keep secrets in server .env files, not here

References
- VS Code MCP servers: https://code.visualstudio.com/docs/copilot/customization/mcp-servers
- MCP Gateway: https://github.com/docker/mcp-gateway
