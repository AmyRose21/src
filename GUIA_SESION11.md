# Guía de instalación — Estándar PursuitCore + Dante (Sesión 11)

Objetivo: que **Dante** (y cada futuro personaje PursuitCore) viva en TD con
**su rig R15 nativo intacto**, sea **seleccionable** en el carrusel y traiga
**su sistema FacialExpressions** — sin que el protector anti-R15
(RigStabilizer) lo destroce y sin que el TD genere conflictos con él.

Regla de oro de la arquitectura (heredada de la Sesión 10, sin cambios):
**el avatar del jugador es el proxy de física invisible; el rig anidado de
Dante es el cuerpo visible, anclado por soldadura al HRP del avatar.** La
única vida real sigue siendo `displayPlayers.<jugador>.health`.

---

## 1. Archivos NUEVOS (copiar a Studio, respetando las rutas)

### `ServerScriptService/game/misc/pursuitBridge/` (7 ModuleScripts)

| Archivo | Qué hace |
|---|---|
| `pursuitStandard.luau` | **EL ESTÁNDAR "Personajes de PursuitCore"**: registro (dante + futuros), detección (`tag "pursuitcore"` o nombre), `prepareProxy()` (prepara el avatar sin destruir nada, sin RigBuffer, sin bucle estabilizador) y `findPursuitRig()`. |
| `pursuitCharacter.luau` | El attach completo al morph: encuentra el rig anidado, **lo suelda al HRP del avatar** (nunca más flota), lo posiciona, configura su Humanoid como el CharModule original, crea Hurtbox + UsernameLabel, clona los CharacterScripts DENTRO del rig, despliega el InputControl al Backpack y conecta todos los puentes. |
| `pursuitHost.luau` | Compatibilidad: crea si-falta `ReplicatedStorage.Remotes` (capital R) con MakeHitbox/DealDamage/LocalVisual/etc., `GameData` (RoundType="Classic"), `Teams.Terminator/Users`, `workspace.Players.Users/...`, y `PlayerGui.LobbyGUI` (SelectedUser/SelectedTermi/Device). Incluye el **validador servidor de DealDamage** (anti-spam 0.25s, rango 25, hitbox descendiente del atacante, daño 0..10000) y el servidor de **MakeHitbox** (parte soldada al HRP del atacante, autodestruída a los 3s). |
| `healthBridge.luau` | Espejo de vida: `displayPlayers.health` (verdad) ⇄ `Humanoid.Health` (espejo). Si un módulo PursuitCore copiado hace `Humanoid:TakeDamage`, el delta se reinyecta por la señal `pursuitDamageRequested` → hitReg aplica la cadena oficial (evasión→escudo→temporal→vida + heridas + flash). Anti-bucle con `__tdMirrorBusy` + máx 6 eventos por golpe. Se conecta a TODOS los morphs (en TD puro es un no-op silencioso). |
| `statsProvider.luau` | Construye `player.Character.Stats` (Cooldowns por movimiento, StunTime, IFrames, Sprinting, CanSprintToggle, DamageSpeed, Carry ObjectValue, TotalDamage, Variables/InSpectator) + atributos Humanoid (DamageMult=1, DamageAdd=0, Downs=1, Downed, InChase). Puentes bidireccionales: tag `stunned` ⇄ `Stats.StunTime`, tag `iframes` ⇒ `Stats.IFrames`. |
| `faceBridge.luau` | **El sistema FacialExpressions del TD**: tabla desde el ModuleScript `FacialExpressions` del contenedor (o la tabla embebida del registro). Daño ⇒ cara `Hurt` 3s ⇒ reversa `Downs>0 → Neutral`, `Downs==0 → LastLife`. Primer downed ⇒ `Downs 1→0`. Muerte (isDead/vida 0) ⇒ cara `Dead` permanente. Al attach ⇒ `Neutral`. |
| `rigAdapter.luau` | Consultas cruzadas de partes R6⇄R15 (`Torso→UpperTorso+LowerTorso`…), `findCorePart` recursivo (rigs anidados) y `loadAnimation` tolerante con override `<rig>.Animations` (como AnimHandler). |

### `ServerScriptService/ProfileFolder/DataManager.luau`
Stub de la economía perdida: `Profiles={}` + `AwardPointsAndXP` no-op. Los
GameModules copiados hacen `require(...ProfileFolder.DataManager)` al cargar;
sin esto mueren en el require. (Nunca lo portamos real: el TD usa su propio
dataStorage.)

