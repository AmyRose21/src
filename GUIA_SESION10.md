# Guía de instalación — Puente PursuitCore x TD (Sesión 10)

Objetivo: que personajes PursuitCore (rig R15 tipo **Dante**, con
`FacialExpressions`, movesets y barra de vida por `Humanoid`) coexistan
con personajes TD (rig R6 tipo **Amy**, vida en `displayPlayers.health`)
sin que el juego confunda los sistemas. **Regla de oro: la única vida
real es la del TD (`displayPlayers.health`); el `Humanoid` es un espejo
de solo lectura.**

---

## 1. Archivos nuevos (ya creados, copiar a Studio)

Carpeta: `ServerScriptService/game/misc/pursuitBridge/` (los 5 son
**ModuleScript**):

| Archivo | Rol |
|---|---|
| `healthBridge.luau` | Puente de vida: NumberValue TD ⇄ espejo Humanoid; captura `TakeDamage` de movesets y lo reinyecta por la vía del TD. Flag `__tdMirrorBusy` anti-bucle + contador máx 6 eventos/golpe. |
| `statsProvider.luau` | Crea `Model.Stats` que los movesets exigen (Cooldowns por habilidad, StunTime, IFrames, Sprinting+CanSprintToggle, Variables). Bridge de tags: `stunned` ⇄ `Stats.StunTime` vía `stun.ApplyStun` real. |
| `faceBridge.luau` | Sistema de caras del TD (que no lo tenía): escucha `displayPlayers.health` y tu tabla `FacialExpressions` — `Neutral` / `LastLife` (≤35% vida) / `Dead` (tag dead) / `Hurt` 3s al recibir golpe. |
| `rigAdapter.luau` | Consultas cruzadas de partes R6⇄R15 (`Torso→UpperTorso+LowerTorso`…) + `loadAnimation` tolerante a ambos rigs. Nunca convierte el modelo. |
| `pursuitHost.luau` | Orquestador: crea los 6 remotes compat si faltan (`Remotes.DealDamage` etc. con patrón si-falta de `joined.server.luau`), `SelectedUser`, `RoundType="Classic"`, **validador servidor de DealDamage** (rango 25 + anti-spam 0.25s + reinyección), y attach/detach por jugador. |

Carga: automática — `game/init.server.luau` requiere todos los
ModuleScripts descendientes. No toques nada ahí.

## 2. Parches en archivos existentes (ya aplicados, solo verificar en Studio)

1. **`morphs.server.luau`**
   - Arriba (línea ~23): require de `pursuitHost` + tabla `PURSUIT_CHARACTERS = { ["dante"] = "Dante" }`.
   - Dentro del handler del morph, tras `createDisplayFolder(player, characterName)`: `if PURSUIT_CHARACTERS[characterName] then pursuitHost.attach(player, ...)`.
   - Para cada personaje PursuitCore nuevo que añadas: una entrada más en `PURSUIT_CHARACTERS` y el modelo/moveset correspondiente en `ReplicatedStorage.CharacterMovesets.Users`.
2. **`hitReg.server.luau`**
   - Arriba (línea ~26): señal `pursuitDamageRequested` (BindableEvent, si-falta en `global/signals`).
   - Al final: listener que recorre la **misma cadena** que `executeHit`: evasion → escudo → temporalHealth → health + heridas visuales + `setHurtFrame`. Cero lógica nueva inventada.

## 3. Qué necesita el personaje PursuitCore en Studio (checklist Dante)

- [ ] `Model` raíz con `Humanoid` + `Face` (Decal dentro, como el original).
- [ ] `FacialExpressions` (ModuleScript) con la tabla que ya tienes:
      Neutral `137540087908659`, Hurt `128334068133310`, LastLife `85872897193123`, Dead `77979373176987`.
