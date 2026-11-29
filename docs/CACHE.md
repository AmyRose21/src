# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub)

> PURPOSE: Security cache so any future chat/session instantly knows where
> everything lives and what it does. MUST be updated on every work session
> (Golden Rule 5). ALWAYS include this file in the delivery zip.
> Last updated: 2026-11-30 (Session 4b — HOTFIX V4: hardened boot + pcall
> shield + diagnostics, after user reported "game won't start" with V3)

---

## 1. PROJECT OVERVIEW

- **Game**: Sonic.EXE-style survival horror round game (Roblox).
- **Repo**: https://github.com/AmyRose21/src (owner: AmyRose21)
- **Rojo project file**: `GuardiaSoulHub.project.json` (maps only a SUBSET;
  the bulk of Server/ and StarterGui/ is synced by other means — user has
  another setup in Studio. Top-level `Server/*.server.luau` effect scripts
  have no visible mapping).
- **Code comments**: Spanish. User speaks Spanish; replies in Spanish, but
  CACHE.md and LEARNING.md are in English (user request). They live in
  `docs/` of the repo (user uploads them from the zips).
- **Default branch**: `main`. GitHub API rate-limits from sandbox: use
  `git clone --depth 50`.
- **Indentation styles in repo**: MOST files use TABS; `rounds.luau` uses
  8-SPACES; `ChaosEmeralds.server.luau` had a mixed remote-listener section
  (4/8 spaces). NOTE: the edit toolchain expands tabs to 8 spaces when
  writing — recover with `unexpand -t 8 --first-only` (see LEARNING.md S4).
- **Rojo mapping (`GuardiaSoulHub.project.json`) covers ONLY**: ServerScriptService
  HammerGuardServer + modules/HammerGuardService + game/SoulLog;
  StarterPlayerScripts HammerGuardClient + GUIHub_v3; StarterGui/client/SoulLogClient.
  **`Server/game/rounds.luau` and ALL of mapMechanics are NOT in the project** —
  the user syncs them into Studio by other means (manual). Never assume the
  repo layout == their live Studio tree; ask the Output for ground truth.
- **`Server/game/init.server.luau`** = tiny bootstrap: pcall-requires every
  ModuleScript among `script:GetDescendants()` (its own children, not siblings).
- **`rounds.luau` is a ModuleScript** and SELF-STARTS the game at first require:
  line ~1265 `task.spawn(rounds.startIntermissionLoop)` (V4 adds a boot print
  right before it). It is required by MANY scripts (kafBlackout, actions,
  corpses, hitReg, solo, debug, GrabServer, ChaosEmeralds...). If the rounds
  module body ever fails at require time, the whole game stops starting —
  that's why class/location of `rounds` (ModuleScript under game folder) is
  critical when the user pastes files.

## 2. DIRECTORY MAP (quick locator)

