@echo off

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set "DT=%%I"
set "DATEPART=%DT:~0,4%%DT:~4,2%%DT:~6,2%%DT:~8,2%%DT:~10,2%%DT:~12,2%"

set "DB_PATH=ITIMUS_%DATEPART%.fdb"

echo CREATE DATABASE '%DB_PATH%' DEFAULT CHARACTER SET WIN1251; | isql -user sysdba -password masterkey -charset WIN1251

isql -user sysdba -password masterkey -charset UTF-8 "%DB_PATH%" < migr_0001.sql > %DB_PATH%_migr.log

pause
