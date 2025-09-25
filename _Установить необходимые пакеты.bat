@echo off
setlocal enabledelayedexpansion

:again

set SCRIPT_DIR=%~dp0
set INSTALL_DIR=%~dp0\python
set INSTALL_DIR_NEW=%INSTALL_DIR%_new
set LOCAL_PYTHON=%INSTALL_DIR%\python.exe
set LOCAL_PYTHON_NEW=%INSTALL_DIR_NEW%\python.exe

set PYTHON_VERSION=3.12.1
set PYTHON_INSTALLER=python-%PYTHON_VERSION%-amd64.exe
set PYTHON_URL=https://www.python.org/ftp/python/%PYTHON_VERSION%/%PYTHON_INSTALLER%
set PYTHON_ARCH=amd64
set PTH_FILE_NEW=%INSTALL_DIR_NEW%\python312._pth
set PTH_FILE_NEW_TMP=%PTH_FILE_NEW%.tmp

REM Формируем URL для скачивания
set FTP_URL_ZIP=https://www.python.org/ftp/python/%PYTHON_VERSION%/python-%PYTHON_VERSION%-embed-%PYTHON_ARCH%.zip

echo Выберите способ установки:
echo [1] Установить глобально
echo [2] Установить локально в папку скрипта
echo [3] Загрузить зависимости
set /p CHOICE="Введите 1, 2, 3: "

if "%CHOICE%"=="1" (
	REM ===== Проверка системного Python перед глобальной установкой =====
    python --version >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo Системный Python уже существует.
        :ask_global
        set /p ANSWER="Переустановить? (y/n): "
        set ANSWER=%ANSWER: =%
		if /i "%ANSWER%"=="y" (
		    echo Продолжаем
			goto :do_install
		) else if /i "%ANSWER%"=="n" (
    		set PYTHON_CMD=python
		    goto :pip_install
		) else (
	    	echo Неверный ввод.
	    	goto ask_global
		)
	)
) else if "%CHOICE%"=="2" (
	REM ===== Проверка локального Python перед локальной установкой =====
    if exist "%LOCAL_PYTHON%" (
        echo Локальный Python уже существует.
        :ask_local
        set /p ANSWER="Продолжить? (y/n): "
        set ANSWER=%ANSWER: =%
		set ANSWER=%ANSWER:"=%
		set ANSWER=%ANSWER:~0,1%
		if /i "%ANSWER%"=="y" (
			if exist "%INSTALL_DIR_NEW%" (
				rmdir /s /q "%INSTALL_DIR_NEW%"
			)
		) else if /i "%ANSWER%"=="n" (
    		echo Отмена.
    		exit /b
		) else (
	    	echo Неверный ввод.
	    	goto ask_local
		)
    )
 ) else if "%CHOICE%"=="3" (
 	goto :pip_install
 ) else (
 	echo Неверный выбор.
        pause
        exit /b
 )

:do_install

if "%CHOICE%"=="1" (
	echo Скачивание Python...
	call :httpget "%PYTHON_URL%" "%TEMP%\%PYTHON_INSTALLER%"
	if errorlevel 1 (
	    call :error_dialog "Ошибка при загрузке файла."
	    set INSTALL_EXITCODE=2
	)
    echo Установка Python глобально...
    start /wait "" "%TEMP%\%PYTHON_INSTALLER%" InstallAllUsers=1 PrependPath=1 Include_test=0
    set INSTALL_EXITCODE=%ERRORLEVEL%
) else if "%CHOICE%"=="2" (
	echo %FTP_URL_ZIP%
	call :httpget "%FTP_URL_ZIP%" "%SCRIPT_DIR%\python.zip"
	if errorlevel 1 (
	    call :error_dialog "Ошибка при загрузке файла."
	    set INSTALL_EXITCODE=2
	)
    echo Установка Python локально...
    if exist "%SCRIPT_DIR%\python.zip" (
	    echo Скачивание завершено успешно.
	    REM Распаковываем архив
	    if %ERRORLEVEL% NEQ 0 (
    		echo Extraction failed.
    		exit /b 1
		)
	    call :extract_zip "%SCRIPT_DIR%\python.zip" "%INSTALL_DIR_NEW%"
	    REM Удаляем архив
	    del "%SCRIPT_DIR%\python.zip"
	    echo Установка завершена.
	) else (
	    echo Ошибка при скачивании Python.
	    pause
	    exit /b
	)
    set INSTALL_EXITCODE=%ERRORLEVEL%
) else if "%CHOICE%"=="3" (
 	REM Просто переходим к установке зависимостей
) else (
    echo Неверный выбор.
    pause
    exit /b
)

REM ===== Проверка результата установки =====
if not "%INSTALL_EXITCODE%"=="0" (
	if not "%INSTALL_EXITCODE%"=="1" (
		if not "%INSTALL_EXITCODE%"=="9009" (
			echo Ошибка установки Python. Код выхода: %INSTALL_EXITCODE%
			pause
			exit /b %INSTALL_EXITCODE%
		)
	)
)

