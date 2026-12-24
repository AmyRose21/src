# GUIA SESIÓN 21C — El downed mataba a Dante (y el isDead pegado mataba el salto)

> **Qué pasó esta vez**: el crash de la sesión 21b ya no está (tu captura lo
> confirma — el error cambió). El análisis completo de TODA la cadena (vida,
> downed, muerte, respawn y salto del TD) encontró las dos causas raíz
> reales. **Tu observación del isDead fue la pista clave.**

---

## 1. Qué estaba pasando (la cadena completa)

Cuando el EXE te deja en 0, el juego no te mata: te baja a estado **downed**
(herido en el suelo, sangrando). El problema era nuestro espejo de vida:

```
EXE golpea → vida TD llega a 0
  → downed.server: health.Value = 0   ← PRIMERO
                     blood.Value = 300 ← DESPUÉS (la "vida" del downed)
  → [BUG] Nuestro healthBridge reaccionaba al PRIMER cambio:
          espejo = health(0) + temporal(0) = 0
  → proxy.Health = 0 → ¡EL HUMANOIDE MUERE AL ENTRAR EN DOWNED!
  → Roblox lo respawnea = "el humanoid se resetea" que veías
```

Los personajes TD nativos **no tienen espejo** — por eso ellos quedan
downed en el piso sin morir. Nuestro puente hacía a Dante el único mortal a
mitad del downed.

**Y el salto**: en la ventana donde `health=0` y `blood=0` a la vez, el
`downed.luau` del cliente marcaba `stats.isDead = true`… y nadie lo limpiaba
tras el respawn. Con ese atributo pegado, el sistema de movimiento **nunca
más re-aplica el jumpPower** y el cooldown de salto del TD **nunca
re-habilita el estado Jumping**. Resultado exacto: suena el salto, el gesto
se dispara, pero el motor físico nunca despega. Para siempre.

## 2. Los fixes (4 archivos)

| # | Archivo | Qué hace |
|---|---|---|
| 1 | `pursuitBridge/healthBridge.luau` + `pursuitBridge.luau` (ambas ediciones) | **El proxy ya no muere en el downed.** (a) El espejo cuenta `blood` como vida cuando `health=0` (downed = la sangre ES tu vida, como un TD nativo). (b) Guardia de ventana: si el espejo daría 0 justo cuando entrás al downed (el juego escribe health=0 y blood=300 en el mismo instante), NO escribe el 0 prematuro — re-lee 0.2 s después. (c) Ahora escucha `blood.Changed`: el desangrado baja el espejo y la muerte real (sangre en 0) sí dispara la muerte legítima. Las muertes reales del juego (fin de ronda) siguen fluyendo igual que antes. |
| 2 | `pursuitMovementGuard.client.luau` | (a) Cubre el punto ciego `UseJumpPower=false` (si algo lo apagaba, el JumpPower=60 era un espejismo — el humanoide saltaba según JumpHeight=0). (b) Limpia `stats.isDead/isDowned/isStunned` pegados en true cuando la vida real es >0 y no hay estado legítimo — con aviso en consola. Respeta muerte real, congelado del intro y tags legítimos. |
| 3 | `default.luau` | El infinite yield de tu captura: el sistema de inclinación esperaba una carpeta `torso` que el rig R15 de Dante no tiene — para siempre. Ahora tiene timeout de 5 s y sale limpio (es cosmético). |

## 3. Instalación (2 minutos)

Aplicá los 4 archivos del zip **encima** de la sesión 21b (es acumulativo):

1. `Server/game/misc/pursuitBridge/healthBridge.luau` (edición CARPETA)
2. `Server/game/misc/pursuitBridge.luau` (edición ARCHIVO ÚNICO)
3. `StarterGui/client/pursuitMovementGuard.client.luau`
4. `StarterGui/client/default.luau`

## 4. Cómo verificar (test de aceptación)

| # | Prueba | Éxito |
|---|---|---|
| 1 | Elegir a Dante y que el EXE te deje en 0 | Dante queda **DOWNED en el piso** (no muere, no se respawnea, no "se resetea") |
| 2 | Estando downed | La barra de sangre baja sola (el espejo sigue a blood) |
| 3 | Desangrarse del todo | Recién ahí muere y respawnea (muerte legítima) |
| 4 | Ser revivido por un compañero | Volvés a caminar **y saltar** normalmente |
| 5 | Saltar repetidamente tras todo eso | Si había un flag pegado, consola: `Guardián de movimiento (cliente): atributos de estado pegados... limpiados` y el salto vuelve |
| 6 | Consola | Ya NO aparece `Infinite yield possible ... WaitForChild("torso")` |

## 5. Rollback

Revertí los 4 archivos y volvés al estado actual (Dante muriendo al downed).

## 6. Qué NO cambió

- El flujo de muertes reales (fin de ronda, kill del juego) sigue idéntico.
- Los personajes TD nativos no tocan nada de esto (el espejo para ellos
  sigue siendo un no-op silencioso).
- El fix del crash (21b) y el del intro (21) siguen intactos.