| Path | What it is |
|---|---|
| `Server/Main/` | Legacy init. `Hitbox.luau` = tiny raycast wrapper (NOT the real hitbox system). `init.server.luau` = leftover dev handler ('Xiangling') — nil-check + spam issues (Session 2 finding, still unfixed). |
| `Server/game/rounds.luau` | Round loop, red-ring spawner (every 30s: secured +1 / randomized +5, asset `ServerStorage.assets["red ring"]`), match end, Final Escape. **V3: spawner now skips slots tagged `EmeraldSlotOccupied`.** |
| `Server/game/mapMechanics/ChaosEmeralds.server.luau` | **Chaos Emeralds system V4** (see §7). Hardened boot (waitFor+timeouts, dormant-return if missing), pcall-shielded handlers, server-Touched collection, ring-slot replacement, orbit clones, super form, throw-back. |
| `docs/APLICAR_V4.md` | Spanish step-by-step application guide for the user (class/location checklist, boot print verification, rollback switch). |
| `Server/EmeraldPulseEffect.server.luau` | Decorative pulsing auras for emeralds (expects children `PulsingAura` + `ChaosEmerald` per model; watches workspace.ChildAdded). |
| `Server/game/misc/hitReg.server.luau` | Melee M1 hit registration (client remote, validated: cooldown 0.3s, ranges 13/15/17, desyncMargin 30 + no LOS — Session 2 finding, still unfixed). |
| `Server/game/abilities/` | One file per character + thiefAbilities/thiefHelpers/SpellThief (stolen-ability system). |
| `Server/game/stunning.luau` | Stun/damage/knockback engine. `ExeIframeBlocks`, `MirrorDecoyDamage`. |
| `Server/game/actions.server.luau` | Actions remote handlers incl. `ringCollected` (red-ring curse: hallucinations + 20s DoT; validates name=="red ring" + ≤12 studs). |
| `Server/game/maps.luau` | `maps.get(true)` → current map INSTANCE (finds by name in workspace game.currentMap); `maps.getName()` → name string. Map instance `.Name` = map name (test zone detect via lowercase "test"). |
| `StarterGui/client/secondary/objects.luau` | Client map objects: springs, rings. Wires "red ring" models via scan + `DescendantAdded` (rings folder AND whole map) → restored/re-parented rings get re-wired automatically. |
| `StarterGui/client/HitboxDebugger.client.luau` | DEBUG visualizer firing real hitReg (Session 2 finding #1; neutralized by meta.json Disabled:true). |
| `docs/` | *.bak backups, LEEME notes, CACHE.md, LEARNING.md. |

## 3. CORE ARCHITECTURE FACTS

- **Remotes** (`ReplicatedStorage.remotes`): abilities, actions, hitReg,
  morphs, gameStats, expressions, headRotation, blink, replication, infect,
  abilityCooldowns, movement, playerSounds, unreliableReplication.
- **State = CollectionService TAGS** on character Models: `exe`, `decoy`,
  `in-game`, `iframes`, `invincibility`, `dead`, `downed`, `stunned`,
  `blocking`, `team1/2`, `alive`, `survivor`, `Super`, per-char tags
  (sonic, shadow, amy, sally*, fiona, whisper, tangle, metalsonic...).
  Attributes: `EpitaphActive`, `IsAmyPrime`, `IsSuperForm`, `Collected`,
  `DamageDealtReduced`, `HammerOrientation`.
- **displayPlayers** (ReplicatedStorage): per-player stat folders
  (shieldHealth, evasionMeter, stunned, ping, cooldowns/...).
- **`_G.` globals**: `LogGameEvent` (GameLogger), `globalEmeraldsCollected`
  (emerald counter — now properly reset on round start/end),
  `CastCustomLoadoutSpell`, `GetPlayerProxy` (Studio dummies).
- **Red ring flow**: rounds.luau spawner clones `assets["red ring"]` INTO
  spawn point Parts (folders `map.default.rings.secured` / `.randomized`);
  client Touched → `actions:FireServer("ringCollected", model)` → server
  validates + applies curse. Rings are "red ring" MODELS whose main part
  color distinguishes curse-red (255,0,0) vs gold (255,176,0).

## 4. HITBOX AUDIT (Session 2) — STILL-OPEN FINDINGS

| # | Severity | Where | Issue |
|---|---|---|---|
| 1 | MEDIUM | `HitboxDebugger.client.luau:133` | Fires real hitReg (safe while Disabled:true). |
| 2 | MEDIUM-LOW | `hitReg.server.luau:792` | desyncMargin 30, no LOS raycast. |
| 3 | LOW | `Server/Main/init.server.luau` | No nil checks + no cooldown ('Xiangling'). |
| 4 | LOW | `Airstrike/Jet/Bomb.luau:82` | Deprecated `.connect`. |
| 7 | INFO | spindash/charge/choke/push | Pure .Touched tunneling (hammer has sweep fix others lack). |

## 5. CURRENT STATE / PENDING

- **APPLIED BY USER**: DiagnosticoEscudo removed (commit "bn"); docs
  uploaded + binaries deleted (commit "ewe").
- **VERIFICATION TOOLCHAIN (NEW, S4b)**: official Luau binaries persisted at
  `/home/z/my-project/scripts/bin/` (luau, luau-compile, luau-analyze, luau-ast),
  downloaded from
  `https://github.com/luau-lang/luau/releases/latest/download/luau-ubuntu.zip`.
  Syntax verification = `./scripts/bin/luau-compile --binary <file> > /dev/null;
  echo $?` (0 = parses clean) + `python3 scripts/luau_check.py <file>`.
  The python block-checker alone is NOT enough (it passed a hypothetical
  one-line bracket corruption by luck of global balance; the official parser
  is the authority).
- **DELIVERED SESSION 4b (awaiting user test)**: V4 hotfix — both files
  re-verified with official compiler (exit 0). V3 was ALSO syntactically
  clean; the "game won't start" report could not be reproduced statically
  (see diagnosis log below), so V4 adds self-diagnostics instead of a
  blind "fix".
- **Session 4b diagnosis log**: user applied V3 → game wouldn't start →
  suspected rounds, then emeralds. Both audited: rounds diff = 2 nil-safe
  tag checks inside the 30s spawner loop (+whitespace); emeralds diff =
  fully audited, nothing runs at boot except header (identical requires to
  original) + 3 event connects. Definition order of all new locals verified.
  No busy loops (every while has task.wait). Conclusion: most likely a
  Studio-side application issue (wrong class/location or swapped paste),
  or a place-file structural difference only visible in their Output.
  V4 makes every failure mode VISIBLE via `[ChaosEmeralds]` warns/prints.
- **OPEN QUESTIONS for user**: (a) emerald counter is server-wide pooled —
  whoever takes the 7th transforms; now ALSO scatters when the 7th taker
  can't transform — confirm this is the intended design. (b) amy/sally/
  fiona/vanilla still CANNOT transform (no super visuals defined for them)
  — whisper/tangle now CAN (E10 fix). Confirm.
- Still unfixed: Session 2 hitbox findings (§4), EmeraldPulseEffect polling
  perf (E7, harmless).

## 6. HOW TO REPO-FETCH (Golden Rule 1)

```bash
cd /home/z/my-project && rm -rf src_repo && \
git clone --depth 50 https://github.com/AmyRose21/src.git src_repo
```
Compare `git log --oneline` with the commit list above to detect user-side
changes (Golden Rule 3: only re-analyze recently changed files or files
previously modified by me).

## 7. CHAOS EMERALDS SYSTEM — V4 (Session 4b, current)

### V4 hardening (on top of V3, same game logic)
- **Boot**: `waitFor(parent, name, timeout)` for global/signals/roundStarted/
  roundEnded/game/maps/soundEffects/replication/rounds/remotes/actions.
  Missing piece → explicit `[ChaosEmeralds] ARRANQUE: falta 'X'` warn +
  script goes DORMANT (top-level `if ... then return end`), game unaffected.
- **pcall shield**: roundStarted + roundEnded (bodies extracted to
  `onRoundStarted`/`onRoundEnded` local functions), actionsRemote
  OnServerEvent, emerald Touched callbacks, orbit Heartbeat, spawner thread
  body, ring-respawn task.delay body. All failures surface as
  `[ChaosEmeralds] ERROR en ... (ignorado)` warns.
- **Boot prints**: `[ChaosEmeralds] V4 listo — handlers conectados...` at
  end of script; `[rounds] módulo cargado OK — arrancando intermission loop`
  in rounds.luau right before its self-start.
- Kill-switch for the user: `ENABLE_ROOM_MECHANIC = false` (~line 67).

### Flow (V3 logic, unchanged in V4)
1. **roundStarted**: resets emerald state, `_G.globalEmeraldsCollected=0`,
   slot state (E2 fixed). `ENABLE_ROOM_MECHANIC=true`, `SPAWN_CHANCE=1` →
   always active; announces "THE CHAOS EMERALDS HAVE APPEARED!" at 25s.
2. **Spawn** (5s after start, one at a time, SPAWN_DELAY=5s between):
   `spawnEmerald()` picks a slot via `getRingSlots` (ring slots randomized
   + secured + map's emeraldSpawns if any, excluding occupied) and
   `pickSlot` (random avoiding last SLOT_MEMORY_SIZE=3 slots; Test Zone
   maps — name contains "test" — may repeat). DESTROYS ring models in the
   chosen spawn point, tags it `EmeraldSlotOccupied`, clones the emerald
   asset, `hardenWorldEmerald(clone, anchored=true, collide=false)`
   (CanQuery=false ALL parts → never breaks spatial queries = the old
   "hitbox de red" bug; CanTouch only primary + PulsingAura; welds the
   rest; anchors primary), parents to workspace, arms server Touched,
   proximity sound.
3. **Collection**: SERVER-SIDE Touched on primary + PulsingAura (nested
   model walk-up to a real player) → `tryCollect` (validates: real
   registered emerald [activeWorldEmeralds set], name in EMERALD_NAMES,
   not exe/minion/dead/downed, alive tag, ≤20 studs) → `collectEmerald`
   (destroys world emerald instantly [anti-physics-desync], counter++,
   sound, orbit visual clone with inert physics, log) → `releaseSlot`
   (untags; after RING_RESPAWN_DELAY=10s clones a fresh "red ring" back
   into the slot if round active + slot free; secured offset +1 /
   randomized +5).
4. **7th collected**: if collector canTransform (shadow/rouge/tails/cream/
   blaze/knuckles/silver/metalsonic/eggman/**whisper/tangle**/sonic — E10
   fixed) → everyone's orbit clones destroyed → 7 absorb clones →
   `triggerSuperForm` (freeze, anim markers "No music"/"Super", per-char
   recolor + FX + music, WalkSpeed 36). If NOT eligible →
   `scatterAllOrbitEmeralds(pos)`: destroy all orbit clones, counter=0,
   7 fresh emeralds thrown into the world.
5. **Super form ends** (death/round conditions): FX cleanup, counter=0,
   `spawnThrownEmeralds(deathPos)` — 7 NEW emeralds with safe physics
   (collide=true only primary, CanQuery=false), random velocities,
   re-armed Touched (the OLD throw-back code was DEAD — clones were
   destroyed before scatter could run; V2 fixed by spawning fresh ones).
6. **roundEnded**: destroy spawned emeralds + any emerald-named workspace
   children, reset counters + slots.

### Key internals
- Helpers: `resolvePrimary`, `hardenWorldEmerald(emerald, anchored,
  collide)`, `armEmeraldTouch`, `releaseSlot`, `getRingSlots`,
  `isTestZone`, `pickSlot`, `spawnThrownEmeralds`,
  `scatterAllOrbitEmeralds`, `resetSlotState`.
- State: `occupiedSlots` (slot→true), `emeraldSlotOf` (emerald→slot),
  `activeWorldEmeralds` (real-emerald registry = E1 anti-exploit),
  `recentSlots` (anti-repeat), forward-declared `tryCollect`
  (circular with collectEmerald).
- Remote `emeraldCollected` kept as hardened fallback only (validates
  Model + activeWorldEmeralds membership; warns on foreign instances).
- Spawner loop: retries every SPAWN_DELAY when all slots occupied; warns
  + sleeps if map has zero slots (never spawned).
- Bugs fixed this session: E1 (exploit: remote destroyed arbitrary models
  / orbit-clone griefing), E2 (counter leaked across rounds), E3 (no
  client detector existed → server Touched), E4 (dup fiona branch), E5
  (whisper/tangle/fiona missing in Stopped fallback), E6 (`p.Velocity`
  deprecated), E9 (dead throw-back code), E10 (whisper/tangle excluded
  from canTransform), plus the historical net-hitbox bug (CanQuery=false
  everywhere + immediate destroy + never weld world objects to players).