if "%CHOICE%"=="1" (
	set PYTHON_CMD=python
) else if "%CHOICE%"=="2" (
	set PYTHONUSERBASE=%CD%\%LOCAL_PYTHON_NEW%
	set PYTHON_CMD=%LOCAL_PYTHON_NEW%
	echo Установка PIP...
	call :httpget "https://bootstrap.pypa.io/get-pip.py" "get-pip.py"
	if errorlevel 1 (
	    call :error_dialog "Ошибка при загрузке файла."
	    set INSTALL_EXITCODE=2
	)
	if exist "%~dp0get-pip.py" (
	    "%LOCAL_PYTHON_NEW%" %~dp0get-pip.py
	) else (
	    echo Ошибка при скачивании PIP.
	    pause
	    exit /b
	)
	if %errorlevel% neq 0 (
		echo Ошибка установки PIP!
    	pause
    	exit /b 1
    ) else (
    	del get-pip.py

		if not exist "%PTH_FILE_NEW%" (
		    echo Файл %PTH_FILE_NEW% не найден!
		    exit /b 1
		)

		del "%PTH_FILE_NEW_TMP%" 2>nul

		for /f "usebackq delims=" %%A in ("%PTH_FILE_NEW%") do (
		    set "line=%%A"
		    if "!line!"=="#import site" (
        		echo import site>>"%PTH_FILE_NEW_TMP%"
    		) else (
       			echo !line!>>"%PTH_FILE_NEW_TMP%"
    		)
		)

		move /y "%PTH_FILE_NEW_TMP%" "%PTH_FILE_NEW%" >nul
    )
)

:pip_install

if "%CHOICE%"=="3" (
	if exist "%LOCAL_PYTHON%" (
    	set PYTHONUSERBASE=%CD%\%LOCAL_PYTHON_NEW%
		set PYTHON_CMD=%LOCAL_PYTHON_NEW%
		goto :pip_do_install
	)
	python --version >nul 2>&1
	if %errorlevel%==0 (
	    set PYTHON_CMD=python
	    goto :pip_do_install
	)
	msg %username% "Не найдено установленой версии python. Используйте опции [1] или [2] для установки."
	goto :again
)

:pip_do_install

echo Установка зависимостей...
set REQUIREMENTS=%~dp0requirements.txt

%PYTHON_CMD% -m pip install  --no-user --upgrade --no-warn-script-location pip
%PYTHON_CMD% -m pip install  --no-user --no-warn-script-location -r "%REQUIREMENTS%"

if %errorlevel% neq 0 (
    echo Ошибка установки зависимостей!
    pause
    exit /b 1
)

echo %PYTHON_CMD%

if "%CHOICE%" == "2" (
	if exist "%INSTALL_DIR%" (
		rmdir /s /q "%INSTALL_DIR%"
	)

	ren "%INSTALL_DIR_NEW%" "python"
)

echo Зависимости успешно установлены.
pause
exit /b 0

:: ===== Функция загрузки файла =====
:httpget
setlocal
set "URL=%~1"
set "TARGET=%~2"

if "%URL%"=="" (
    exit /b 1
)
if "%TARGET%"=="" (
    exit /b 1
)

echo [*] Скачивание %URL% в %TARGET%...

:: curl
where curl >nul 2>&1
if %errorlevel%==0 (
    curl -L "%URL%" -o "%TARGET%"
    exit /b %errorlevel%
)

:: PowerShell
where powershell >nul 2>&1
if %errorlevel%==0 (
    powershell -Command "try { Invoke-WebRequest -Uri '%URL%' -OutFile '%TARGET%' -UseBasicParsing } catch { exit 1 }"
    exit /b %errorlevel%
)

:: certutil
where certutil >nul 2>&1
if %errorlevel%==0 (
    certutil -urlcache -split -f "%URL%" "%TARGET%"
    exit /b %errorlevel%
)

:: bitsadmin
where bitsadmin >nul 2>&1
if %errorlevel%==0 (
    bitsadmin /transfer myDownloadJob /download /priority normal "%URL%" "%TARGET%"
    exit /b %errorlevel%
)

:: Если ни одного загрузчика нет — выдаём диалог об ошибке
exit /b 1

:: ===== Функция показа диалога =====
:error_dialog
setlocal
set "MSG=%~1"
where msg.exe >nul 2>&1
if %errorlevel%==0 (
    msg * "%MSG%"
) else (
    echo ERROR: %MSG%
)
exit /b 1

:extract_zip
:: Параметры:
:: %1 - путь к zip файлу
:: %2 - папка назначения

set "ZIP_FILE=%~1"
set "DEST_DIR=%~2"

:: Проверка, что tar существует
where tar >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Error: tar not found. Cannot extract zip.
    exit /b 1
)

:: Проверка, что zip файл существует
if not exist "%ZIP_FILE%" (
    echo Error: zip file "%ZIP_FILE%" not found.
    exit /b 1
)

:: Проверка, что папка назначения существует
if not exist "%DEST_DIR%" mkdir "%DEST_DIR%"

:: Распаковка
tar -xf "%ZIP_FILE%" -C "%DEST_DIR%"
if %ERRORLEVEL% NEQ 0 (
    echo Error: failed to extract "%ZIP_FILE%".
    exit /b 1
)

echo Extraction complete: "%ZIP_FILE%" -> "%DEST_DIR%"
exit /b 0