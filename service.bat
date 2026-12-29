@echo off
chcp 65001 > nul
title NoBan service v9.0
set "LOCAL_VERSION=9.0"
setlocal EnableDelayedExpansion

for /f %%a in ('echo prompt $E ^| cmd /q /k') do set "ESC=%%a"
set "C_ACCENT=%ESC%[38;2;255;107;91m"
set "C_TEXT=%ESC%[38;2;244;237;224m"
set "C_GREEN=%ESC%[38;2;168;255;106m"
set "C_YELLOW=%ESC%[38;2;255;233;106m"
set "C_GRAY=%ESC%[38;2;160;160;160m"
set "CL0=%ESC%[0m"

if "%~1"=="status_noban" ( call :test_service NoBan soft & call :tcp_enable & exit /b )
if "%~1"=="check_updates" (
    call :update_check_status
    if "!UpdateCheckStatus!"=="Включена" (
        if not "%~2"=="soft" ( start "" /b cmd /c ""%~dp0service.bat" check_updates soft" ) else ( call :service_check_updates soft )
    )
    exit /b
)
if "%~1"=="load_game_filter" ( call :game_switch_status & exit /b )

if "%1"=="admin" ( echo Старт с правами администратора ) else (
    echo Запрос на права администратора...
    powershell -Command "Start-Process 'cmd.exe' -ArgumentList '/c \"\"%~f0\" admin\"' -Verb RunAs"
    exit /b
)

:menu
cls
call :ipset_switch_status
call :game_switch_status
call :update_check_status
call :autostart_status

set "menu_choice=null"
echo.
echo %C_ACCENT%────────────────── %C_TEXT%NoBan v9.0 %C_ACCENT%──────────────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Проверить статус%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Выполнить диагностику%CL0%
echo   %C_ACCENT%[2] %C_TEXT%Проверка обновлений %C_ACCENT%[!UpdateCheckStatus!]%CL0%
echo   %C_ACCENT%[3] %C_TEXT%Переключить GameFilter %C_ACCENT%[!GameFilterStatus!]%CL0%
echo   %C_ACCENT%[4] %C_TEXT%Переключить IPset %C_ACCENT%[!IPsetStatus!]%CL0%
echo   %C_ACCENT%[5] %C_TEXT%Автозагрузка %C_ACCENT%[!AutostartStatus!]%CL0%
echo   %C_ACCENT%[6] %C_TEXT%Профессиональная разблокировка%CL0%
echo   %C_ACCENT%[7] %C_TEXT%Сбросить lists%CL0%
echo   %C_ACCENT%[8] %C_TEXT%Добавление доменов%CL0%
echo.
echo %C_ACCENT%────────────────── %C_TEXT%NoBan v9.0 %C_ACCENT%──────────────────►%CL0%
echo.
set /p menu_choice=%C_TEXT%Введите выбор [0-8]: %C_ACCENT%

if "%menu_choice%"=="0" goto service_status
if "%menu_choice%"=="1" goto service_diagnostics
if "%menu_choice%"=="2" goto update_menu
if "%menu_choice%"=="3" goto game_switch
if "%menu_choice%"=="4" goto ipset_switch_menu
if "%menu_choice%"=="5" goto autostart_menu
if "%menu_choice%"=="6" goto auto_hosts_unlock
if "%menu_choice%"=="7" goto reset_lists_menu
if "%menu_choice%"=="8" goto add_domains_menu
goto menu

:autostart_status
set "AutostartStatus=Не установлена"
sc query NoBan >nul 2>&1
if !errorlevel!==0 set "AutostartStatus=Установлена"
exit /b

:autostart_menu
cls
call :autostart_status
echo.
echo %C_ACCENT%───────── %C_TEXT%Автозагрузка %C_ACCENT%─────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Установить%CL0%
echo   %C_ACCENT%[2] %C_TEXT%Удалить%CL0%
echo.
echo %C_ACCENT%────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%Автозагрузка — установка или удаление службы NoBan%CL0%
echo  %C_GRAY%для автозапуска выбранного профиля при старте Windows.%CL0%
echo.
echo  %C_GRAY%Текущий статус: %C_TEXT%!AutostartStatus!%CL0%
echo.
set /p auto_choice=%C_TEXT%Введите выбор [0-2]: %C_ACCENT%
if "%auto_choice%"=="0" goto menu
if "%auto_choice%"=="1" goto service_install
if "%auto_choice%"=="2" goto service_remove
goto autostart_menu

