# GUIA SESION 28 — El impulso que nunca nace: espejismo de salto y constraints pin (fix universal)

**Fecha:** 25 de diciembre de 2026 · **Sesión:** 28 · **Archivos:** 2 (cliente)

> **Qué dijo tu captura (post-S27):**
> ```
> CONTEXTO: char='AmyRose_Dm0' clase=Model adapter=? tags=[] keepJumpActive-entra=false
> f01..f12  JMP en=1 jp=60 velY=-0.0 canJump=true suelo=si
> ```

## 1. Qué estableció tu captura

1. **`en=1` TODO el trazado** → el parche S27 funciona: ya NADIE apaga la
   compuerta Jumping... y el impulso sigue sin nacer. La compuerta nunca fue
   la asesina del impulso: hay un killer del frame 0.
2. **Estado `JMP` sostenido 283 ms+ con `jp=60`** → el motor ENTRÓ a Jumping
   pero aplicó impulso **CERO**. Con la compuerta abierta eso solo lo producen
   dos cosas:
   - **FIRMA F — Espejismo `UseJumpPower=false` + `JumpHeight=0`**: el motor
     salta por JumpHeight, no por JumpPower. Con JumpHeight=0, `jp=60` es un
     número muerto: señal ✓, estado ✓, física ✗. El trazador no lo veía
     porque **no leía esas propiedades** (punto ciego).
   - **FIRMA G — Constraint pin**: un `LinearVelocity`/`BodyVelocity` en el
     HRP con fuerza en Y y velocidad Y=0 clava la velocidad cada frame.
3. **Tu personaje sin `pursuitcore` ni adapter** → todo el guard S21-S27
   estaba **apagado para tu character** (cero líneas `[PursuitCore]` en tu
   consola). El bug no respeta tags; la protección tampoco debía.
4. **Pista de la rampa (tuya)**: con el impulso muerto, en llano el pin gana
   SIEMPRE; en pendiente + A/D el contacto parpadea un frame y el impulso
   escapa a veces → "solo en rampa, ocasionalmente" = exactamente esta firma.

**Sobre el HipHeight:** tu razonamiento era correcto — un hip mal se VE
(flotas o te entierras). No es el hip. Pero su "espejo invisible" sí puede
serlo: `UseJumpPower=false` + `JumpHeight=0` no se ve en el modelo y mata el
impulso dejando todo lo demás en verde. Por eso el nuevo trazador lo registra.

**Bug mío confesado:** en S27 usé `CollectionService` sin definirlo en
danteDebug — el pcall tragó el error, así que el `tags=[]` de tu captura no
era confiable. Corregido: ahora sí está definido (los tags reales se verán).

## 2. El fix (2 archivos)

### `danteDebug_S28.client.luau` — el instrumento que ve TODO
- Cada frame ahora registra: `useJP`, `jh` (JumpHeight), `hip`, `ws`
  (WalkSpeed), `anc` (HRP anclado) y `pinY` (constraints clavando Y).
- Dos firmas nuevas:
  - **FIRMA F** — espejismo: `useJP=false` o `jh=0` con la señal viva.
  - **FIRMA G** — constraint pin: `pinY=NombreDelConstraint` en el frame.
- El CONTEXTO ahora imprime `useJP/jh/hip/anc` del character.
- La próxima captura es **concluyente por sí sola**: distingue F de G de C.

### `pursuitMovementGuard_S28.client.luau` — el sanador universal
- **`healJumpMirage`** (nuevo, corre cada Heartbeat para CUALQUIER character
  del jugador, sin gate de tag): si `stats.canJump=true` y detecta
  `UseJumpPower=false + JumpHeight=0` → repara en vivo (`UseJumpPower=true` +
  JumpPower oficial de stats) con aviso `[PursuitCore] ... FIRMA F`.
- **Constraints pin**: durante un intento de salto vivo, desactiva
  `LinearVelocity`/`BodyVelocity` del HRP que claven Y=0 con fuerza en Y
  (aviso `FIRMA G`). Nunca toca el boost propio del guard ni el knockback.
- **Executor de salto sin gate de tag**: el rescate S23 (impulso trampolín)
  ya corre para cualquier character tuyo — el bug no respeta tags. Con una
  compuerta nueva de seguridad: si el estado Jumping está **deshabilitado**
  (cooldown legítimo 1.8 s del TD), el juego manda y NO se rescata.

## 3. Instalación (2 reemplazos)

1. `StarterGui → client → danteDebug` (LocalScript) → reemplaza con
   `danteDebug_S28.client.luau`.
2. `StarterGui → client → pursuitMovementGuard` (LocalScript) → reemplaza con
   `pursuitMovementGuard_S28.client.luau`.
3. (El `default.luau` del S27 NO cambia esta sesión.)

## 4. Verificación in-game (10 minutos)

1. **Con el personaje que fallaba**: 10 saltos en llano. Si estaba vivo el
   espejismo, verás en consola `[PursuitCore] ... ESPEJISMO DE SALTO reparado
   ... (FIRMA F)` UNA vez y el salto funciona.
2. **La rampa**: sube/camina en la rampa con A/D y spamea salto — debe saltar
   igual de confiable que en llano.
3. **TD nativo (Sonic/Amy)**: salta varias veces — el ritmo con cooldown de
   1.8 s tras aterrizar debe seguir IGUAL (no rescata durante el cooldown).
4. **Abilities Q/E/F, carry (G), downed/revive**: sin cambios.
5. Si aún falla: **captura la consola** — con las columnas nuevas
   (`useJP/jh/pinY`) la FIRMA dirá exactamente cuál de los dos killers es, o
   si es un tercero que ahora sí veremos.

## 5. Rollback

`git revert` del commit S28, o reemplaza los 2 archivos con los del zip S27.

## 6. Archivos

| Archivo (download/) | Qué es |
|---|---|
| `danteDebug_S28.client.luau` | Instrumento total: useJP/jh/hip/ws/anc/pinY por frame + firmas F y G |
| `pursuitMovementGuard_S28.client.luau` | Sanador universal: healJumpMirage + anti-pin + rescate sin gate (respeta cooldown TD) |
| `sesion28_impulso_cero.zip` | Ambos con estructura de carpetas |

Commits en el repo: `StarterGui/client/{danteDebug,pursuitMovementGuard}` (S28).