### `StarterGui/client/abilities/abilityBasics/dante/init.luau`
Stub del router: existe para que `require(script["dante"])` no falle. Dante
NO usa botones de habilidad del TD (ver §4).

## 2. Archivos MODIFICADOS (5)

| Archivo | Cambio |
|---|---|
| `Server/global/RigConverter.server.luau` | **EL BYPASS ANTI-R15**: carga `pursuitStandard` si-falta; el listener de morphs y `stabilizeRigPhysics` detectan personaje PursuitCore ⇒ `prepareProxy()` en vez de estabilizar/destruir. El rig R15 queda **tal cual**. |
| `Server/game/morphs.server.luau` | `dante` en `characterNames` (whitelist + tag); resolución case-insensitive del modelo (`"Dante"` vs `"dante"`); `dante` en `outlaikIsDumb` (HipHeight 1.75 del proxy); bloque final: para TODOS los morphs `healthBridge` + `LobbyGUI`, y para PursuitCore `pursuitCharacter.attach()`. |
| `Server/game/misc/hitReg.server.luau` | Señal `pursuitDamageRequested` (si-falta) + listener que aplica la MISMA cadena que executeHit: evasión→escudo→temporal→vida + heridas + `setHurtFrame` + `hitAnimation`. |
| `StarterGui/client/dataStorage.luau` | `dante` en `characters.names` (findCurrentCharacter) y `characters.survivors` (carrusel); `characters.dante = { -0.2, 16, 6, 30 }` (fiel: Walk 16/Run 30); `animations.dante` (placeholders 0); `abilityIcons.danteQuickSwing/danteWingbeat` (IDs oficiales del juego de origen). |
| `StarterGui/client/healthbars/shortcuts.luau` | `characterInfo.dante` (iconos Quick Swing/Wingbeat en la barra). |
| `StarterGui/client/abilities/abilityBasics/init.luau` | Dispatch `elseif v4 == "dante" then return`. |

## 3. Checklist de Studio (lo que el juego NO puede crear por ti)

1. **Modelo de Dante** en `ServerStorage.characters`, nombrado `Dante` (o
   `dante` — la resolución es case-insensitive). Estructura = tu captura:
   `Dante (contenedor) → FacialExpressions (ModuleScript con tu tabla de 4
   caras) + StarterCharacter (Model con Humanoid R15, Tail/Wings/Face/
   FuelAttach/Weapon)`. Opcional: `CharacterScripts` (carpeta con los scripts
   de animación del original — se clonan DENTRO del rig).
2. **Dummy de selección**: un modelo del rig en `ReplicatedPlayer.dummies`
   (la carpeta donde están los `<nombre> dummy`). El carrusel lo lista por
   `characters.survivors` y el in-round lo clona como `<tag> dummy`.
3. **`workspace.game.characterInfo`**: entrada para el muro del lobby
   (opcional, solo visual).
4. **Movimientos**: copia de TU copia de PursuitCore en Studio:
   - `ReplicatedStorage.CharacterMovesets.Users.Dante/` (Quick Swing, Wingbeat…).
   - `ReplicatedStorage.CharacterMovesets.InputControl` (carpeta completa).
   - `ReplicatedStorage.GameModules/` (DamageModule, HitboxModule, AnimHandler,
     FacialExpressionsModule…).
5. **Parche de 1 línea** en el InputControl copiado
   (`InputControl/init.client.luau`, línea ~9):
   ```lua
   -- antes:
   teammovesets = game.ReplicatedStorage.CharacterMovesets:FindFirstChild(char.Parent.Name)
   -- después:
   teammovesets = game.ReplicatedStorage.CharacterMovesets:FindFirstChild(char:GetAttribute("PursuitTeam") or char.Parent.Name)
   ```
   (El puente fija `PursuitTeam="Users"` antes de clonarlo al Backpack.)
6. **RemoteEvent `ServerRemote`** dentro del InputControl copiado (el original
   se perdió con el dump): créalo vacío — el validador REAL ahora es el
   DealDamage del pursuitHost; el OnClientEvent del ServerRemote simplemente
   no se dispara y el InputControl sigue funcionando con su gating propio.