:service_status
cls
sc query "NoBan" >nul 2>&1
if !errorlevel!==0 (
    for /f "tokens=2*" %%A in ('reg query "HKLM\System\CurrentControlSet\Services\NoBan" /v NoBan 2^>nul') do echo %C_TEXT%Service strategy installed from "%%B"%CL0%
)
call :test_service NoBan
call :test_service WinDivert
echo:
tasklist /FI "IMAGENAME eq NoBan.exe" | find /I "NoBan.exe" > nul
if !errorlevel!==0 (
    echo %C_GREEN%│ %C_TEXT%NoBan активен%CL0%
    echo.
) else (
    echo %C_ACCENT%│ %C_TEXT%NoBan не активен%CL0%
    echo.
)
pause
goto menu

:test_service
set "ServiceName=%~1"
set "ServiceStatus="
for /f "tokens=3 delims=: " %%A in ('sc query "%ServiceName%" ^| findstr /i "STATE"') do set "ServiceStatus=%%A"
set "ServiceStatus=%ServiceStatus: =%"
if "%ServiceStatus%"=="RUNNING" (
    if "%~2"=="soft" (
        echo %C_YELLOW%│ %C_TEXT%"%ServiceName%" уже запущен как служба.%CL0%
    ) else (
        echo %C_GREEN%│ %C_TEXT%"%ServiceName%" запущен.%CL0%
    )
) else if "%ServiceStatus%"=="STOP_PENDING" (
    call :PrintYellow "!ServiceName! останавливается..."
) else if not "%~2"=="soft" (
    echo %C_ACCENT%│ %C_TEXT%"%ServiceName%" не запущен.%CL0%
)
exit /b

:service_diagnostics
cls
sc query BFE | findstr /I "RUNNING" > nul
if !errorlevel!==0 ( call :PrintGreen "[+] BFE работает" ) else ( call :PrintRed "[-] BFE не запущен!" )

netsh interface tcp show global | findstr /i "timestamps" | findstr /i "enabled" > nul || netsh interface tcp set global timestamps=enabled > nul 2>&1

tasklist /FI "IMAGENAME eq AdguardSvc.exe" | find /I "AdguardSvc.exe" > nul
if !errorlevel!==0 ( call :PrintRed "[-] Adguard может ломать Discord!" ) else ( call :PrintGreen "[+] Adguard не найден" )

sc query | findstr /I "Killer" > nul
if !errorlevel!==0 ( call :PrintRed "[-] Найдены службы Killer!" ) else ( call :PrintGreen "[+] Killer не найден" )

sc query WinDidvert | findstr /I "RUNNING STOP_PENDING" > nul
if !errorlevel!==0 (
    tasklist /FI "IMAGENAME eq NoBan.exe" | find /I "NoBan.exe" > nul
    if !errorlevel!==1 (
        net stop "WinDivert" >nul 2>&1
        sc delete "WinDivert" >nul 2>&1
    )
)

echo.
echo %C_GRAY%Y — да; N - нет%CL0%
set "CHOICE="
set /p "CHOICE=%C_TEXT%Очистить кэш Discord? (Y/N): %C_ACCENT%"
if /i not "!CHOICE!"=="Y" goto menu
taskkill /IM Discord.exe /F > nul 2>&1
set "discordCacheDir=%appdata%\discord"
for %%d in ("Cache" "Code Cache" "GPUCache") do (
    if exist "!discordCacheDir!\%%~d" (
        rd /s /q "!discordCacheDir!\%%~d"
        if !errorlevel!==0 ( call :PrintGreen "[+] Удалено !discordCacheDir!\%%~d" ) else ( call :PrintRed "[-] Не удалось удалить !discordCacheDir!\%%~d" )
    )
)
goto menu

:update_check_status
chcp 65001 > nul
set "updateFlagFile=%~dp0bin\update_check.disabled"
if exist "%updateFlagFile%" (
    set "UpdateCheckStatus=Выключена"
) else (
    set "UpdateCheckStatus=Включена"
)
exit /b

:update_menu
cls
call :update_check_status
echo.
echo %C_ACCENT%───────── %C_TEXT%Проверка обновлений %C_ACCENT%─────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Проверить обновления%CL0%
if exist "%updateFlagFile%" (
    echo   %C_ACCENT%[2] %C_TEXT%Включить проверку%CL0%
) else (
    echo   %C_ACCENT%[2] %C_TEXT%Выключить проверку%CL0%
)
echo.
echo %C_ACCENT%───────────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%Проверка обновлений — сравнивает вашу%CL0%
echo  %C_GRAY%версию NoBan с последней на GitHub.%CL0%
echo.
echo  %C_GRAY%Текущий статус: !UpdateCheckStatus!%CL0%
echo.
set /p "update_choice=%C_TEXT%Введите выбор [0-2]: %C_ACCENT%"
if "%update_choice%"=="0" goto menu
if "%update_choice%"=="1" goto service_check_updates
if "%update_choice%"=="2" goto toggle_update_check
goto update_menu

