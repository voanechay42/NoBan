@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion
title NoBan launcher v9.0

for /f %%a in ('echo prompt $E ^| cmd /q /k') do set "ESC=%%a"
set "C_ACCENT=%ESC%[38;2;255;107;91m"
set "C_TEXT=%ESC%[38;2;244;237;224m"
set "C_RED=%ESC%[38;2;255;106;106m"
set "CL0=%ESC%[0m"

if "%1"=="admin" ( goto :menu_start ) else (
    echo Запрос на права администратора...
    powershell -Command "Start-Process 'cmd.exe' -ArgumentList '/c \"\"%~f0\" admin\"' -Verb RunAs"
    exit /b
)

:menu_start
cd /d "%~dp0"

set "GameFilterTCP=12"
set "GameFilterUDP=12"
if exist "%~dp0bin\game_filter.enabled" (
    if exist "%~dp0lists\ipset-all.txt" (
        findstr /C:"203.0.113.113/32" "%~dp0lists\ipset-all.txt" >nul 2>&1
        if errorlevel 1 (
            for /f %%i in ('type "%~dp0lists\ipset-all.txt" 2^>nul ^| find /c /v ""') do (
                if %%i GTR 0 (
                    set "GameFilterTCP=1024-65535"
                    set "GameFilterUDP=1024-65535"
                )
            )
        )
    )
)

set "BIN=%~dp0bin\"
set "LISTS=%~dp0lists\"
cd /d "%BIN%"

:menu
cls
echo.
echo  %C_ACCENT%◄───────────────── %C_TEXT%Выберите профиль %C_ACCENT%─────────────────►%CL0%
echo.
echo             %C_ACCENT%[1] %C_TEXT%NoBan (A)      %C_ACCENT%[10] %C_TEXT%NoBan (J)%CL0%
echo             %C_ACCENT%[2] %C_TEXT%NoBan (B)      %C_ACCENT%[11] %C_TEXT%NoBan (K)%CL0%
echo             %C_ACCENT%[3] %C_TEXT%NoBan (C)      %C_ACCENT%[12] %C_TEXT%NoBan (L)%CL0%
echo             %C_ACCENT%[4] %C_TEXT%NoBan (D)      %C_ACCENT%[13] %C_TEXT%NoBan (M)%CL0%
echo             %C_ACCENT%[5] %C_TEXT%NoBan (E)      %C_ACCENT%[14] %C_TEXT%NoBan (N)%CL0%
echo             %C_ACCENT%[6] %C_TEXT%NoBan (F)      %C_ACCENT%[15] %C_TEXT%NoBan (O)%CL0%
echo             %C_ACCENT%[7] %C_TEXT%NoBan (G)      %C_ACCENT%[16] %C_TEXT%NoBan (P)%CL0%
echo             %C_ACCENT%[8] %C_TEXT%NoBan (H)      %C_ACCENT%[17] %C_TEXT%NoBan (Q)%CL0%
echo             %C_ACCENT%[9] %C_TEXT%NoBan (I)      %C_ACCENT%[18] %C_TEXT%NoBan (R)%CL0%
echo.
echo  %C_ACCENT%◄──────────────────── %C_TEXT%NoBan v9.0 %C_ACCENT%────────────────────►%CL0%
echo.
set /p menu_choice=%C_TEXT%Введите выбор [0-18] или [A-R]: %C_ACCENT%

if /i "%menu_choice%"=="1" goto noban_a
if /i "%menu_choice%"=="a" goto noban_a
if /i "%menu_choice%"=="2" goto noban_b
if /i "%menu_choice%"=="b" goto noban_b
if /i "%menu_choice%"=="3" goto noban_c
if /i "%menu_choice%"=="c" goto noban_c
if /i "%menu_choice%"=="4" goto noban_d
if /i "%menu_choice%"=="d" goto noban_d
if /i "%menu_choice%"=="5" goto noban_e
if /i "%menu_choice%"=="e" goto noban_e
if /i "%menu_choice%"=="6" goto noban_f
if /i "%menu_choice%"=="f" goto noban_f
if /i "%menu_choice%"=="7" goto noban_g
if /i "%menu_choice%"=="g" goto noban_g
if /i "%menu_choice%"=="8" goto noban_h
if /i "%menu_choice%"=="h" goto noban_h
if /i "%menu_choice%"=="9" goto noban_i
if /i "%menu_choice%"=="i" goto noban_i
if /i "%menu_choice%"=="10" goto noban_j
if /i "%menu_choice%"=="j" goto noban_j
if /i "%menu_choice%"=="11" goto noban_k
if /i "%menu_choice%"=="k" goto noban_k
if /i "%menu_choice%"=="12" goto noban_l
if /i "%menu_choice%"=="l" goto noban_l
if /i "%menu_choice%"=="13" goto noban_m
if /i "%menu_choice%"=="m" goto noban_m
if /i "%menu_choice%"=="14" goto noban_n
if /i "%menu_choice%"=="n" goto noban_n
if /i "%menu_choice%"=="15" goto noban_o
if /i "%menu_choice%"=="o" goto noban_o
if /i "%menu_choice%"=="16" goto noban_p
if /i "%menu_choice%"=="p" goto noban_p
if /i "%menu_choice%"=="17" goto noban_q
if /i "%menu_choice%"=="q" goto noban_q
if /i "%menu_choice%"=="18" goto noban_r
if /i "%menu_choice%"=="r" goto noban_r
if "%menu_choice%"=="0" exit /b
goto menu

