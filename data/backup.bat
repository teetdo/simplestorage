@echo off
REM =============================================
REM SimpleStorage - Database Backup Script
REM Exports MySQL 'simple_storage' database to
REM the local ./data/ folder as a timestamped SQL
REM =============================================

SET MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin
SET BACKUP_DIR=D:\Programs\SimpleStorage\data
SET DB_NAME=simple_storage
SET DB_USER=root
SET DB_PASS=theplain

FOR /f "tokens=2 delims==" %%I IN ('wmic os get localdatetime /value') DO SET DT=%%I
SET TIMESTAMP=%DT:~0,8%-%DT:~8,6%

SET OUTFILE=%BACKUP_DIR%\%DB_NAME%_%TIMESTAMP%.sql

echo [%DATE% %TIME%] Starting backup of '%DB_NAME%' to: %OUTFILE%

"%MYSQL_BIN%\mysqldump.exe" -u %DB_USER% -p%DB_PASS% --single-transaction --routines --triggers %DB_NAME% > "%OUTFILE%"

IF %ERRORLEVEL% EQU 0 (
    echo [SUCCESS] Backup saved: %OUTFILE%
) ELSE (
    echo [FAILED] Backup failed with error code %ERRORLEVEL%
)
