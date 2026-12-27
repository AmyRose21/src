@echo off
setlocal EnableDelayedExpansion
title Limpieza PursuitCore S38

echo ==================================================================
echo  ELIMINACION DE ARCHIVOS PURSUITCORE - SESION 38
echo  Dante ya es un personaje NATIVO del TD. Este script borra los
echo  archivos del sistema PursuitCore que ya no se usan.
echo  Todo borrado se respalda primero y se anota en el log.
echo ==================================================================
echo.

cd /d "%~dp0"
set "LOG=%~dp0limpieza_pursuitcore.log"
set "BAKDIR=%~dp0pursuitcore_backup"
if not exist "%BAKDIR%" mkdir "%BAKDIR%"

echo [%date% %time%] Inicio de la limpieza PursuitCore >> "%LOG%"

set BORRADOS=0
set FALLADOS=0
set TOTAL=12

set "TARGETS[0]=ReplicatedStorage\pursuitWorld.luau"
set "TARGETS[1]=ReplicatedStorage\CharacterMovesets\InputControl"
set "TARGETS[2]=ReplicatedStorage\CharacterMovesets\Users"
set "TARGETS[3]=ReplicatedStorage\CharacterMovesets\Zombies"
set "TARGETS[4]=ReplicatedStorage\CharacterMovesets\Terminators"
set "TARGETS[5]=Server\game\misc\pursuitBridge.luau"
set "TARGETS[6]=Server\game\misc\pursuitBridge"
set "TARGETS[7]=Server\game\misc\danteAnimDebug.server.luau"
set "TARGETS[8]=StarterGui\client\danteAnimDebug.client.luau"
set "TARGETS[9]=StarterGui\client\danteDebug.client.luau"
set "TARGETS[10]=StarterGui\client\pursuitMovementGuard.client.luau"
set "TARGETS[11]=StarterGui\client\pursuitAnimateClient.client.luau"

for /L %%I in (0,1,11) do (
    set "TARGET=!TARGETS[%%I]!"
    if exist "!TARGET!" (
        set "SAFE=!TARGET:\=_!"
        xcopy /E /I /Y /Q "!TARGET!" "%BAKDIR%\!SAFE!" >nul 2>&1
        rd /S /Q "!TARGET!" >nul 2>&1
        if exist "!TARGET!" del /F /Q "!TARGET!" >nul 2>&1
        if not exist "!TARGET!" (
            echo   [OK]   BORRADO: !TARGET!
            echo [%time%] BORRADO: !TARGET! >> "%LOG%"
            set /A BORRADOS+=1
        ) else (
            echo   [FAIL] no se pudo borrar: !TARGET!
            echo [%time%] FALLO: !TARGET! >> "%LOG%"
            set /A FALLADOS+=1
        )
    ) else (
        echo   [--]   ya no existe: !TARGET!
    )
)

echo.
echo ==================================================================
echo  Resumen: %BORRADOS% borrados, %FALLADOS% fallidos.
echo  Respaldo en: %BAKDIR%
echo  Log: %LOG%
echo.
echo  NO SE BORRAN (Dante nativo los sigue usando):
echo    StarterGui\GameModules (AnimHandler, DamageModule, HitboxModule)
echo    Server\game\misc\danteAnimator.server.luau
echo    Server\game\abilities\dante.luau
echo    abilityBasics\dante (init, quickSwing, wingbeat)
echo.
echo  SI COPIASTE A MANO EN STUDIO, BORRA AHI TAMBIEN:
echo   1. ReplicatedStorage.CharacterMovesets (carpeta entera)
echo   2. ReplicatedStorage.pursuitWorld
echo   3. ServerScriptService.game.misc.pursuitBridge
echo      (ModuleScript o carpeta)
echo   4. ServerScriptService.game.misc.danteAnimDebug
echo   5. StarterGui.client: danteAnimDebug, danteDebug,
echo      pursuitMovementGuard, pursuitAnimateClient
echo   6. Dante dummy en ReplicatedStorage.dummies.selection
echo      (el TD crea sus dummies solo)
echo   7. Guarda y PRUEBA: elegir a Dante, camina, E Quick Swing,
echo      Q Wingbeat, botones del HUD.
echo ==================================================================
echo.
pause
endlocal
