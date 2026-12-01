@echo off
netsh advfirewall firewall delete rule name="Safra API 8000" >nul 2>&1
netsh advfirewall firewall add rule name="Safra API 8000" dir=in action=allow protocol=TCP localport=8000 profile=any
echo Porta 8000 liberada.
pause
