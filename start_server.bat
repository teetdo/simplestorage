@echo off
TITLE SimpleStorage - Start Service (Port 5000)
COLOR 0A

echo ==========================================
echo     KHOI DONG HE THONG SIMPLE STORAGE
echo ==========================================
echo.

:: Khoi dong Java Backend kiem luon Frontend (port 5000)
echo [*] Dang khoi dong SimpleStorage Server (Port 5000)...

:: Chay Maven
start "SimpleStorage - Server" cmd /k "cd /d "%~dp0backend-java" && mvnw.cmd spring-boot:run"

echo Dang cho server khoi dong (15 giay)...
timeout /t 15 /nobreak > nul

:: Mo trinh duyet
echo Mo trinh duyet...
start "" https://localhost:5000/index.html

echo.
echo ==========================================
echo  He thong da san sang!
echo  Dia chi: http://localhost:5000
echo  LAN IP:  http://192.168.1.113:5000
echo  Tai khoan: iNeQaH / 134666
echo ==========================================
