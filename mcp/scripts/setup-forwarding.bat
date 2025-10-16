@echo off
echo Setting up port forwarding for MCP Gateway...
echo This requires Administrator privileges.
echo.

powershell -Command "Start-Process powershell -ArgumentList '-ExecutionPolicy Bypass -Command \"$wslIp = bash.exe -c ''''hostname -I | awk ''''{print $1}'''''''''; netsh interface portproxy delete v4tov4 listenport=7350 listenaddress=0.0.0.0 2>$null; netsh interface portproxy add v4tov4 listenport=7350 listenaddress=0.0.0.0 connectport=7350 connectaddress=$wslIp; Write-Host ''''Port forwarding set up: Windows localhost:7350 -> WSL 2'''' $wslIp'''':7350''''\"' -Verb RunAs"

timeout /t 3
echo.
echo Port forwarding should be configured now.
echo Test it by running: curl http://localhost:7350/sse
pause
