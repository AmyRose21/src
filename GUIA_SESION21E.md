# GUÍA SESIÓN 21E — Sistema DEBUG de Dante (el panel que explica el salto)

> **Contexto**: la muerte ya está arreglada (21d ✔). El salto de Dante sigue
> fallando, y en 4 sesiones cada fix encontró un culpable DISTINTO (canJump
> huérfano → JumpPower=0 post-stun → isDead pegado + UseJumpPower). En vez de
> un 5º fix a ciegas: **un sistema debug que te dice EN VIVO qué compuerta
> está roja**. Vos lo mirás, me lo pasás, y el culpable queda nombrado.

---

## 1. Qué es

`StarterGui/client/danteDebug.client.luau` — un diagnóstico en vivo del
salto de Dante:

- **100% SOLO LECTURA**: jamás escribe en el Humanoid, en stats ni en nada.
  No puede romper el juego ni "ayudar" a saltar — solo **explica**.
- **Panel HUD** (arriba-izquierda, arrastrable): aparece SOLO con Dante.
  Veredicto grande — `SALTO OK` (verde) / `SALTO BLOQUEADO` (rojo) — y las
  **13 compuertas** del salto con OK/XX y el valor real de cada una.
- **Culpable nombrado**: debajo de la lista, `>>> CULPABLE: <compuerta>
  (<valor real>)` — la primera compuerta que falla.
- **Log de eventos** con hora: cada salto intentado, cada despegue real,
  cada cambio de canJump/isDead/JumpPower, knockbacks, muertes. Todo con el
  prefijo `[DANTE-DEBUG]` en consola.
- **Detección automática del caso "suena pero no salta"**: se disparó la
  señal de salto, las 13 compuertas están OK, y 1 segundo sin despegar →
  **imprime el reporte completo solo** (máx. 1 cada 3 s).

## 2. Las 13 compuertas (el orden real del juego)

| # | Compuerta | Bug histórico que tapó |
|---|---|---|
| 1 | Vida > 0 | muerte (regla de oro 21d) |
| 2 | Sin tag legítimo (downed/stunned/dead/knocked/grabbed/ragdolled) | — (legítimos: informan, no culpan) |
| 3 | Cuerpo sin anclar | tortura/Requiem (legítimo) |
| 4 | stats.canMove ≠ false | congelado de intro (legítimo) |
| 5 | stats.isDead = false | **S21c** (el que mataba el salto para siempre) |
| 6 | stats.isDowned = false | S21c |
| 7 | stats.isStunned = false | S21c |
| 8 | UseJumpPower = true | **S21c** (punto ciego del JumpPower) |
| 9 | JumpPower > 0 | **S21b** (stun del EXE sin restaurar) |
| 10 | stats.canJump = true | **S21** (intro muerto antes de cerrar) |
| 11 | Estado Jumping habilitado | cooldown 1.8 s del TD |
| 12 | En suelo + sin knockback | knockback legítimo (temporal) |
| 13 | De pie (PlatformStand/Sit) | S17 |

## 3. Instalación (1 minuto)

1. Copiá `StarterGui/client/danteDebug.client.luau` a tu proyecto (misma
   ruta). En Rojo: el `GuardiaSoulHub.project.json` del zip ya lo mapea.
2. No hay paso 2. No requiere nada, no lo requiere nadie.

## 4. Cómo usarlo (el test que necesito de vos)

1. Elegí a Dante y entrá a la ronda → el panel aparece arriba-izquierda
   (si estorba: **F9** lo oculta/muestra; se puede arrastrar).
2. **Probá saltar** con todo sano → debe decir `SALTO OK` y en consola
   `[DANTE-DEBUG] Salto intentado` + `DESPEGUE: salto real ✔`.
3. **Reproducí el bug del salto** (lo que sea que hacés cuando falla:
   que te golpee el EXE, quedar downed, revive, etc.).
4. Mirá el panel: la compuerta roja con el `>>> CULPABLE` es la respuesta.
5. **Presioná F8** (o esperá el reporte automático) y **pegame lo que
   imprimió la consola** — con eso el culpable queda nombrado y el fix es
   directo, sin adivinar.

> Tip: si preferís el panel chico, arrastralo a una esquina; el reporte F8
> siempre sale completo en consola con el prefijo `[DANTE-DEBUG]`.

## 5. Qué NO hace

- No arregla nada por sí solo (es solo lectura — esa es la idea).
- No aparece con personajes TD normales (solo tag `pursuitcore`).
- No modifica el mapeo de teclas: F9/F8 son solo lectura de teclas, no
  interceptan el juego (F9 además abre la consola de Roblox: normal).

## 6. Rollback

Borrás `danteDebug.client.luau` (y quitás su línea del project.json si usás
Rojo). Nada más — ningún sistema depende de él.
