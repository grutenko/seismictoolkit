@echo off
setlocal

set SCRIPT_DIR=%~dp0
call check_python.bat
if "%PYTHON_PATH%"=="" exit /b 1
echo %PYTHON_PATH%
"%PYTHON_PATH%" "%SCRIPT_DIR%run.py" --tool=filter_db_asksm %*

endlocal