:noban_a
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (A) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=6 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:ip_id=zero:repeats=6 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=6 ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=6 ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=6:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_b
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (B) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:repeats=5 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:nofake4:ip_id=zero:repeats=5 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero:repeats=6 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:seqovl=620:nofake4:ip_id=zero:repeats=5 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=ya.ru:tcp_ts=-600000:repeats=6:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_c
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (C) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:ip_id=zero:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_d
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (D) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,5222,5223,5228,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:ip_id=zero:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443,5222,5223,5228 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="XMPP TLS" ^
--filter-tcp=443,5222,4244,5242 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=658:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:ip_autottl=2,3-20:payload=all
goto :eof

:noban_e
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (E) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,5222,5223,5228,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:ip_id=zero:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443,5222,5223,5228 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="XMPP TLS" ^
--filter-tcp=443,5222,4244,5242 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=658:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=tls_4pda:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=654:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:ip_autottl=2,3-20:payload=all
goto :eof

:noban_f
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (F) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:nofake4:ip_id=zero:repeats=6 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tcp_ts=-600000:ip_id=zero:repeats=6 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:seqovl=620:nofake4:ip_id=zero:repeats=6 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=ya.ru:tcp_ts=-600000:repeats=6:payload=all ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_g
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (G) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=ya.ru:tcp_ts=-600000:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_h
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (H) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=ya.ru:tcp_ts=-600000:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_i
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (I) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:ip_id=zero:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_j
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (J) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=multisplit:pos=2:seqovl=568:seqovl_pattern=tls_4pda:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_k
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (K) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=send:repeats=1:dir=out ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--lua-desync=fake:blob=quic_google2:repeats=3 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero:repeats=5 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:nofake4:ip_id=zero:repeats=5 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero:repeats=6 ^
--lua-desync=fakedsplit:pos=2,sld+1,midsld+1:tcp_ts=-600000:seqovl=620:nofake4:ip_id=zero:repeats=5 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fake:blob=tls_google2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fake:blob=tls_google2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fake:blob=tls_google2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6 ^
--payload=unknown ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6:payload=all ^
--lua-desync=fake:blob=tls_google2:tcp_ts=-600000:repeats=6:payload=all ^
--lua-desync=fakedsplit:tcp_ts=-600000:repeats=6:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_l
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (L) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=652:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=652:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=652:seqovl_pattern=tls_google ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=652:seqovl_pattern=tls_google ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=multisplit:pos=2:seqovl=652:seqovl_pattern=tls_google:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_m
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (M) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:ip_id=zero ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=ya.ru:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000 ^
--lua-desync=hostfakesplit:host=ya.ru:tcp_ts=-600000 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=ya.ru:tcp_ts=-600000:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_n
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (N) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--blob=zero4:0x00000000 ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=2 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:ip_id=zero:repeats=11 ^
--lua-desync=fake:blob=tls_google3:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:ip_id=zero:repeats=6 ^
--lua-desync=multisplit:pos=1,sld,sld+3,endhost-1:seqovl=600:seqovl_pattern=tls_google3:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=fake:blob=tls_google:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=fake:blob=tls_google:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=fake:blob=tls_google:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6 ^
--lua-desync=multisplit ^
--payload=unknown ^
--lua-desync=fake:blob=stun:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6:payload=all ^
--lua-desync=fake:blob=tls_google:tcp_seq=1000:tcp_ack=-66000:tcp_ts_up:repeats=6:payload=all ^
--lua-desync=multisplit:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:noban_o
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (O) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--ipcache-hostname=1 ^
--ipcache-lifetime=86400 ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=5 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443,2053,2083,2087,2096,8443 ^
--hostlist="%LISTS%white-list.txt" ^
--hostlist="%LISTS%google-list.txt" ^
--import=h ^
--lua-desync=syndata ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_google3:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=7 ^
--lua-desync=fake:blob=stun2:tcp_seq=-10000:tcp_ack=-66000:ip_id=zero:repeats=3 ^
--lua-desync=multidisorder:pos=1,midsld:ip_id=zero ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--lua-desync=syndata ^
--payload=all ^
--lua-desync=multidisorder:payload=all ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=14:payload=all
goto :eof

