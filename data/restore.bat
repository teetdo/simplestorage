@echo off
REM =============================================
REM SimpleStorage - Database Restore Script
REM Restores a .sql dump from ./data/ folder
REM Usage: restore.bat simple_storage_20260412-143100.sql
REM =============================================

SET MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin
SET BACKUP_DIR=D:\Programs\SimpleStorage\data
SET DB_NAME=simple_storage
SET DB_USER=root
SET DB_PASS=theplain

IF "%1"=="" (
    echo Usage: restore.bat [filename.sql]
    echo Available backups:
    dir /B "%BACKUP_DIR%\*.sql"
    exit /b 1
)

SET INFILE=%BACKUP_DIR%\%1

IF NOT EXIST "%INFILE%" (
    echo [ERROR] File not found: %INFILE%
    exit /b 1
)

echo [%DATE% %TIME%] Restoring '%DB_NAME%' from: %INFILE%
echo WARNING: This will overwrite the current database!
pause

"%MYSQL_BIN%\mysql.exe" -u %DB_USER% -p%DB_PASS% %DB_NAME% < "%INFILE%"

IF %ERRORLEVEL% EQU 0 (
    echo [SUCCESS] Database restored from: %INFILE%
) ELSE (
    echo [FAILED] Restore failed with error code %ERRORLEVEL%
)
