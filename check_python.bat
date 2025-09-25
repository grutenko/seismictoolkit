@echo off
:: Проверка локального или системного Python с диалогом без PowerShell

setlocal

set "LOCAL_PYTHON=%~dp0python\python.exe"

if exist "%LOCAL_PYTHON%" (
    endlocal & set "PYTHON_PATH=%LOCAL_PYTHON%" & goto :eof
)

python --version >nul 2>&1
if %errorlevel%==0 (
    endlocal & set "PYTHON_PATH=python" & goto :eof
)

:: Ни локального, ни системного Python нет — графический диалог через mshta
msg %username% "Python не найден! Пожалуйста, установите Python используя 'Установить необходимые пакеты.bat'"
endlocal & set "PYTHON_PATH=" & exit /b 1

goto :eof