@echo off
echo Starting SimpleStorage Local Test...
cd /d "%~dp0"

:: Create uploads folder if missing
if not exist "uploads" mkdir "uploads"

:: Open browser automatically
start http://localhost:8081

:: Start Spring Boot
..\backend-java\mvnw.cmd spring-boot:run
pause
