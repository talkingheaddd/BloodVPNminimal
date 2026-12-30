@echo off
setlocal
"%SystemRoot%\System32\chcp.com" 65001 >nul
cd /d "%~dp0"

:: Fast path (ZERO UAC, ZERO console!): if the BloodVPN Windows Service is running, just open the WebUI!
"%SystemRoot%\System32\sc.exe" query BloodVPN 2>nul | "%SystemRoot%\System32\findstr.exe" /I "RUNNING" >nul
if %errorlevel% equ 0 (
    "%SystemRoot%\explorer.exe" "http://127.0.0.1:41642"
    exit /b 0
)

:: Portable admin fallback with safe environment-variable UAC elevation.
"%SystemRoot%\System32\net.exe" session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator rights for BloodVPN v0.3.0...
    echo Tip: run Install-Service.bat ONCE to never see UAC again!
    set "BV_SELF=%~f0"
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "Start-Process -FilePath $env:BV_SELF -Verb RunAs"
    exit /b
)

:: Stop any stale portable process so port 41642 is free.
"%SystemRoot%\System32\taskkill.exe" /F /IM bloodvpn.exe >nul 2>&1
"%SystemRoot%\System32\taskkill.exe" /F /IM bloodvpn.old.exe >nul 2>&1
"%SystemRoot%\System32\timeout.exe" /t 1 /nobreak >nul

:: Configure Windows Firewall defense-in-depth on 10.66.0.0/16 (block SMB/RDP/RPC/WinRM, allow Minecraft).
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Subnet" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-UDP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-UDP" >nul 2>&1

"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN" dir=in action=allow program="%~dp0bloodvpn.exe" protocol=UDP profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Block-WinSys-TCP" dir=in action=block protocol=TCP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=135,139,445,3389,5985,5986,5357,5040 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Block-WinSys-UDP" dir=in action=block protocol=UDP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=135,137,138,445,1900,3389,3702,5353,5355 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Minecraft-TCP" dir=in action=allow protocol=TCP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=25565 profile=any enable=yes >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall add rule name="BloodVPN-Minecraft-UDP" dir=in action=allow protocol=UDP localip=10.66.0.0/16 remoteip=10.66.0.0/16 localport=4445,19132,25565 profile=any enable=yes >nul 2>&1

echo =========================================================
echo   BloodVPN v0.3.0 - Native Mesh & LAN VPN (Portable)
echo   Tip: run Install-Service.bat once for zero-UAC startup!
echo =========================================================
echo.
echo Opening BloodVPN at http://127.0.0.1:41642 ...
echo Keep this window open while playing.
echo.

"%SystemRoot%\explorer.exe" "http://127.0.0.1:41642"
"%~dp0bloodvpn.exe" ui --ui-port 41642
pause