:noban_p
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (P) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=6 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello,http_req ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
goto :eof

:noban_q
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (Q) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--blob=zero4:0x00000000 ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--lua-init="zero256=string.rep(string.char(0),256)" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --new ^
--name="Domain Quic" ^
--filter-l7=quic ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--import=i ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=4:ip_id=zero ^
--lua-desync=fake:blob=quic_google3:repeats=1:ip_id=zero ^
--lua-desync=send:repeats=1:dir=out:ip_id=zero ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun,unknown ^
--out-range=a ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=quic_google2:repeats=6 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--out-range=-n4 ^
--payload=unknown ^
--lua-desync=fake:blob=quic_google2:repeats=6 ^
--lua-desync=fake:blob=quic_google3:repeats=1 ^
--lua-desync=udplen:increment=32:min=1200:max=1300 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google ^
--new ^
--name="Googlevideo" ^
--filter-tcp=443 ^
--hostlist-domains=googlevideo.com ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_ts=-600000:ip_id=zero:repeats=11 ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,dupsid,sni=www.google.com:tcp_ts=-600000:repeats=4 ^
--lua-desync=multisplit:pos=2,sld+2,midsld+2,endhost-3:seqovl=717:seqovl_pattern=tls_google2:ip_id=zero ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--import=i ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=4 ^
--lua-desync=multisplit:pos=2:seqovl=480:seqovl_pattern=stun2 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--import=i ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--hostlist-exclude-domains=fonts.googleapis.com ^
--import=i ^
--payload=tls_client_hello,http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=4 ^
--lua-desync=multisplit:pos=2:seqovl=480:seqovl_pattern=stun2 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=2:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=unknown ^
--lua-desync=fake:blob=zero256:tcp_ts=-600000:repeats=8:payload=all ^
--lua-desync=multisplit:pos=2:seqovl=661:seqovl_pattern=tls_sferum:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n4 ^
--payload=all ^
--lua-desync=fake:blob=quic_google:repeats=5:payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=5:payload=all
goto :eof

:noban_r
taskkill /IM NoBan.exe /F >nul 2>&1
timeout /t 1 /nobreak >nul
call "%~dp0service.bat" status_noban
call "%~dp0service.bat" check_updates
start "NoBan (R) | 9.0" /min "%BIN%NoBan.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,%GameFilterTCP% --wf-udp-out=443,19294-19344,50000-50100,%GameFilterUDP% ^
--blob=zero4:0x00000000 ^
--lua-init=@"blobs.lua" --lua-init=@"noban-lib.lua" --lua-init=@"noban-antidpi.lua" ^
--template=i --ipset-exclude="%LISTS%ipset-exclude.txt" --new ^
--template=h --hostlist-exclude="%LISTS%black-list.txt" --import=i --new ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google2:repeats=3:ip_id=zero ^
--lua-desync=fake:blob=quic_google3:repeats=2:ip_id=zero ^
--lua-desync=send:repeats=1:dir=out:ip_id=zero ^
--new ^
--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery,stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=6 ^
--new ^
--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--new ^
--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%google-list.txt" ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=zero4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:ip_id=zero:repeats=5 ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:ip_id=zero:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:ip_id=zero:repeats=6 ^
--new ^
--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%white-list.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--new ^
--name="IP Quic" ^
--filter-udp=443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^
--name="IP TLS" ^
--filter-tcp=80,443,8443 ^
--ipset="%LISTS%ipset-all.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--new ^
--name="GameFilter TCP" ^
--filter-tcp=%GameFilterTCP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n3 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=fake_default_tls:tls_mod=rnd,dupsid,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8 ^
--payload=unknown ^
--lua-desync=fake:blob=tls_sferum:tls_mod=rnd,sni=www.google.com:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8:payload=all ^
--lua-desync=fakedsplit:pos=2,sld+2,midsld-1:nofake4:tcp_seq=2:tcp_ack=-66000:tcp_ts_up:repeats=8:payload=all ^
--new ^
--name="GameFilter UDP" ^
--filter-udp=%GameFilterUDP% ^
--ipset="%LISTS%ipset-all.txt" ^
--import=i ^
--out-range=-n2 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=10:payload=all
goto :eof

:check_status
tasklist /FI "IMAGENAME eq NoBan.exe" 2>NUL | find /I /N "NoBan.exe">NUL
if "%ERRORLEVEL%"=="0" (
    exit
) else (
    echo.
    echo %C_RED%│ NoBan.exe не запустился! %CL0%
    pause
    exit
)