:toggle_update_check
cls
if exist "%updateFlagFile%" (
    del /f /q "%updateFlagFile%"
    echo.
    echo %C_GREEN%│ %C_TEXT%Проверка обновлений %C_GREEN%включена%CL0%
    echo.
    pause
    goto update_menu
) else (
    echo DISABLED > "%updateFlagFile%"
    echo.
    echo %C_ACCENT%│ %C_TEXT%Проверка обновлений %C_ACCENT%выключена%CL0%
    echo.
    pause
    goto update_menu
)

:service_check_updates
cls
echo.
echo %C_ACCENT%│ %C_TEXT%Проверка обновлений...%CL0%
echo.
set "GITHUB_VERSION="
"%~dp0bin\curl.exe" -s -L -m 5 -o "%temp%\noban_ver.txt" "https://raw.githubusercontent.com/voanechay42/NoBan/main/service/version.txt"

if exist "%temp%\noban_ver.txt" (
    set /p GITHUB_VERSION=<"%temp%\noban_ver.txt"
    del "%temp%\noban_ver.txt"
    set "GITHUB_VERSION=!GITHUB_VERSION: =!"
    set "GITHUB_VERSION=!GITHUB_VERSION:v=!"
)

if not defined GITHUB_VERSION (
    cls
    echo.
    echo %C_ACCENT%│ %C_TEXT%Не удалось проверить обновления.%CL0%
    echo %C_ACCENT%│ %C_TEXT%Нет подключения к интернету или GitHub недоступен.%CL0%
    echo.
    if "%1"=="soft" exit /b
    pause
    goto update_menu
)

cls
echo.
echo %C_ACCENT%│ %C_TEXT%Ваша версия: %C_ACCENT%v%LOCAL_VERSION% %CL0%
echo %C_ACCENT%│ %C_TEXT%Последняя версия: %C_ACCENT%v!GITHUB_VERSION! %CL0%

if "%LOCAL_VERSION%"=="!GITHUB_VERSION!" (
    echo.
    echo %C_GREEN%│ %C_TEXT%У вас установлена последняя версия.%CL0%
) else (
    echo.
    echo %C_ACCENT%│ %C_TEXT%Открываю страницу для скачивания...%CL0%
    start "" "https://github.com/voanechay42/NoBan/releases/latest"
)
echo.
if "%1"=="soft" exit /b
pause
goto update_menu

:game_switch_status
set "gameFlagFile=%~dp0bin\game_filter.enabled"
if exist "%gameFlagFile%" (
    set "GameFilterStatus=enabled"
    set "GameFilterTCP=1024-65535"
    set "GameFilterUDP=1024-65535"
    set "GameFilter=1024-65535"
) else (
    set "GameFilterStatus=disabled"
    set "GameFilterTCP=12"
    set "GameFilterUDP=12"
    set "GameFilter=12"
)
exit /b

:game_switch
cls
echo.
echo %C_ACCENT%─────────────── %C_TEXT%Игровой фильтр %C_ACCENT%───────────────►%CL0%
echo.
if not exist "%gameFlagFile%" (
    echo ENABLED > "%gameFlagFile%"
    echo %C_TEXT% Игровой фильтр %C_GREEN%включён%CL0%
) else (
    del /f /q "%gameFlagFile%"
    echo %C_TEXT% Игровой фильтр %C_ACCENT%выключен%CL0%

)
echo.
echo  %C_GRAY%Перезапустите NoBan, чтобы
echo  %C_GRAY%изменения вступили в силу.%CL0%
echo.
echo  %C_GRAY%GameFilter — обход DPI для игровых серверов (TCP/UDP).%CL0%
echo  %C_GRAY%Расширяет диапазон портов обхода до 1024-65535,%CL0%
echo  %C_GRAY%чтобы обрабатывать трафик онлайн-игр.%CL0%
echo.
pause
goto menu