## 4. Decisiones de diseño (por qué es así)

- **Dante no usa el HUD de habilidades del TD.** Sus movimientos vienen del
  InputControl copiado (su UI original, con sus Keybinds/Iconos/Debounce y
  gating por `Stats.Cooldowns`/`StunTime`). El stub `abilityBasics/dante`
  existe solo para que el router no falle al hacer `require(script["dante"])`.
- **El proxy (avatar) no se anima**: queda invisible y sin Animate; el rig
  visible lo animan los CharScripts copiados (parented al rig, su contexto
  original). `animations.dante` quedó en 0 a propósito — si quieres animar el
  dummy de selección o el proxy, rellena con IDs de tu copia.
- **El validador DealDamage es nuestra reconstrucción** (el servidor original
  se perdió con el dump): rango+anti-spam+tags+descendencia. Nunca confiamos
  en el número de daño del cliente sin clampear (0..10000).
- **Quick Swing / Wingbeat** (fiel a `CharacterDescriptions`): Quick Swing
  golpea con hitbox MakeHitbox (3,6,6 @ 1 stud, rango 10) y DealDamage 20;
  cooldown 22s. Wingbeat: 20/30 (el moveset original gestiona la reducción
  de 10s al acertar). El *daño* entra por la cadena oficial del TD.

## 5. Pruebas de aceptación (en orden)

1. **Selección**: el carrusel muestra DANTE; al seleccionarlo (Space/click),
   en consola del servidor debe aparecer `[PursuitCore] Dante attach completo`.
2. **Anti-R15**: el rig se ve completo (nada invisible/encogido), se mueve
   contigo y NO aparece `[RigStabilizer]: Fix aplicado a …` para Dante — en
   su lugar `[PursuitCore] Proxy preparado para …`.
3. **Caras**: quítale vida con el explorador (`displayPlayers.<tu>.health`
   a 60): cara `Hurt` 3s ⇒ `Neutral`. Vuelve a herirlo y dale downed
   (`isDowned`): `Downs` pasa a 0 y la próxima reversa muestra `LastLife`.
   A 0 ⇒ `Dead` permanente.
4. **Dano TD → Dante**: un EXE M1 a Dante: la barra del HUD baja, el espejo
   `Humanoid.Health` baja igual, cara `Hurt`, un solo decremento por golpe.
5. **Dano PursuitCore → EXE** (con los movesets copiados): Quick Swing/Wingbeat
   cerca de un EXE: su `displayPlayers.health` baja UNA vez por la cadena
   oficial (evasión→escudo→temporal→vida) + heridas visibles + flash.
6. **Stun cruzado**: stunea el TD a Dante ⇒ `Stats.StunTime > 0` visible en el
   explorador y su InputControl se niega a activar movimientos.
7. **Sin conflicto**: juega una ronda completa con Amy y Dante en la misma
   partida; ambos mueren/reviven; la consola sin errores rojos.

## 6. Rollback

Cada pieza es independiente. Orden de desactivación:
1. Comenta el bloque `[NUEVO: PUENTE PURSUITCORE]` de `morphs.server.luau`
   (todo vuelve al estado exacto anterior: sin puente, sin dante).
2. Comenta el bloque `do … end` `[NUEVO: PUENTE PURSUITCORE]` al final de
   `hitReg.server.luau`.
3. Comenta el bloque `[ESTANDAR PURSUITCORE]` de `RigConverter.server.luau`.
No quedan estados híbridos: el TD nunca dejó de ser el dueño de la vida.

## 7. Límites conocidos (honestos)

- El **servidor** de PursuitCore se perdió con el dump (31 stubs): el
  validador DealDamage/MakeHitbox de pursuitHost es nuestra reconstrucción,
  no el original.
- Los **IDs de animación** del proxy/dummy y el **ServerRemote** original no
  vienen en el dump; se documentó cómo rellenarlos desde tu copia.
- La economía (`DataManager` real, `ProfileFolder`, skins) NO se porta; el
  stub existe solo para que los módulos carguen.
- `Downs` empieza en 1 (el TD tiene 1 down por vida); si algún futuro
  PursuitCore trae más downs, ajusta el atributo en `statsProvider.attach`.
- Si el usuario nombra el modelo distinto a `Dante/dante` en
  `ServerStorage.characters`, el morph lo rechaza (case-insensitive solo).
