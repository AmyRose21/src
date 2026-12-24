# Guía de instalación — Sesión 18: "El golpe del clón congela a Dante para siempre"

## 1. Qué estaba pasando de verdad (causa raíz, verificada en código)

Tu observación fue la llave del diagnóstico: **el clón te EMPUJA cuando te
golpea, pero las teclas no te mueven**. Eso descarta de raíz lo del "anchor"
(si estuviera anclado, NADA lo movería) y confirma que la física está viva.
Lo que pasa es exactamente esto:

1. Cuando el EXE (o su clón) te golpea con stun, `stunning.luau` te pone
   **WalkSpeed=0 y JumpPower=0** (y un watcher lo re-aplica cada 0.1 s
   mientras dura el stun).
2. Cuando el stun TERMINA, el servidor solo te devuelve `AutoRotate` —
   **la velocidad la tiene que restaurar el CLIENTE** (movement.luau
   reaccionando al atributo `stats.isStunned`). Esa cadena es la que se
   corta para personajes pursuit → **WalkSpeed queda en 0 PARA SIEMPRE**.
3. Con WalkSpeed=0, el "forzador de velocidad" del propio juego te CLAVA en
   el piso cada frame… pero **cede mientras detecta el LinearVelocity del
   knockback** (el empujón del golpe). Por eso: el clón te empuja, las
   teclas no. Tu intuición era correcta: **SÍ tiene que ver con los hits**.

Respuesta directa a tu pregunta: no es un anchor, no es un error de hitbox,
no le falta velocidad base — es la **velocidad que queda en 0 después de un
golpe con stun y nadie la devuelve**.

## 2. Qué se corrige (2 capas nuevas; las de la Sesión 17 siguen intactas)

**Capa A — Guardián de movimiento en el CLIENTE (archivo nuevo):**
`StarterGui/client/pursuitMovementGuard.client.luau` — script INDEPENDIENTE
(no depende del animator ni de nada: sobrevive a cualquier cadena cortada).
Cada 0.5 s, solo para personajes con tag "pursuitcore":
- WalkSpeed/JumpPower en 0 sin estado legítimo → restaura (usa tu
  `stats.walkingSpeed`/`jumpPower`, default 16/60).
- PlatformStand / Sit atascados → libera al instante.
- **Controles**: si presionás WASD y el Humanoid no recibe dirección → el
  ControlModule fue apagado por algo (sospechoso: tu copia de
  `CharacterMovesets.InputControl`) → lo REACTIVA y avisa en consola.
- Respeta TODOS los estados legítimos: stunned, downed, dead, knocked,
  grabbed, ragdolled, el congelado del intro (canMove) y anclajes a
  propósito (tortura/Requiem/KingCrimson).

**Capa B — Hook post-stun en el SERVIDOR (el puente, AMBAS ediciones):**
`pursuitBridge.luau` (ModuleScript único) y
`pursuitBridge/pursuitCharacter.luau` (edición carpeta): en el instante en
que el tag "stunned" se quita, si no hay estado legítimo → WalkSpeed=
`config.walkSpeed` (16) y JumpPower=60. Instantáneo, y no interfiere con el
intro (ese congelado usa canMove del cliente, nunca este tag).

Además el "Diagnóstico de movimiento" de los 3 s ahora muestra JumpPower y
la lista de tags, y hay un **"Diagnóstico de teclado"** nuevo que se imprime
cada 5 s mientras intentes moverte sin poder — esa línea nombra al culpable.

## 3. Instalación (3 archivos)

Aplicá SOLO estos 3 archivos (los demás no cambiaron desde la Sesión 17 —
si no aplicaste ese zip, aplicalo primero, pero el fix de movimiento de
esta sesión NO lo necesita):

1. `StarterGui/client/pursuitMovementGuard.client.luau` — **NUEVO
   LocalScript** (crealo en esa ruta con ese nombre exacto y pegá el
   contenido; en Rojo: `.client.luau` = LocalScript).
2. `Server/game/misc/pursuitBridge.luau` — reemplaza el ModuleScript único
   (si usás la carpeta, igual aplicá este: el cargador de S13 prefiere el
   ModuleScript).
3. `Server/game/misc/pursuitBridge/pursuitCharacter.luau` — solo si usás la
   edición carpeta (por si acaso, aplicalo también: es la misma corrección).

## 4. Prueba de aceptación (en orden)

1. **Arrancá y seleccioná a Dante**: a los ~3 s aparece la línea
   "Diagnóstico de movimiento de Dante: WalkSpeed=16.0 | JumpPower=…" con
   tags. Movete: camina; Shift: corre a 30.
2. **LA prueba de esta sesión**: dejá que el EXE o su clón GOLPEEN a Dante
   (con stun). Cuando pase el aturdimiento, **debe volver a caminar en
   menos de 1 segundo**. En consola puede aparecer:
   "[PursuitCore] Post-stun de Dante: WalkSpeed restaurado…" (servidor)
   y/o "…WalkSpeed estaba en 0 sin estado legítimo -> restaurado…" (cliente).
3. Golpealo varias veces seguidas: mientras dure el stun no se mueve
   (normal, como cualquier personaje), pero al terminar SIEMPRE recupera.
4. Si alguna vez volviera a quedarse quieto apretando teclas: cada 5 s se
   imprime "Diagnóstico de teclado de …" con TODO el estado — **copiame esa
   línea** y el culpable queda identificado al instante.
5. Si aparece "ControlModule REACTIVADO (estaba DESACTIVADO…)": tu copia de
   `ReplicatedStorage.CharacterMovesets.InputControl` está desactivando los
   controles — buscale un `GetControls():Disable()` (o similar) y
   comentalo; decime y lo miramos juntos (esa copia nunca llegó al repo).

## 5. Si TODAVÍA no se puede mover (protocolo)

Copiame: (a) la línea de "Diagnóstico de movimiento" (a los 3 s), (b) la
línea de "Diagnóstico de teclado" (cada 5 s mientras apretás teclas), y (c)
cualquier warn con "[PursuitCore]". Con (b) el estado completo del
personaje queda a la vista: velocidad, dirección recibida, controles
activos, PlatformStand, tags — ya no queda casi nada que no se vea.

## 6. Rollback

- Archivo nuevo: borralo y listo (capa A desaparece sola).
- Capa B: es el bloque `-- [SESION 18] RESTAURACIÓN POST-STUN` dentro del
  attach del puente (ambas ediciones) — comentalo o revertí el archivo
  completo desde GitHub (commit 2319aba) y volvé a aplicar el zip de la
  Sesión 17 para sus parches.