:ipset_switch_status
set "listFile=%~dp0lists\ipset-all.txt"
if not exist "%listFile%" (
    set "IPsetStatus=any"
    exit /b
)
for /f %%i in ('type "%listFile%" 2^>nul ^| find /c /v ""') do set "lineCount=%%i"
if !lineCount!==0 (
    set "IPsetStatus=any"
) else (
    find "203.0.113.113/32" "%listFile%" >nul
    if !errorlevel!==0 ( set "IPsetStatus=none" ) else ( set "IPsetStatus=loaded" )
)
exit /b

:ipset_switch_menu
cls
call :ipset_switch_status
echo.
echo %C_ACCENT%─────────── %C_TEXT%Настройка IPset %C_ACCENT%───────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%none%CL0%
echo   %C_ACCENT%[2] %C_TEXT%any%CL0%
echo   %C_ACCENT%[3] %C_TEXT%loaded%CL0%
echo.
echo %C_ACCENT%───────────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%none — обход только по доменам (из белого списка).%CL0%
echo  %C_GRAY%IP-адреса не трогаются — быстро, но менее надёжно.%CL0%
echo.
echo  %C_GRAY%any — обход всех IP-адресов подряд — максимум обхода,%CL0%
echo  %C_GRAY%но может замедлять интернет и ломать часть сайтов.%CL0%
echo.
echo  %C_GRAY%loaded — обход по списку ipset-all (рекомендуется).%CL0%
echo  %C_GRAY%Обходятся только известные проблемные IP-адреса.%CL0%
echo.
echo  %C_GRAY%Текущий режим: !IPsetStatus!%CL0%
echo.
set /p "ipset_choice=%C_TEXT%Введите выбор [0-3]: %C_ACCENT%"
if "%ipset_choice%"=="0" goto menu
if "%ipset_choice%"=="1" goto ipset_to_none
if "%ipset_choice%"=="2" goto ipset_to_any
if "%ipset_choice%"=="3" goto ipset_to_loaded
goto ipset_switch_menu

:ensure_backup
if exist "%backupFile%" exit /b
if not exist "%listFile%" exit /b
findstr /C:"203.0.113.113/32" "%listFile%" >nul 2>&1
if errorlevel 1 (
    for /f %%i in ('type "%listFile%" 2^>nul ^| find /c /v ""') do (
        if %%i GTR 0 (
            copy /y "%listFile%" "%backupFile%" >nul 2>&1
        )
    )
)
exit /b

:ipset_prepare
echo.
echo %C_YELLOW%│ %C_TEXT%Остановка NoBan для освобождения файла...%CL0%
sc query NoBan >nul 2>&1
if !errorlevel!==0 ( net stop NoBan >nul 2>&1 )
taskkill /IM NoBan.exe /F >nul 2>&1
echo %C_YELLOW%│ %C_TEXT%Ожидание...%CL0%
echo.
timeout /t 3 /nobreak >nul
set "listFile=%~dp0lists\ipset-all.txt"
set "backupFile=%~dp0lists\ipset-all.txt.backup"
exit /b

:ipset_to_none
if "%IPsetStatus%"=="none" (
    echo.
    echo %C_YELLOW%│ %C_TEXT%IPset уже в режиме "none".%CL0%
    pause
    goto ipset_switch_menu
)
call :ipset_prepare
call :ensure_backup
if exist "%listFile%" del /f /q "%listFile%"
echo 203.0.113.113/32>"%listFile%"
goto ipset_done

:ipset_to_any
if "%IPsetStatus%"=="any" (
    echo.
    echo %C_YELLOW%│ %C_TEXT%IPset уже в режиме "any".%CL0%
    pause
    goto ipset_switch_menu
)
call :ipset_prepare
call :ensure_backup
if exist "%listFile%" del /f /q "%listFile%"
break > "%listFile%"
goto ipset_done

:ipset_to_loaded
if "%IPsetStatus%"=="loaded" (
    echo.
    echo %C_YELLOW%│ %C_TEXT%IPset уже в режиме "loaded".%CL0%
    pause
    goto ipset_switch_menu
)
call :ipset_prepare
if not exist "%backupFile%" (
    call :PrintRed "[ОШИБКА] Резервная копия (.backup) не найдена!"
    echo.
    echo [i] Сначала переключитесь в любой другой режим — это создаст резервную копию,
    echo     либо сбросьте lists через главное меню.
    pause
    goto ipset_switch_menu
)
if exist "%listFile%" del /f /q "%listFile%"
ren "%backupFile%" "ipset-all.txt"
if not exist "%listFile%" (
    call :PrintRed "[ОШИБКА] Не удалось восстановить файл из копии."
    pause
    goto ipset_switch_menu
)
goto ipset_done

