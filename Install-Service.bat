@echo off
setlocal
"%SystemRoot%\System32\chcp.com" 65001 >nul
cd /d "%~dp0"

:: One-time UAC elevation to install the BloodVPN Windows Service (staged under %ProgramFiles%\BloodVPN).
"%SystemRoot%\System32\net.exe" session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting one-time Administrator rights to install BloodVPN Service...
    set "BV_SELF=%~f0"
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "Start-Process -FilePath $env:BV_SELF -Verb RunAs"
    exit /b
)

:: Stop any old portable process holding port 41642.
"%SystemRoot%\System32\taskkill.exe" /F /IM bloodvpn.exe >nul 2>&1
"%SystemRoot%\System32\timeout.exe" /t 1 /nobreak >nul

:: Configure Windows Firewall with defense-in-depth (block Windows lateral-movement ports on 10.66.0.0/16).
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Subnet" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-UDP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-UDP" >nul 2>&1

"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN" dir=in action=allow program="%ProgramFiles%\BloodVPN\bloodvpn.exe" protocol=UDP profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Block-WinSys-TCP" dir=in action=block protocol=TCP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=135,139,445,3389,5985,5986,5357,5040 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Block-WinSys-UDP" dir=in action=block protocol=UDP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=135,137,138,445,1900,3389,3702,5353,5355 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Minecraft-TCP" dir=in action=allow protocol=TCP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=25565 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Minecraft-UDP" dir=in action=allow protocol=UDP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=4445,19132,25565 profile=any enable=yes >nul 2>&1

echo Installing BloodVPN v0.3.0 background Windows Service (hardened Program Files staging)...
"%~dp0bloodvpn.exe" service install --ui-port 41642
if %errorlevel% neq 0 (
    echo.
    echo Failed to install service. See error above.
    pause
    exit /b 1
)

echo.
echo Done! Opening http://127.0.0.1:41642 ...
echo From now on, Start-BloodVPN.bat opens instantly with ZERO UAC!
"%SystemRoot%\System32\timeout.exe" /t 1 /nobreak >nul
"%SystemRoot%\explorer.exe" "http://127.0.0.1:41642"
pause