- [ ] Sus animaciones: basta con que los `Animation` del moveset existan (los `WingbeatPrepare` etc. ya vienen en los scripts del moveset).
- [ ] Moveset copiado a `ReplicatedStorage.CharacterMovesets/Users/Dante/` (Wingbeat, Quick Swing, etc. del dump).
- [ ] El rig puede quedarse anidado (Model raíz → Model interno R15): `rigAdapter` busca con `FindFirstChild(..., true)`.

## 4. Por qué no se confunden los sistemas (mapa de qué toca quién)

| Concepto | PursuitCore ve | TD ve | Verdad |
|---|---|---|---|
| Vida | `Humanoid.Health` (espejo, `HealthChanged`) | `displayPlayers.health` | **NumberValue TD** |
| Muerte | `Health == 0` (espejo llega a 0) | tag `dead` + `isDead`, bleedout drena `blood` | **TD** |
| Dano PursuitCore → Amy | `TakeDamage` | nada directo: se reinyecta por la señal `pursuitDamageRequested` | 1 sola resta |
| Dano TD → Dante | `HealthChanged` espejo baja | `executeHit` normal | 1 sola resta |
| Caras | `FacialExpressionsModule` original | `faceBridge` (nuevo, solo personajes con `FacialExpressions`) | tabla `faces` tuya |
| Cooldowns | `Stats.Cooldowns` (provisionada) | `displayPlayers.cooldowns` (TD puro) | separados por origen |
| Stuns | `Stats.StunTime` | tag `stunned` + `ApplyStun` | puente bidireccional |
| IFrames | `Stats.IFrames` | tags `iframes`/`invincibility` | TD manda (solo lectura) |

Doble aplicación imposible: el validador `DealDamage` del host rechaza
todo lo que no venga de un personaje con `HasPursuitAdapter`, y el
espejo nunca acumula (flag `__tdMirrorBusy`).

## 5. Pruebas de aceptación (en orden)

1. **Espejo**: con Dante en partida, `workspace.Players` → editar
   `displayPlayers.<jugador>.health.Value` a mano en Studio: la barra
   del HUD TD y el `Humanoid.Health` deben moverse juntos.
2. **Dano PursuitCore → Amy**: activar una habilidad de Dante cerca de
   Amy: `health` de Amy baja **una vez**, heridas visibles aparecen,
   `setHurtFrame` (flash) se ve.
3. **Dano TD → Dante**: Amy golpea a Dante: `Humanoid` espejo baja junto
   al NumberValue; sin error en consola; a los 3s la cara pasa de `Hurt`
   a `Neutral` (o `LastLife` si ≤35%).
4. **Muerte**: llevar `health` de Dante a 0 → bleedout del TD (drena
   `blood`), cara `Dead`, ningún `Humanoid.Died` duplica nada.
5. **Stun cruzado**: stunear a Dante con arma TD → su moveset se
   interrumpe (`Stats.StunTime > 0` visible en el explorador).
6. **Bucle**: durante la prueba 2/3 no debe haber más de 6 escrituras
   del espejo por golpe (contador interno anti-bucle del healthBridge).

## 6. Rollback

Cada módulo es independiente: comentar la línea del require en
`morphs.server.luau` + el bloque `[NUEVO: PUENTE PURSUITCORE]` de
`hitReg` devuelve el juego al estado exacto anterior. No quedan estados
hibridos porque el TD nunca dejó de ser el amo de la vida.

## 7. Limitaciones conocidas (honestas)

- El validador **servidor** de PursuitCore se perdió con el dump
  (imposible guardar scripts de servidor con USI): el del host es
  nuestra reconstrucción (rango+anti-spam+tags), no el original.
- `SelectedUser`/`RoundType` se provisionan del lado servidor; si el
  cliente PursuitCore crea su propio `LobbyGUI`, ambos convergen al
  mismo valor — no hay conflicto.
- Las 2 skins/servidores de datos de PursuitCore (`DataManager`,
  `ProfileFolder`) no se portan: el TD usa su propio dataStorage.