:ipset_done
echo.
call :PrintGreen "[УСПЕХ] Настройки ipset изменены."
echo [i] Не забудьте заново запустить профиль в NoBan.bat
pause
goto ipset_switch_menu

:service_install
cls
cd /d "%~dp0"
set "BIN_PATH=%~dp0bin\"
set "LISTS_PATH=%~dp0lists\"
set "AUTOLOAD_PATH=%~dp0autoload\"

call :game_switch_status

if not exist "!AUTOLOAD_PATH!" (
    echo.
    echo %C_ACCENT%│ %C_TEXT%Папка "autoload" не найдена!%CL0%
    echo.
    pause
    goto autostart_menu
)

echo %C_ACCENT%─────────── %C_TEXT%Выберите профиль %C_ACCENT%──────────►%CL0%
echo.
set "count=0"
for %%f in ("!AUTOLOAD_PATH!*.bat") do (
    set "filename=%%~nxf"
    if /i not "!filename:~0,7!"=="service" (
        set /a count+=1
        echo !count!. %%~nf
        set "file!count!=%%f"
        set "name!count!=%%~nxf"
    )
)

if !count!==0 (
    echo.
    echo %C_ACCENT%│ В папке "autoload" не найдено ни одного .bat-файла!%CL0%
    echo.
    pause
    goto autostart_menu
)

set "choice="
echo.
set /p "choice=Введите выбор [1-!count!]:"
if "!choice!"=="" goto menu

set "selectedFile=!file%choice%!"
set "selectedFileName=!name%choice%!"
if not defined selectedFile (
    echo Неверный выбор!
    pause
    goto autostart_menu
)

set "args=--chdir"
set "capture=0"
set QUOTE="

for /f "usebackq tokens=*" %%a in ("!selectedFile!") do (
    set "line=%%a"

    if !capture!==0 if /i "!line:~0,6!"=="start " (
        set "tail=!line:*NoBan.exe"=!"
        if not "!tail!"=="!line!" (
            set "line=!tail!"
            set "capture=1"
        )
    )

    if !capture!==1 (
        if "!line:~-1!"=="^" (
            set "line=!line:~0,-1!"
        ) else (
            set "capture=2"
        )
        if "!line:~0,1!"==" " set "line=!line:~1!"
        if "!line:~-1!"==" " set "line=!line:~0,-1!"

        set "line=!line:%%BIN%%=.\!"
        set "line=!line:%%LISTS%%=..\lists\!"
        set "line=!line:%%GameFilterTCP%%=%GameFilterTCP%!"
        set "line=!line:%%GameFilterUDP%%=%GameFilterUDP%!"
        set "line=!line:%%GameFilter%%=%GameFilter%!"
        set "args=!args! !line!"
    )
)

if not !capture!==2 (
    echo Could not read the NoBan command from "!selectedFile!".
    pause
    goto autostart_menu
)
set "ARGS=!args:%QUOTE%=\%QUOTE%!"

call :tcp_enable

echo.
echo %C_GRAY%Final args: %C_TEXT%!ARGS!%CL0%
echo.

set SRVCNAME=NoBan

net stop %SRVCNAME% >nul 2>&1
sc delete %SRVCNAME% >nul 2>&1
sc create %SRVCNAME% binPath= "\"!BIN_PATH!NoBan.exe\" !ARGS!" DisplayName= "NoBan" start= auto
sc description %SRVCNAME% "Программное обеспечение для обхода DPI NoBan"

sc start %SRVCNAME%

timeout /t 2 /nobreak >nul

tasklist /FI "IMAGENAME eq NoBan.exe" | find /I "NoBan.exe" > nul
if !errorlevel!==0 (
    echo.
    echo %C_GREEN%│ %C_TEXT%NoBan успешно добавлен в Автозагрузку!%CL0%
) else (
    echo.
    echo %C_ACCENT%│ %C_TEXT%Служба создана, но процесс NoBan.exe не запустился!%CL0%
    echo %C_ACCENT%│ %C_TEXT%Проверьте параметры в строке Final args выше.%CL0%
)

for %%F in ("!file%choice%!") do (
    set "filename=%%~nF"
)
reg add "HKLM\System\CurrentControlSet\Services\NoBan" /v NoBan /t REG_SZ /d "!filename!" /f

echo.
pause
goto menu

:service_remove
cls
echo %C_YELLOW%│ %C_TEXT%Останавливаю и удаляю службу NoBan...%CL0%
net stop NoBan >nul 2>&1
sc delete NoBan >nul 2>&1
taskkill /IM NoBan.exe /F >nul 2>&1
call :PrintGreen "│ Служба NoBan удалена, процесс остановлен."
pause
goto menu

