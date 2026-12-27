@echo off
setlocal
title Limpieza PursuitCore S38 v2

echo ==================================================================
echo  ELIMINACION DE ARCHIVOS PURSUITCORE - SESION 38 (v2 ARREGLADA)
echo  Dante ya es un personaje NATIVO del TD. Este script borra los
echo  archivos del sistema PursuitCore que ya no se usan.
echo  Todo borrado se respalda primero y se anota en el log.
echo.
echo  ARREGLO v2: la version anterior usaba xcopy para respaldar y se
echo  quedaba COLGADA para siempre en el primer archivo, porque xcopy
echo  pregunta "archivo o carpeta?" por teclado y esa pregunta quedaba
echo  escondida por el >nul. Esta version usa copy para archivos y
echo  robocopy para carpetas: cero preguntas. Ademas, si un respaldo
echo  falla, ese archivo NO se borra.
echo ==================================================================
echo.

cd /d "%~dp0"

rem ---- GUARDIA: este .bat debe vivir en la RAIZ del proyecto ----
if not exist "Server\game\misc\" goto :wrongfolder
if not exist "ReplicatedStorage\" goto :wrongfolder
if not exist "StarterGui\" goto :wrongfolder

set "LOG=%~dp0limpieza_pursuitcore.log"
set "BAKDIR=%~dp0pursuitcore_backup"
if not exist "%BAKDIR%" mkdir "%BAKDIR%"

echo [%date% %time%] Inicio de la limpieza PursuitCore v2 >> "%LOG%"

set /A BORRADOS=0
set /A FALLADOS=0
set /A SALTADOS=0

echo FASE 1 - Sistema PursuitCore completo:
echo.
call :cleanfile "ReplicatedStorage\pursuitWorld.luau"
call :cleanfile "ReplicatedStorage\CharacterMovesets"
call :cleanfile "Server\game\misc\pursuitBridge.luau"
call :cleanfile "Server\game\misc\pursuitBridge"
call :cleanfile "Server\game\misc\danteAnimDebug.server.luau"
call :cleanfile "StarterGui\client\danteAnimDebug.client.luau"
call :cleanfile "StarterGui\client\danteDebug.client.luau"
call :cleanfile "StarterGui\client\pursuitMovementGuard.client.luau"
call :cleanfile "StarterGui\client\pursuitAnimateClient.client.luau"

echo.
echo FASE 2 - Copias huerfanas en la raiz de misc:
echo.
set "ORFANOS=1"
if exist "Server\game\misc\danteAnimator.server.luau" (
    findstr /C:"pursuitHost" /C:"pursuitCharacter" "Server\game\misc\danteAnimator.server.luau" >nul 2>&1
    if not errorlevel 1 set "ORFANOS=0"
)
if "%ORFANOS%"=="0" (
    echo   [INFO] danteAnimator.server.luau menciona pursuitHost o
    echo         pursuitCharacter: las copias raiz NO se tocan.
) else (
    call :cleanfile "Server\game\misc\pursuitHost.luau"
    call :cleanfile "Server\game\misc\pursuitCharacter.luau"
)

echo.
echo FASE 3 - Chequeo de salud post-limpieza:
echo.
findstr /C:"PURSUITCORE_NAMES = { dante = true }" "Server\game\morphs.server.luau" >nul 2>&1
if not errorlevel 1 (
    echo   [AVISO] morphs.server.luau todavia enruta a Dante por el puente:
    echo         local PURSUITCORE_NAMES = { dante = true }. Con el puente
    echo         borrado, elegir a Dante dira "el puente NO cargo". Si Dante
    echo         ya es nativo en tu copia, cambia esa linea por:
    echo         local PURSUITCORE_NAMES = { }
)
echo   [NOTA] Los botones E/Q del HUD de Dante solo siguen vivos si tu
echo         sistema nativo los conecta: el desvio S37b leia los
echo         movesets de ReplicatedStorage.CharacterMovesets.

echo.
echo ==================================================================
echo  Resumen: %BORRADOS% borrados, %FALLADOS% fallidos, %SALTADOS% sin respaldo.
echo  Resumen v2: %BORRADOS% borrados, %FALLADOS% fallidos, %SALTADOS% saltados >> "%LOG%"
echo  Respaldo completo en: %BAKDIR%
echo  Log: %LOG%
echo  Para REVERTIR algo: copialo de vuelta desde %BAKDIR%.
echo.
echo  NO SE BORRAN - Dante nativo los sigue usando:
echo    StarterGui\GameModules - AnimHandler, DamageModule, HitboxModule
echo    Server\game\misc\danteAnimator.server.luau
echo    Server\game\abilities\dante.luau
echo    abilityBasics\dante - init, quickSwing, wingbeat
echo.
echo  SI COPIASTE A MANO EN STUDIO, BORRA AHI TAMBIEN:
echo   1. ReplicatedStorage.CharacterMovesets - carpeta entera
echo   2. ReplicatedStorage.pursuitWorld
echo   3. ServerScriptService.game.misc.pursuitBridge - ModuleScript o carpeta
echo   4. ServerScriptService.game.misc.danteAnimDebug
echo   5. StarterGui.client - danteAnimDebug, danteDebug, pursuitMovementGuard, pursuitAnimateClient
echo   6. Dante dummy en ReplicatedStorage.dummies.selection - el TD crea sus dummies solo
echo   7. Guarda y PRUEBA: elegir a Dante, camina, E Quick Swing, Q Wingbeat, botones del HUD
echo ==================================================================
echo.
pause
exit /b 0

:wrongfolder
echo.
echo  [ERROR] Este .bat debe vivir en la RAIZ del proyecto:
echo  la carpeta que contiene Server, ReplicatedStorage y StarterGui.
echo  Ahora esta en: %~dp0
echo  Mueve el .bat a esa carpeta y vuelve a ejecutarlo.
echo  NADA se borro.
pause
exit /b 1

:cleanfile
rem ---- Respalda, borra y anota UN objetivo. %1 = ruta relativa ----
set "TARGET=%~1"
if not exist "%TARGET%" (
    echo   [--]   ya no existe: %TARGET%
    goto :eof
)
set "SAFE=%TARGET:\=_%"
set "BKOK=1"
if exist "%TARGET%\*" (
    robocopy "%TARGET%" "%BAKDIR%\%SAFE%" /E /NFL /NDL /NJH /NJS /NP >nul
    if errorlevel 8 set "BKOK=0"
) else (
    copy /Y "%TARGET%" "%BAKDIR%\%SAFE%" >nul 2>&1
    if errorlevel 1 set "BKOK=0"
)
if not "%BKOK%"=="1" (
    echo   [SKIP] NO se borro porque fallo el respaldo: %TARGET%
    echo SKIP-SIN-RESPALDO: %TARGET% >> "%LOG%"
    set /A SALTADOS+=1
    goto :eof
)
rd /S /Q "%TARGET%" >nul 2>&1
if exist "%TARGET%" del /F /Q "%TARGET%" >nul 2>&1
if exist "%TARGET%" (
    echo   [FAIL] no se pudo borrar - esta abierto en Studio?: %TARGET%
    echo FALLO: %TARGET% >> "%LOG%"
    set /A FALLADOS+=1
    goto :eof
)
echo   [OK]   BORRADO: %TARGET%
echo BORRADO: %TARGET% >> "%LOG%"
set /A BORRADOS+=1
goto :eof

