# GUÍA SESIÓN 24 — Los 2 botones de salto: disparador por input crudo + anti-destructor

**Fecha:** 2026-12-24 · **Archivo modificado:** `StarterGui/client/pursuitMovementGuard.client.luau` (1 solo archivo; el zip también incluye `default.luau` del S22 por si no lo aplicaste)

---

## Tu sospecha era correcta: SÍ hay 2 botones de salto

Me preguntaste por qué había 2 botones de salto y si el InputControl era el
problema. **Sí — y ahora está confirmado en código:**

1. **Botón NATIVO de Roblox** (`TouchGui > TouchControlFrame > JumpButton`,
   el que tu propio TD estiliza en `default.setCustomJumpButton`). Este habla
   con el ControlModule → Humanoid del proxy. **Este funciona.**
2. **Botón del InputControl COPIADO de PursuitCore** (vive en el `GameGUI`).
   En el juego original, el InputControl es el sistema de controles COMPLETO
   (`CharModule` lo clona al Backpack de cada jugador). En TU juego, ese
   sistema ejecuta su salto contra el Humanoid que **no** maneja la física
   del proxy → **FIRMA C: la señal se dispara pero el impulso muere**.

El problema mortal del S23: nuestro ejecutor de rescate solo escuchaba la
señal `humanoid.Jumping` del proxy. Si presionabas el botón del InputControl,
esa señal **nunca llegaba** → el rescate ni se enteraba del intento. Por eso
"aún seguía pasando" aunque el rescate estuviera perfecto.

## El fix S24 (3 piezas, todas en el guardián)

### a) DISPARADOR POR INPUT CRUDO
Ya no dependemos de que la señal del Humanoid llegue viva. **Espacio** (PC),
**ButtonA** (gamepad) y el **botón táctil NATIVO** registran el intento
directamente (`UserInputService.InputBegan`):
- Espacio/ButtonA: respeta `gameProcessed` (escribir "espacio" en el chat no
  cuenta como intento de saltar).
- Botón nativo: verifica por posición que el toque cayó DENTRO del JumpButton.
- Las 6 compuertas siguen decidiendo (downed/stunned/dead/knocked/grabbed/
  ragdolled, anclado, knockback, congelado por intro, vida, JumpPower): el
  input crudo no salta por encima de ningún estado legítimo del juego.

### b) RESCATE ANTI-DESTRUCTOR
Si algo destruye nuestro LinearVelocity de rescate antes del despegue (un
ghost que lo mata cada frame), se **re-crea** mientras el intento viva
(ventana 0.9 s, re-creación mínimo cada 0.12 s, máximo 1 boost simultáneo).
Si el personaje despega de verdad (suelo = aire, o velY ≥ 5 por sí mismo o
por un trampolín), el intento se cierra — **imposible vuelo gratis**.

### c) OCULTADOR DEL 2º BOTÓN
Para personajes pursuit, el guardián **oculta cualquier botón "de salto"
ajeno** (nombre o texto que diga `jump`/`salto`) que NO sea el nativo.
Consola: `2do botón de salto DETECTADO y ocultado...` con el nombre exacto
del culpable y su padre. El botón nativo queda intacto (verificado por su
ruta `TouchGui>TouchControlFrame`). Además imprime UNA VEZ el inventario
completo de botones del GameGUI (si el duplicado tiene un nombre raro que no
matchea, el log lo nombra y lo agrego al filtro en la próxima sesión).
Frecuencia: barrido inmediato al morph, cada 0.5 s en reposo, y **cada frame
durante 1 s** si el InputControl insiste en re-mostrar su botón.

## Verificación (Golden Rule 6 — testeado por código, sin que toques nada)

- **luau-compile:** OK (guard + default).
- **Harness principal** (39/39): disparador crudo Space/ButtonA/táctil con
  la señal del Humanoid **muerta** (el escenario exacto del botón del
  InputControl); las 6 compuertas bloquean el input crudo igual que a la
  señal; chat-espacio ignorado; toque fuera del botón ignorado; botón alien
  ocultado y nativo intacto; Drop/Ability del GameGUI sin tocar;
  re-mostrado re-ocultado; **más TODA la regresión S23** (ghost que re-clava
  velY=0 → despega igual 60; stats.jumpPower 75; sin stacking; cooldown;
  TD nativo intacto; Freefall; attachment reutilizado; cero errores).
- **Stress adversarial** (11/11): **30 saltos consecutivos contra el ghost
  destructor (destruye el boost al 70% de los frames): 30/30 despegaron**;
  martilleo de botón (60 presses/s): máx 1 boost, despega; ghost re-mostrando
  el botón alien cada 3 frames por 5 s: oculto siempre, nativo jamás tocado;
  Space sostenido expira tranquilo; TouchGui desmontado y reconstruido;
  stats faltante; cero errores internos.
- **5 rondas consecutivas de AMBOS suites: 10/10 VERDE.**
- El testing cazó 3 bugs reales en el camino: leak de tags entre escenarios
  del harness (la vieja lección S18), el modo rápido del ocultador que se
  rendía tras UN barrido limpio, y el stripper de tipos del harness.

## Instalación

1. Studio → tu juego → **StarterGui → client**.
2. Reemplaza `pursuitMovementGuard.client.luau` con el del zip (acumulativo:
   S18 + S21 + S21c + S22 + S23 + S24).
3. `default.luau`: **solo si no aplicaste el zip S22** (es el mismo archivo
   de esa sesión — `pursuitcore` en `keepJumpActive`). Si ya lo aplicaste,
   no lo toques.

## Test de aceptación (2 minutos)

1. Selecciona a Dante. **Ahora debe verse UN solo botón de salto** (el
   nativo, abajo a la derecha). Si en consola aparece `2do botón de salto
   DETECTADO y ocultado`, ahí está el nombre del duplicado.
2. **Presiona Espacio (o el botón nativo): Dante DESPEGA**, aunque presiones
   rápido, aunque algo mate el impulso, 10 veces seguidas.
3. Si llegaras a presionar el botón del InputControl (en el caso raro que
   sobreviva): igual despega — el intento se registra por input crudo ANTES
   de que su sistema muera.
4. TD nativos: idénticos a siempre (el guardián ni corre para ellos).
5. Tras EXE/stun/downed/revive: el salto sigue funcionando.

## Si algo sigue fallando

Pega en el chat lo que diga la consola con `[PursuitCore]` (el aviso
`RESCATADO`/`RE-CREADO`/`2do botón DETECTADO` nombra exactamente qué pasó),
o el reporte F8 del danteDebug. Con el input crudo + anti-destructor, para
que el salto SIGA fallando el InputControl tendría que desactivar el
ControlModule Y anclar el HRP — y ambos casos ya quedan nombrados en consola
por los guardianes S17/S18.