:auto_hosts_unlock
cls
echo.
echo %C_ACCENT%───────── %C_TEXT%Выберите сервис %C_ACCENT%─────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Spotify%CL0%
echo   %C_ACCENT%[2] %C_TEXT%Telegram Web%CL0%
echo   %C_ACCENT%[3] %C_TEXT%IntelliJ IDEA%CL0%
echo   %C_ACCENT%[4] %C_TEXT%Roblox (иконки)%CL0%
echo.
echo %C_ACCENT%───────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%Проф. разблокировка — добавляет записи%CL0%
echo  %C_GRAY%в системный hosts для обхода блокировок.%CL0%
echo.
set /p "host_choice=%C_TEXT%Введите выбор [0-4]: %C_ACCENT%"
if "%host_choice%"=="0" goto menu
set "HOST_NAME="
if "%host_choice%"=="1" set "HOST_NAME=spotify"
if "%host_choice%"=="2" set "HOST_NAME=telegram"
if "%host_choice%"=="3" set "HOST_NAME=intellij"
if "%host_choice%"=="4" set "HOST_NAME=roblox"
if not defined HOST_NAME goto auto_hosts_unlock

set "HOST_URL=https://raw.githubusercontent.com/voanechay42/NoBan/main/service/hosts/hosts-%HOST_NAME%.txt"
set "TEMP_HOST=%TEMP%\noban_hosts_%HOST_NAME%.txt"
set "DEST=%SystemRoot%\System32\drivers\etc\hosts"

echo.
echo %C_ACCENT%│ %C_TEXT%Скачивание hosts-%HOST_NAME%.txt с GitHub...%CL0%
pushd "%~dp0bin"
for /f %%A in ('curl.exe -s -L -m 15 -w "%%{http_code}" -o "%TEMP_HOST%" "%HOST_URL%"') do set "HTTP_CODE=%%A"
popd

if not "!HTTP_CODE!"=="200" (
    call :PrintRed "[ОШИБКА] Не удалось скачать hosts-%HOST_NAME%.txt (HTTP !HTTP_CODE!)"
    del /f /q "%TEMP_HOST%" >nul 2>&1
    pause
    goto menu
)
if not exist "%TEMP_HOST%" (
    call :PrintRed "[ОШИБКА] Файл hosts не был создан."
    pause
    goto menu
)
for %%F in ("%TEMP_HOST%") do if %%~zF==0 (
    call :PrintRed "[ОШИБКА] Скачанный файл пустой."
    del /f /q "%TEMP_HOST%" >nul 2>&1
    pause
    goto menu
)

echo. >> "%DEST%"
echo # === NoBan Auto-Added hosts-%HOST_NAME%.txt === >> "%DEST%"
findstr /v "^#" "%TEMP_HOST%" >> "%DEST%"
del /f /q "%TEMP_HOST%" >nul 2>&1
ipconfig /flushdns >nul
call :PrintGreen "[УСПЕХ] Записи из hosts-%HOST_NAME%.txt добавлены в hosts, DNS-кэш сброшен!"
pause
goto menu

:reset_lists_menu
cls
echo.
echo %C_ACCENT%───────── %C_TEXT%Сброс списков %C_ACCENT%──────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%white-list.txt%CL0%
echo   %C_ACCENT%[2] %C_TEXT%black-list.txt%CL0%
echo   %C_ACCENT%[3] %C_TEXT%ipset-all.txt%CL0%
echo   %C_ACCENT%[4] %C_TEXT%ipset-exclude.txt%CL0%
echo   %C_ACCENT%[5] %C_TEXT%Сбросить все файлы%CL0%
echo.
echo %C_ACCENT%──────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%Сбросить lists — скачивает с GitHub оригинальные%CL0%
echo  %C_GRAY%версии списков и заменяет локальные.%CL0%
echo.
set /p "reset_choice=%C_TEXT%Введите выбор [0-5]: %C_ACCENT%"

if "%reset_choice%"=="0" goto menu
if "%reset_choice%"=="1" ( call :download_file "white-list.txt" & pause & goto menu )
if "%reset_choice%"=="2" ( call :download_file "black-list.txt" & pause & goto menu )
if "%reset_choice%"=="3" ( call :download_file "ipset-all.txt" & pause & goto menu )
if "%reset_choice%"=="4" ( call :download_file "ipset-exclude.txt" & pause & goto menu )
if "%reset_choice%"=="5" (
    call :download_file "white-list.txt"
    call :download_file "black-list.txt"
    call :download_file "ipset-all.txt"
    call :download_file "ipset-exclude.txt"
    pause
    goto menu
)
goto reset_lists_menu

