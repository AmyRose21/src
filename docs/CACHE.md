# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub)

> PURPOSE: Security cache so any future chat/session instantly knows where
> everything lives and what it does. MUST be updated on every work session
> (Golden Rule 5). ALWAYS include this file in the delivery zip.
> Last updated: 2026-11-30 (Session 7 — fetched: user committed V5 as "ewe"
df3fd31 + "j" fb68d18; user reported "only 1 emerald appears, no more".
Root cause found & fixed in V6: nonexistent global 'emerald' in spawnEmerald
killed the spawner thread right after the 1st spawn when the asset has no
PrimaryPart. V6 delivered + full suite re-verified 5x)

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
- **Indentation**: MOST files TABS; `rounds.luau` uses 8-SPACES;
  ChaosEmeralds has mixed history (was tabs; V5's new blocks are tabs).
- **Rojo mapping covers ONLY**: SSS HammerGuardServer + modules + SoulLog;
  StarterPlayerScripts HammerGuardClient + GUIHub_v3; SoulLogClient.
  `Server/game/rounds.luau` and ALL of mapMechanics are NOT in the project —
  the user syncs them manually into Studio. Never assume repo layout ==
  live Studio tree; the Output is ground truth.
- **`Server/game/init.server.luau`** = tiny bootstrap: pcall-requires every
  ModuleScript among `script:GetDescendants()`.
- **`rounds.luau` is a ModuleScript** and SELF-STARTS at first require
  (line ~1263 `task.spawn(rounds.startIntermissionLoop)`; V4+ adds a boot
  print right before it). Required by MANY scripts — if its body fails at
  require time, the whole game stops starting.
- **Git history (Session 7 fetch)**: 66a6781 (initial) → 6547801 "bn"
  (DiagnosticoEscudo removed, S1 applied) → de1a7d2 "ewe" (root CACHE.md +
  LEARNING.md uploaded) → 5d8cc54 "." (docs/ uploaded) → 91ab0ba "ok" (V4
  game code, SPAWN_CHANCE=1) → **df3fd31 "ewe" + fb68d18 "j" (NEW in S7):
  USER COMMITTED V5 — ChaosEmeralds V5 (1792 lines, SPAWN_CHANCE=100,
  TEST_ZONE_TURBO, proximity collector, E1-E10), rounds.luau V5 (12 lines,
  HasTag API), docs/ updated (CACHE/LEARNING/APLICAR_V5) + docs/testing/
  (harness_mocks + driver_v5) all pushed. The V5 game code was correct
  EXCEPT for one latent bug that V6 fixes (see §7a).**

## 2. DIRECTORY MAP (quick locator)

| Path | What it is |
|---|---|
| `Server/Main/` | Legacy init. `Hitbox.luau` = tiny raycast wrapper (NOT the real hitbox system). `init.server.luau` = leftover dev handler ('Xiangling') — Session 2 finding, still unfixed. |
| `Server/game/rounds.luau` | Round loop, red-ring spawner (every 30s: secured +1 / randomized +5, asset `ServerStorage.assets["red ring"]`), match end, Final Escape. **V5: spawner skips slots tagged `EmeraldSlotOccupied` + boot print `[rounds] módulo cargado OK`.** |
| `Server/game/mapMechanics/ChaosEmeralds.server.luau` | **Chaos Emeralds system V5** (see §7). Hardened boot, pcall shields, server-Touched + PROXIMITY collection, ring-slot replacement, Test-Zone turbo, full Output diagnostics, orbit clones, super form, throw-back. |
| `docs/APLICAR_V5.md` | Spanish step-by-step application guide (class/location checklist, expected Output lines, kill-switches). |
| `docs/testing/` | **NEW S5**: full Roblox-API mock harness + integration test suite that runs the REAL V5 script headless with the official `luau` CLI (see §8). |
| `Server/EmeraldPulseEffect.server.luau` | Decorative pulsing auras for emeralds (expects children `PulsingAura` + `ChaosEmerald` per model; watches workspace.ChildAdded). Purely visual; harmless if absent. |
| `Server/game/maps.luau` | `maps.get(true)` → current map INSTANCE (finds by name in workspace.game.currentMap); `maps.getName()` → name string. Map instance `.Name` = map name. `rollRandom` respects `disabled`; **"test zone" is `disabled = true`** (line ~105) — only reachable via TEST_MAP override or manual enable. `TEST_MAP` at line ~282 (nil by default). |
| `Server/game/actions.server.luau` | Actions remote handlers incl. `ringCollected` (red-ring curse; validates name=="red ring" + ≤12 studs). |
| `Server/game/misc/hitReg.server.luau` | Melee M1 hit registration (Session 2 findings: desyncMargin 30 + no LOS — still unfixed). |
| `Server/game/abilities/` | One file per character + thiefAbilities/thiefHelpers/SpellThief. |
| `Server/admin/` | Admin commands + moderation GUI (modPanelOLD = legacy). |
| `StarterGui/client/` | Main client bundle (~40 modules wired via setter injection). |
| `StarterGui/client/secondary/objects.luau` | Client map objects: springs, rings. Re-wires re-parented rings via DescendantAdded — that's why the emerald ring-slot destroy/respawn is safe. |
| `docs/` | *.bak backups, LEEME notes, CACHE.md, LEARNING.md, APLICAR_*.md, testing/. |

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
- **displayPlayers** (ReplicatedStorage): per-player stat folders.
- **Debounces**: spindash 0.25s, charge 2s, hitReg global 0.3s.
- **IMPORTANT API style**: this repo calls service methods BOTH ways —
  `CollectionService:HasTag(inst, tag)` (colon, service) AND
  `instance:HasTag(tag)` (Instance method). Both are valid in Roblox.
- **Ring system structure** (per map): `map.default.rings.secured` /
  `rings.randomized` folders contain spawn-point Parts; the rounds spawner
  parents "red ring" models INTO those Parts (secured +1 Y, randomized +5 Y).
- **triggerSuperForm structure (CRITICAL, learned S5)**: the ORIGINAL code
  puts `if anim then anim:Destroy() end`, `humanoid.WalkSpeed = 36`,
  `JumpPower = 75`, the DEATH WATCHER task.spawn, the absorb-clone destroy
  and `orbitCenter:Destroy()` ALL INSIDE the `track.Stopped:Connect(...)`
  handler (indentation level 2 tabs, connect closes at "end)" 1 tab —
  original line 919). I.e. the unfreeze/watcher only run when the transform
  ANIMATION ENDS, not synchronously. The "Super" marker handler sets the
  Super tag + visuals + music; track.Stopped is the completion path.
- **`_G.` globals**: `LogGameEvent`, `globalEmeraldsCollected` (emerald
  counter — reset at round start AND end since V5/E2), `CastCustomLoadoutSpell`,
  `GetPlayerProxy`.

## 4. HITBOX AUDIT (Session 2) — FINDINGS (unchanged)

| # | Severity | Where | Issue |
|---|---|---|---|
| 1 | MEDIUM | `HitboxDebugger.client.luau:133` | Fires real `hitReg` — double-registers. Keep meta Disabled:true. |
| 2 | MEDIUM-LOW | `hitReg.server.luau:792` | desyncMargin 30 studs, no LOS. |
| 3 | LOW | `Server/Main/init.server.luau:15-18` | No nil checks + no cooldown ('Xiangling'). |
| 4 | LOW | `Airstrike/Jet/Bomb.luau:82` | Deprecated lowercase `.connect`. |
| 5 | TRIVIAL | `HitboxDebugger:20` | `lastHitTimes` unbounded growth. |
| 6 | TRIVIAL | `thiefHelpers.luau:331` | Bolt Touched conns rely on Debris cleanup. |
| 7 | INFO | spindash/charge/choke/push | Pure `.Touched` can tunnel; hammer throw has Heartbeat sweep fix. |

## 5. CURRENT STATE / PENDING

- **APPLIED BY USER**: DiagnosticoEscudo removed (commit "bn"); docs
  uploaded + binaries deleted ("ewe", "."); V4 game code ("ok" 91ab0ba);
  **V5 game code ("ewe" df3fd31 + "j" fb68d18) — CONFIRMED WORKING
  PARTIALLY: user sees the 1st emerald spawn (V5 mechanics live) but
  "solo vi que apareció 1, no aparecieron más esmeraldas".**
- **ROOT CAUSE (Session 7, FIXED in V6)**: in spawnEmerald() the line
  `local primary = emeraldClone.PrimaryPart or
  emerald:FindFirstChildWhichIsA("BasePart")` referenced a NONEXISTENT
  global `emerald` (the real local is `emeraldClone`; `emerald` is only a
  parameter name in OTHER functions). With assets that HAVE PrimaryPart
  the `or` short-circuits and nothing fails; with assets WITHOUT
  PrimaryPart (the user's real ServerStorage assets) it throws
  "attempt to index nil" — the outer pcall of the spawner thread catches
  it, the thread DIES, and only the 1st emerald (already parented before
  the error) ever appears. Reproduced in the harness (1/7 emeralds + the
  exact captured warn), fixed, and re-verified.
- **DELIVERED SESSION 7 (awaiting user test)**: Emeralds **V6** — same file
  as the committed V5 + 37 lines: (a) root-cause line fixed, (b) PrimaryPart
  auto-assigned to cloned emeralds (spawn + thrown relaunches), (c) spawner
  loop armored (each spawnEmerald in its own pcall + 10-consecutive-
  failure cap), (d) missing-asset names now removed from the queue in
  normal maps (no more infinite retry), (e) boot print says "V6 listo".
  Verified: luau-analyze 0 unknown-globals (was 1), repro test 7/7 (was
  1/7), full V6 suite ×5 runs ALL PASS.
- **VERIFICATION TOOLCHAIN**: official Luau binaries now PERSISTED at
  `/home/z/my-project/tools/` (luau, luau-analyze, luau-compile). If the
  sandbox wipes them: re-download
  `curl -sL -o luau.zip https://github.com/luau-lang/luau/releases/download/0.639/luau-ubuntu.zip && unzip luau.zip`.
  Syntax = `./tools/luau-compile --binary <file> > /dev/null; echo $?`
  (0 = clean). `luau-analyze` reports Roblox globals (game/warn/Color3) as
  "Unknown global" — EXPECTED outside Studio, not real errors. **S7
  lesson: ALWAYS also read the non-Roblox unknown-global + LocalShadow
  lines — the V6 bug was visible there all along.** The python
  block-checker alone is NOT enough.
- **Session 4b "game won't start" report**: never reproduced statically;
  V3 and V4 both compiled clean. Most likely a paste/class issue in Studio.
  V5/V6 keep all the V4 observability (boot prints + ARRANQUE warns).

## 6. HOW TO REPO-FETCH (Golden Rule 1)

```bash
cd /home/z/my-project/src_repo && git pull origin main   # fast path if cloned
git log --oneline   # compare with §1 history to detect user-side changes
# full re-clone ONLY if pull fails or the repo is missing:
# cd /home/z/my-project && rm -rf src_repo && \
#   git clone --depth 50 https://github.com/AmyRose21/src.git src_repo
```
Golden Rule 3: only re-analyze files that actually changed since the last
session (or files I previously modified). Diff vs `git show <commit>:<path>`.

## 7. CHAOS EMERALDS SYSTEM — V6 (Session 7, current; V5 + 37-line patch)

> V6 = the committed V5 plus: root-cause fix in spawnEmerald (see §5),
> auto-PrimaryPart on clones (spawn + thrown), armored spawner loop
> (per-spawn pcall, 10-consecutive-failure cap), missing-asset queue
> removal in normal maps, boot print "V6 listo". Everything else in this
> section describes the V5 mechanics that remain unchanged.

### 7a. THE "ONLY 1 EMERALD" BUG (V6 root cause — keep for future debug)

- Symptom: exactly ONE emerald spawns, no more ever appear (both turbo and
  normal pacing). Output shows (if warned):
  `[ChaosEmeralds] ERROR en el spawner (ignorado): ... attempt to index nil
  with 'FindFirstChildWhichIsA'`.
- Cause: `spawnEmerald()` line used global `emerald` (only a PARAMETER name
  in hardenWorldEmerald/armEmeraldTouch/tryCollect/collectEmerald — NOT a
  variable in spawnEmerald's scope). Assets WITH PrimaryPart → `or`
  short-circuit hides the bug; assets WITHOUT PrimaryPart (the real ones
  in ServerStorage) → runtime error → outer pcall eats it → spawner thread
  dead → 1st emerald (parented before the error line) is the ONLY one.
- Why the V5 suite missed it: harness_mocks.luau sets `m.PrimaryPart =
  primary` on ALL mock assets. The V6 suite now strips PrimaryPart from
  every mock asset BEFORE any test ("realistic mode") and asserts the
  auto-assignment (T1.11).
- Detection tool: `tools/luau-analyze` flagged it as `Unknown global
  'emerald'` + `LocalShadow: Variable 'emerald' shadows a global variable
  used at line 1509` — ALWAYS read those lines, not just Roblox globals.

### Config (lines ~32-36)
```
TEST_MODE = false           -- always spawn, no messages (global override)
ENABLE_ROOM_MECHANIC = true -- master switch (false = total off, kill-switch)
SPAWN_CHANCE = 100          -- PERCENT of rounds (roll 1-100 <= chance).
                             !! HISTORICAL BUG: V3/V4 shipped SPAWN_CHANCE = 1
                             believing "1 = 100%" — in the code it meant 1%:
                             emeralds appeared ~1 in 100 rounds. THAT plus the
                             dormant config was why the user saw ZERO emeralds.
                             V5 ships 100 (always, when enabled).
TEST_ZONE_TURBO = true      -- maps whose name contains "test": emeralds ALWAYS
                             (no roll), first at +1s, one every 2s, NO wait for
                             collection (all 7 alive = visible "spam"), and
                             neon placeholders if assets are missing.
DEBUG_SPAWNS = true         -- per-spawn/collect prints in Output (leave on
                             while testing; set false for production)
```

### Flow
1. **Boot**: waitFor/safeRequire chain (global/signals/roundStarted/
   roundEnded/game + modules + remotes). Missing piece → explicit
   `[ChaosEmeralds] ARRANQUE: falta 'X'` warn + dormant return. Otherwise
   prints `[ChaosEmeralds] V5 listo — ...` (if this line is absent the
   script didn't even load → wrong class/location in Studio).
2. **roundStarted** (pcall): resets all state incl. `_G.globalEmeraldsCollected`
   (E2), slots, registry. Detects map + isTestZone (name contains "test").
   willSpawn = TURBO(test zone) or TEST_MODE or roll(SPAWN_CHANCE). Prints
   `roundStarted — mapa 'X' · slots: N · assets: N/7 · testZone=bool`.
   Announcement at +25s (enabled rooms only).
3. **Spawn** (spawner thread, pcall): normal maps = original pacing (first
   at +5s, then one at a time: waits for the current one to be collected,
   then SPAWN_DELAY=5s). Test Zone = turbo (see config). spawnEmerald():
   - Slots = `default.rings.secured` + `.randomized` + `emeraldSpawns`
     Parts, excluding occupied. pickSlot avoids the last 3 used slots
     (SLOT_MEMORY_SIZE; test zone exempt). **If zero slots: FALLBACK —
     scatter positions across the map (raycast to ground +3) with a warn
     (the original silently returned = emeralds NEVER spawned).**
   - Asset from `ServerStorage.assets[name]` (fallback `ServerStorage[name]`).
     Missing asset → warn; in test zone a NEON PLACEHOLDER (Part named
     `PlaceholderEmerald`, colored) so testing can continue and the missing
     asset is obvious.
   - `hardenWorldEmerald(clone, anchored=true, collide=false)`:
     CanQuery=false on ALL parts (never interferes with raycasts/spatial
     queries of other systems); **CanTouch=true on ALL parts**; primary
     anchored; all other parts WeldConstraint'd to primary.
   - Takes the slot: destroys the "red ring" inside it, tags the slot
     `EmeraldSlotOccupied` (rounds V5 spawner skips tagged slots).
   - `armEmeraldTouch`: Touched connected on EVERY BasePart of the clone.
   - Looped ProximitySound. Debug print with slot fullname + coords.
4. **Collection — TWO independent routes (S5 answer to "stops after 3")**:
   a) **Touched server-side** (any part of the emerald, any body part of an
      eligible player) → getPlayerFromInstance (walks parents to a real
      Player — morph-safe) → tryCollect.
   b) **PROXIMITY COLLECTOR (NEW V5)**: a task loop (every 0.3s, pcall'd,
      per round) scans active world emeralds and collects if an eligible
      player's HRP is within PROXIMITY_DISTANCE=6 studs. If physics/Touched
      ever fails (geometry, anchored quirks, weird parts), standing near
      the emerald STILL collects it.
   - `tryCollect` validations: registered in `activeWorldEmeralds` (E1),
     name in EMERALD_NAMES, not exe/minion/dead/downed, `alive` tag,
     distance ≤ 20 (anticheat warn above). → collectEmerald.
   - `collectEmerald`: sets Collected, destroys the world emerald instantly
     (anti-physics-desync), cleans registry, releases the slot (untag +
     ring cloned back after 10s if round active + slot free; secured +1 /
     randomized +5 offset), counter++, debug print "X recogida por P (N/7)",
     orbit visual clone (inert physics, welded) + arrangeEmeralds.
5. **7th collected**: canTransform (shadow/rouge/tails/cream/blaze/knuckles/
   **whisper/tangle (E10)**/silver/metalsonic/eggman/sonic) → destroy
   everyone's orbit clones → 7 absorb clones → triggerSuperForm (freeze →
   anim markers "No music"/"Super" → visuals/music → **on track.Stopped**:
   unfreeze WalkSpeed 36/JumpPower 75 + death watcher + absorb cleanup).
   NOT eligible → `scatterAllOrbitEmeralds`: destroy orbit clones, counter=0,
   `spawnThrownEmeralds(pos)` = 7 fresh emeralds with safe physics.
6. **Super form ends** (death/round end): FX cleanup, counter=0,
   `spawnThrownEmeralds(deathPos)` — 7 NEW emeralds, unanchored, primary
   CanCollide=true, random AssemblyLinearVelocity, Touched re-armed
   (fixes E9: the old code re-parented clones it had already destroyed).
7. **roundEnded** (pcall): cancels spawner/proximity/orbit threads, destroys
   spawned emeralds + any emerald-named workspace children, resets counters,
   slots, registry, isTestZoneMap.

### Key internals (helpers, all defined exactly once)
`waitFor`, `safeRequire`, `makePlaceholderEmerald`, `isTestZoneName`,
`hardenWorldEmerald`, `getPlayerFromInstance`, `armEmeraldTouch`,
`releaseSlot`, `resetSlotState`, `scatterAllOrbitEmeralds`,
`getRingSlots`, `pickSlot`, `randomMapScatterCFrame`, `spawnEmerald`,
`spawnThrownEmeralds` (forward-declared), `tryCollect` (forward-declared),
`onRoundStarted`, `onRoundEnded`. State: `occupiedSlots`, `emeraldSlotOf`,
`slotKindOf`, `activeWorldEmeralds`, `recentSlots`, `isTestZoneMap`,
`warnedAllOccupied`, `proximityThread`. Constants: SLOT_MEMORY_SIZE=3,
RING_RESPAWN_DELAY=10, PROXIMITY_DISTANCE=6.
- Remote `emeraldCollected` kept as hardened fallback (validates type via
  `typeof`, name, registry; warns on foreign instances).

## 8. TEST HARNESS (Sessions 5-7 — docs/testing/)

- **Files**: `harness_mocks.luau` (full Roblox API mock: Instance tree with
  _parent tracking, Clone with re-pointed PrimaryPart, signals, virtual
  clock + task scheduler with REAL task.cancel semantics, CollectionService
  tag store accepting BOTH call styles, Vector3/CFrame/Color3/Enum/TweenInfo/
  ColorSequence/NumberSequence/NumberRange/Vector2 mocks, track:Play()
  simulating the transform animation markers + Stopped, Players/maps/rounds/
  replication/AmyMusicManager module mocks, ServerStorage assets) +
  `driver_v6.luau` (12 test groups; supersedes driver_v5.luau, which stays
  in the repo for reference).
- **Run**: `cat docs/testing/harness_mocks.luau Server/game/mapMechanics/
  ChaosEmeralds.server.luau docs/testing/driver_v6.luau > /tmp/v6_test.luau
  && /home/z/my-project/tools/luau /tmp/v6_test.luau`
  → success = `error("SUITE COMPLETA: TODO OK (162 prints, 12 warns)")`.
  **S7 gotcha: concatenated harness+script+driver is ONE chunk and Luau caps
  locals at 200 registers — driver_v6 is wrapped in `local function
  runV6Suite() ... end` to get its own register budget.**
- **V6 additions over V5's 11 groups**: realistic mode (all 7 mock assets
  stripped of PrimaryPart BEFORE any test — reproduces the user's actual
  Studio state and the reported bug), T1.11 PrimaryPart auto-assignment,
  TEST 11 (normal map + ONE missing asset → exactly the other 6 spawn &
  collect, no infinite retry), old TEST 11 renumbered to TEST 12.
- **Covered**: boot print; turbo 7-at-once; slot tagging/ring destroy;
  part hardening; Touched collect (counter/destroy/orbit clone/slot
  release/ring respawn +10s); **7 consecutive collections mixing Touched and
  proximity (the user's "stops after 3" scenario)**; super form (WalkSpeed
  36, absorb cleanup); E9 throw-back at super end; roundEnded cleanup;
  E1 anti-exploit (foreign/fake instances rejected + valid remote); scatter
  for non-eligible 7th; normal-map pacing (1 at a time + announcement);
  zero-slot map fallback; missing-asset placeholders; zero script errors.
- **Mock bugs found while building it (valuable lessons — see LEARNING.md
  S5)**: readonly _G in luau CLI; self-reference inside a table constructor
  captures the GLOBAL (declare the local first); GetChildren must return a
  COPY (destroy-while-iterating skips elements); service methods need
  colon-style (self) signatures; Clone must re-point PrimaryPart;
  Parent=nil needs an internal _parent field; the transform completion runs
  inside track.Stopped (simulate markers + Stopped from Play).
