# GUIA SESIÓN 21 — "Dante no puede saltar" (FIX COMPLETO)

> **Qué se arregló**: Dante caminaba y corría bien, pero el salto normal no
> funcionaba (solo "saltaba" spameando la tecla junto a un borde). Esta
> sesión arregló SOLO el salto, sin tocar el movimiento que ya funciona.

---

## 1. La causa raíz (verificada en código)

Cuando el EXE te golpea con un stun, el juego hace esto en el servidor:

```
stunning.luau (applyStunEffectsToCharacter):
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0      -- ← el salto muere aquí
```

Cuando el stun **termina**, el juego solo restaura `AutoRotate`. Las dos
velocidades las tiene que restaurar otro. El restaurador oficial del TD
(cliente) solo reacciona a **cambios** de los atributos `canJump` /
`jumpPower`… que no cambian al terminar un stun. Y el respaldo que hicimos
en la Sesión 18 tenía un defecto de carrera:

- El **guard cliente** (0.5 s) restauraba el `WalkSpeed` antes.
- El **hook servidor** (0.25 s tras el tag, más replicación) llegaba, veía
  `WalkSpeed > 0` (ya arreglado por el cliente)… **y saltaba TODA la
  restauración, incluido el JumpPower**.

Resultado: `WalkPower` bien (por eso caminaba y corría), `JumpPower = 0`
para siempre → **no salta**. El "spameo junto al borde" funciona porque el
cooldown de salto del TD re-chequea cosas al aterrizar y las caídas por el
borde pasan por otro estado del Humanoid (Freefall) que no está bloqueado.

## 2. Los 3 fixes (defensa en profundidad, 4 archivos)

| # | Archivo | Qué hace |
|---|---|---|
| 1 | `Server/game/misc/pursuitBridge/pursuitCharacter.luau` + `Server/game/misc/pursuitBridge.luau` (ambas ediciones) | **Fix de raíz (servidor)**: tras un stun, el `WalkSpeed` y el `JumpPower` se restauran de forma **INDEPENDIENTE** (ya no importan las carreras). El salto se restaura con el valor oficial (`stats.jumpPower`: 60, o 75 en mapas OM) y re-afirma `UseJumpPower = true`. |
| 2 | `StarterGui/client/pursuitMovementGuard.client.luau` | **Red de seguridad (cliente)**: si el *estado* de salto (`HumanoidStateType.Jumping`) quedó deshabilitado sin razón legítima (con suelo bajo los pies, sin knockback activo, sin congelado del juego), lo re-habilita Y repara un `canJump = false` huérfano. Respeta los bloqueos legítimos: en el aire (cooldown de aterrizaje), durante knockback, estados downed/stunned/etc. |
| 3 | `StarterGui/client/secondary/intro/init.luau` | **Prevención**: el desfile de dummies del intro ya no muere si un personaje no tiene dummy TD (busca con `FindFirstChild` + se salta, en vez de lanzar error), y los tips tienen respaldo genérico. Un error ahí podía dejar `canJump = false` toda la ronda. |

## 3. Instalación (2 minutos)

Aplicá los 4 archivos del zip en las rutas de siempre (los otros archivos
del zip son documentación):

1. `StarterGui/client/secondary/intro/init.luau` (cliente)
2. `StarterGui/client/pursuitMovementGuard.client.luau` (cliente)
3. `Server/game/misc/pursuitBridge/pursuitCharacter.luau` (servidor — edición carpeta de 7 módulos)
4. `Server/game/misc/pursuitBridge.luau` (servidor — edición archivo único; si usás la carpeta, este no cambia nada pero va igual para que no se desincronicen)

> Si tenés la edición CARPETA (`pursuitBridge/` con módulos): aplicá 3 y 4
> igual — el juego usa la carpeta; el archivo único queda de respaldo
> sincronizado. Si tenés la edición ARCHIVO ÚNICO: aplicá solo 4 (y 1-2).

**Rollback**: revertí esos 4 archivos y listo. Nada más cambió.

## 4. Cómo verificar (test de aceptación)

| # | Prueba | Éxito |
|---|---|---|
| 1 | Elegí a Dante, empezá la ronda y saltá normal (Espacio / botón A) | Salta todas las veces que quieras, sin spamear |
| 2 | Dejá que el EXE te stunee (su M1) y esperá a que termine el stun | Al terminar, caminás Y saltás de nuevo. En consola puede aparecer: `[PursuitCore] Post-stun de Dante: JumpPower restaurado a 60` |
| 3 | Recibí un knockback (martillo, etc.) | Durante el knockback NO saltás (correcto), justo después sí |
| 4 | Pantalla de intro | Los dummies desfilan igual; si sale `[PursuitCore] intro: sin dummy de selección para 'dante'` es inofensivo (el dummy provisionado perdió la carrera de replicación, la ronda ya NO se afecta) |

## 5. Qué NO se tocó (por diseño)

- El movimiento (S17/S18): intacto — ya funcionaba.
- Los movesets de Dante (Quick Swing / Wingbeat): intactos.
- El cooldown de salto del TD (1.8 s tras aterrizar): sigue igual para
  todos los personajes; las capas 1-2 solo curan estados que quedaban
  atascados, no cambian el diseño.
- El InputControl copiado de PursuitCore (su propio cooldown de 1.5 s):
  sigue conviviendo con el del TD como hasta ahora (ambos terminan
  re-habilitando el salto).

## 6. Si algo sigue fallando

Copia al chat la línea de diagnóstico que imprime el guardián cada 5 s
mientras intentes saltar:

```
[PursuitCore] Diagnóstico de teclado de ...: WalkSpeed=.. | JumpPower=.. | ...
```

Con `JumpPower=0` visible ahí, la causa es otro writer que puso el 0 (ya lo
cazaríamos igual). Con `JumpPower=60` pero sin saltar, el culpable es el
estado `Jumping` y el aviso `estado de salto (Jumping) deshabilitado sin
razón legítima -> re-habilitado` te dirá que la capa 2 lo está curando.