:download_file
set "filename=%~1"
set "url=https://raw.githubusercontent.com/voanechay42/NoBan/main/service/%filename%"
set "target=%~dp0lists\%filename%.tmp"

echo [i] Скачивание %filename%...

pushd "%~dp0bin"
for /f %%A in ('curl.exe -s -L -m 15 -w "%%{http_code}" -o "%target%" "%url%"') do set "HTTP_CODE=%%A"
popd

if "!HTTP_CODE!"=="200" (
    move /y "%target%" "%~dp0lists\%filename%" >nul 2>&1
    if !errorlevel!==0 (
        call :PrintGreen "[+] %filename% успешно обновлен."
    ) else (
        call :PrintRed "[-] Ошибка: не удалось заменить %filename% (возможно, он занят NoBan.exe)."
        del /f /q "%target%"
    )
) else (
    call :PrintRed "[-] Ошибка скачивания! Код ответа: !HTTP_CODE! (Файл не найден на GitHub или нет сети)."
    del /f /q "%target%"
)
exit /b

:add_domains_menu
cls
echo.
echo %C_ACCENT%───────── %C_TEXT%Добавление доменов %C_ACCENT%──────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Добавить домены в white-list%CL0%
echo   %C_ACCENT%[2] %C_TEXT%Добавить домены в black-list%CL0%
echo.
echo %C_ACCENT%───────────────────────────────────────►%CL0%
echo.
echo  %C_GRAY%Добавление доменов — добавляет домены%CL0%
echo  %C_GRAY%выбранной площадки в white-list или black-list.%CL0%
echo.
echo  %C_GRAY%white-list - домены, для которых применяются правила обхода.%CL0%
echo  %C_GRAY%black-list - домены, для которых не применяются правила обхода.%CL0%
echo.
set "DOMAIN_TARGET="
set "domain_target_choice="
set /p "domain_target_choice=%C_TEXT%Введите выбор [0-2]: %C_ACCENT%"

if "!domain_target_choice!"=="0" goto menu
if "!domain_target_choice!"=="1" set "DOMAIN_TARGET=white-list.txt"
if "!domain_target_choice!"=="2" set "DOMAIN_TARGET=black-list.txt"
if not defined DOMAIN_TARGET goto add_domains_menu
goto add_domains_platform_menu

:add_domains_platform_menu
cls
echo.
echo %C_ACCENT%────────── %C_TEXT%Выберите площадку %C_ACCENT%──────────►%CL0%
echo.
echo   %C_ACCENT%[0] %C_TEXT%Назад%CL0%
echo   %C_ACCENT%[1] %C_TEXT%Steam%CL0%
echo   %C_ACCENT%[2] %C_TEXT%Twitch%CL0%
echo   %C_ACCENT%[3] %C_TEXT%GitHub%CL0%
echo   %C_ACCENT%[4] %C_TEXT%Roblox%CL0%
echo   %C_ACCENT%[5] %C_TEXT%Rockstar Games%CL0%
echo   %C_ACCENT%[6] %C_TEXT%Google%CL0%
echo   %C_ACCENT%[7] %C_TEXT%Epic Games%CL0%
echo.
echo %C_ACCENT%───────────────────────────────────────►%CL0%
echo.
set "domain_platform_choice="
set /p "domain_platform_choice=%C_TEXT%Введите выбор [0-7]: %C_ACCENT%"

if "!domain_platform_choice!"=="0" goto add_domains_menu
set "DOMAIN_FILE="
set "DOMAIN_NAME="
if "!domain_platform_choice!"=="1" ( set "DOMAIN_FILE=steam-domain.txt" & set "DOMAIN_NAME=Steam" )
if "!domain_platform_choice!"=="2" ( set "DOMAIN_FILE=twitch-domain.txt" & set "DOMAIN_NAME=Twitch" )
if "!domain_platform_choice!"=="3" ( set "DOMAIN_FILE=github-domain.txt" & set "DOMAIN_NAME=GitHub" )
if "!domain_platform_choice!"=="4" ( set "DOMAIN_FILE=roblox-domain.txt" & set "DOMAIN_NAME=Roblox" )
if "!domain_platform_choice!"=="5" ( set "DOMAIN_FILE=rockstar-domain.txt" & set "DOMAIN_NAME=Rockstar Games" )
if "!domain_platform_choice!"=="6" ( set "DOMAIN_FILE=google-domain.txt" & set "DOMAIN_NAME=Google" )
if "!domain_platform_choice!"=="7" ( set "DOMAIN_FILE=epicgames-domain.txt" & set "DOMAIN_NAME=Epic Games" )
if not defined DOMAIN_FILE goto add_domains_platform_menu
call :add_domain_file
echo.
pause
goto add_domains_platform_menu

