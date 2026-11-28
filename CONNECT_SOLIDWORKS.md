# Connect SolidWorks to Hermes

SolidPilot (the SolidWorks MCP server) is already installed at `C:\SolidPilot`.

1. Open SolidWorks.
2. In PowerShell, connect it to Hermes:
   ```powershell
   hermes mcp add solidpilot --command python --args C:\SolidPilot\adapters\claude\server.py
   ```
3. Test the connection:
   ```powershell
   hermes mcp test solidpilot
   ```
   You should see a list of SolidPilot tools.
4. Start Hermes from the workshop folder:
   ```powershell
   cd C:\SW
   hermes
   ```
5. Ask: *"What SolidPilot tools do you have? Then make sure SolidWorks is ready."*
