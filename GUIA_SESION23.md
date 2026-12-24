# GUÍA SESIÓN 23 — El salto de Dante: la receta COMPLETA del trampolín

**Fecha:** 2026-12-24 · **Archivo modificado:** `StarterGui/client/pursuitMovementGuard.client.luau` (1 solo archivo)

---

## Qué pasó con el fix de la Sesión 22 (honestidad técnica)

El S22 tenía DOS capas: (1) `pursuitcore` en `keepJumpActive` (default.luau) y
(2) un ejecutor que escribía el impulso UNA sola vez. Tus capturas posteriores
seguían mostrando **FIRMA C** ("el estado entró pero el impulso se canceló,
vel Y máx = 0.0") y **sin rastro del aviso "RESCATADO"** en consola.

El barrido completo de esta sesión descubrió algo que **invalida la teoría
central del S22**: los personajes TD nativos (knuckles, amy) tienen
`keepJumpActive = false` — o sea, `SetJumpCooldown` les apaga el estado Jumping
en el mismo frame **Y AUN ASÍ SALTAN NORMAL**. Lo verifiqué con una simulación
de frames (transcripción 1:1 de los escritores del repo): el impulso nativo se
aplica AL ENTRAR al estado, ANTES del apagado. Conclusión: el apagado
same-frame **no era el asesino**.

## El asesino real (lo que el barrido + simulación sí demostraron)

Un escritor que re-clava la velocidad Y a 0 **DESPUÉS** del impulso, y que solo
corre para personajes pursuit. Los tres diferenciadores de Dante que no están
en el repo (viven en tu Studio):

1. **El InputControl copiado** (`ReplicatedStorage.CharacterMovesets.InputControl`,
   clonado a su Backpack por `deployInputControl`) — es del juego de origen
   PursuitCore y nunca lo hemos podido leer.
2. **Los CharacterScripts embebidos en su rig** (clonados por
   `applyCharacterScripts` dentro del rig R15).
3. El segundo Humanoid del rig soldado al ensamble.

No podemos editar código que no vemos. **Pero podemos ganarle el pulso con
física** — y este juego ya nos enseñó cómo.

## La prueba definitiva: el trampolín que SÍ funciona

El trampolín (`objects.luau`, fix "trampolín en suelo") tiene EXACTAMENTE el
mismo bug documentado y lo resuelve con una receta de **3 pasos**:

1. `LinearVelocity` **PERSISTENTE** (con `MaxAxesForce` alto) — la física lo
   re-aplica cada frame, así que gana contra cualquier escritura de velocidad.
2. `ChangeState(Freefall)` — suelta el pin de Running.
3. Escritura inmediata — arranca el despegue en ese mismo frame.

El S22 solo hacía los pasos 2 y 3. **Le faltaba el 1** — y una escritura de un
solo frame se la come cualquier escritor al frame siguiente.

## El fix S23 (1 archivo, dentro del ejecutor de salto del guardián)

Cuando la señal de salto se dispara y no hay despegue físico (FIRMA C), el
rescate ahora hace la receta completa:

- Crea `LinearVelocity` "PursuitJumpRescue" en el HRP: solo eje Y,
  `MaxAxesForce = (0, 100000, 0)`, `VectorVelocity = (0, JumpPower, 0)`.
- Vida corta: **0.18 s** (~11 frames) y se destruye solo — imposible dejar
  "vuelo gratis". En cuanto hay despegue real la física normal toma el control.
- Sigue escribiendo el impulso inmediato + `ChangeState(Freefall)` como antes.
- Nuevo blindaje: si `AssemblyLinearVelocity` (o su `.Y`) no es legible por
  cualquier causa, el ejecutor NO muere con error — reintenta al siguiente
  Heartbeat mientras la señal viva (un error ahí mataría todos los rescates
  futuros; fue un hallazgo real del harness de estrés).
- Todo lo demás queda igual: compuertas (downed/stunned/dead/knocked/grabbed/
  ragdolled, anclado, knockback, intro congelado, vida, JumpPower), cooldown
  0.4 s, una sola señal por intento, **TD nativos intactos**.

El S22 ya puso `pursuitcore` en `keepJumpActive` — ese archivo NO cambia esta
vez (no hace daño: mantiene el cooldown 1.8 s por la rama de aterrizaje).

## Verificación (Golden Rule 6 — probado una y otra vez, como pediste)

- **luau-compile:** OK.
- **Harness principal** (scripts/s23_harness.py, ejecuta el guard REAL con
  mocks Roblox): **18/18** — escritor fantasma que re-clava velY=0 cada frame
  y el salto DESPEGA igual (60 studs/s durante la ventana del constraint);
  constraint destruido tras 0.18 s (sin vuelo infinito); sin stacking;
  stats.jumpPower 75 respetado; las 6 compuertas legítimas siguen bloqueando;
  TD nativo intacto; salto sano no rescata; señal vieja descartada; Freefall
  llamado; attachment reutilizado; cero errores internos.
- **Harness de estrés adversarial** (scripts/s23_stress.py): **8/8** —
  fantasma que DESTRUYE el constraint cada frame (auto-sanación al siguiente
  intento), **30 saltos consecutivos contra el fantasma: 30/30 despegaron**,
  martilleo de botón (máx. 1 constraint simultáneo, despega), fantasma que
  re-clava estado Running, vida del constraint acotada.
- **5 rondas consecutivas de ambos harness: 10/10 VERDE.**
- El propio proceso de testing cazó y corrigió 2 bugs reales: el
  `lastJumpRescue` frágil del S22 (ya documentado) y la nueva defensa
  velocidad-ilegible.

## Instalación

1. Abre Studio → tu juego → **StarterGui → client**.
2. Reemplaza `pursuitMovementGuard.client.luau` con el de este zip
   (es acumulativo: incluye S18 + S21 + S21c + S22 + S23).
3. (El `default.luau` del zip S22 queda como está — esta sesión no lo toca.)

## Test de aceptación (2 minutos en Studio)

1. Selecciona a Dante, espera el morph completo.
2. **Presiona Espacio: Dante debe DESPEGARSE del suelo** — con o sin el
   escritor fantasma matando la velocidad, el constraint lo levanta.
3. Sáltalo 10 veces seguidas: todas deben despegar.
4. Mira la consola (F9): si el impulso nativo ya funciona solo, NO aparece
   nada (el rescate es respaldo). Si el fantasma sigue matando la velocidad,
   verás: `salto de <tú> RESCATADO con impulso persistente...` — y el salto
   funciona IGUAL.
5. TD nativos (Sonic, Amy, quien sea): saltan exactamente igual que siempre.
6. Tras EXE/stun/downed/revive: el salto sigue funcionando.

## Si algo sigue fallando

El aviso `RESCATADO con impulso persistente` + el panel del danteDebug
(F8 para el reporte) me dan el estado completo. Pero con el constraint
persistente, para que el salto SIGA fallando algo tendría que destruir el
constraint O anclar el HRP — y ambos casos quedan nombrados en consola.