:add_domain_file
set "DOMAIN_URL=https://raw.githubusercontent.com/voanechay42/NoBan/main/service/domains/%DOMAIN_FILE%"
set "DOMAIN_SOURCE=%~dp0lists\%DOMAIN_FILE%.tmp"
set "DOMAIN_DEST=%~dp0lists\%DOMAIN_TARGET%"
set "DOMAIN_OPPOSITE="
if /i "%DOMAIN_TARGET%"=="white-list.txt" set "DOMAIN_OPPOSITE=%~dp0lists\black-list.txt"
if /i "%DOMAIN_TARGET%"=="black-list.txt" set "DOMAIN_OPPOSITE=%~dp0lists\white-list.txt"
set "HTTP_CODE="
set "ADDED_COUNT=0"
set "CONFLICT_COUNT=0"

echo.
echo %C_ACCENT%│ %C_TEXT%Скачивание списка %C_TEXT%%DOMAIN_NAME%...%CL0%
pushd "%~dp0bin"
for /f %%A in ('curl.exe -s -L -m 20 -w "%%{http_code}" -o "%DOMAIN_SOURCE%" "%DOMAIN_URL%"') do set "HTTP_CODE=%%A"
popd

if not "!HTTP_CODE!"=="200" (
    call :PrintRed "│ %C_TEXT%Не удалось скачать список. HTTP: %C_ACCENT%!HTTP_CODE!"
    del /f /q "%DOMAIN_SOURCE%" >nul 2>&1
    exit /b
)
if not exist "%DOMAIN_SOURCE%" (
    call :PrintRed "│ %C_TEXT%Файл списка не был создан."
    exit /b
)
for %%F in ("%DOMAIN_SOURCE%") do if %%~zF==0 (
    call :PrintRed "│ %C_TEXT%Скачанный список пустой. Локальные файлы не изменены."
    del /f /q "%DOMAIN_SOURCE%" >nul 2>&1
    exit /b
)
if not exist "%DOMAIN_DEST%" type nul > "%DOMAIN_DEST%"

echo %C_ACCENT%│ %C_TEXT%Добавление в %C_TEXT%%DOMAIN_TARGET%...%CL0%
echo.
for /f "usebackq eol=# tokens=* delims=" %%D in ("%DOMAIN_SOURCE%") do (
    set "domain=%%D"
    if defined domain (
        findstr /i /x /c:"!domain!" "%DOMAIN_DEST%" >nul 2>&1
        if errorlevel 1 (
            >> "%DOMAIN_DEST%" echo(!domain!
            set /a ADDED_COUNT+=1
        )
        if defined DOMAIN_OPPOSITE (
            findstr /i /x /c:"!domain!" "%DOMAIN_OPPOSITE%" >nul 2>&1
            if not errorlevel 1 set /a CONFLICT_COUNT+=1
        )
    )
)
del /f /q "%DOMAIN_SOURCE%" >nul 2>&1

if !ADDED_COUNT! GTR 0 (
    call :PrintGreen "│ %C_TEXT%Добавлено доменов: %C_TEXT%!ADDED_COUNT!"
) else (
    echo %C_YELLOW%│ %C_TEXT%Все домены уже присутствуют в выбранном списке.%CL0%
    echo.
)
if !CONFLICT_COUNT! GTR 0 (
    echo %C_YELLOW%│ Внимание: !CONFLICT_COUNT! доменов также есть в противоположном списке.%CL0%
    echo %C_YELLOW%│ Проверьте пересечения вручную: black-list имеет приоритет исключения.%CL0%
)
call :PrintGreen "│ %C_TEXT%Файл %C_TEXT%%DOMAIN_TARGET% %C_TEXT%изменён."
exit /b

:tcp_enable
netsh interface tcp show global | findstr /i "timestamps" | findstr /i "enabled" > nul || netsh interface tcp set global timestamps=enabled > nul 2>&1
exit /b

:PrintGreen
echo !C_GREEN!%~1!CL0!
exit /b

:PrintRed
echo !C_ACCENT!%~1!CL0!
exit /b

:PrintYellow
echo !C_YELLOW!%~1!CL0!
exit /b