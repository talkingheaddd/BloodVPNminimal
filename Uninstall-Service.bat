@echo off
setlocal
"%SystemRoot%\System32\chcp.com" 65001 >nul
cd /d "%~dp0"

"%SystemRoot%\System32\net.exe" session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator rights to remove BloodVPN Service...
    set "BV_SELF=%~f0"
    "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "Start-Process -FilePath $env:BV_SELF -Verb RunAs"
    exit /b
)

echo Stopping and removing BloodVPN Windows Service...
"%~dp0bloodvpn.exe" service uninstall
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Subnet" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Block-WinSys-UDP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-TCP" >nul 2>&1
"%SystemRoot%\System32\netsh.exe" advfirewall firewall delete rule name="BloodVPN-Minecraft-UDP" >nul 2>&1
echo.
echo BloodVPN service and firewall rules removed.
pause
