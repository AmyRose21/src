# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub)

> PURPOSE: Security cache so any future chat/session instantly knows where
> everything lives and what it does. MUST be updated on every work session
> (Golden Rule 5). ALWAYS include this file in the delivery zip.
> Last updated: 2026-11-30 (Session 3 — Chaos Emeralds deep-dive)

---

## 1. PROJECT OVERVIEW

- **Game**: Sonic.EXE-style survival horror round game (Roblox).
- **Repo**: https://github.com/AmyRose21/src (owner: AmyRose21)
- **Rojo project file**: `GuardiaSoulHub.project.json` (maps only a SUBSET of
  the repo: HammerGuardServer, HammerGuardService, SoulLog, HammerGuardClient,
  GUIHub_v3, SoulLogClient). Most of `Server/` and `StarterGui/` is synced by
  other means (or pasted manually in Studio) — DO NOT assume the project.json
  is the full truth. Top-level `Server/*.server.luau` files (e.g.
  EmeraldPulseEffect, FireTornadoEffect, AmyPrimeDeathSoul) have no visible
  mapping — user has another sync setup in Studio.
- **Language of code comments**: Spanish. User speaks Spanish; replies in
  Spanish, but CACHE.md and LEARNING.md are in English (user request).
- **Default branch**: single `main`, history = one "Initial commit" (66a6781).
  GitHub API rate-limits from sandbox: use `git clone` instead.
- **AS OF SESSION 3**: user has NOT applied anything to GitHub yet
  (DiagnosticoEscudo.client.luau still present; docs/ has no CACHE.md or
  LEARNING.md — they exist only in the delivered zips).

## 2. DIRECTORY MAP (quick locator)

| Path | What it is |
|---|---|
| `Server/Main/` | Legacy/init server. `Hitbox.luau` = tiny raycast wrapper (NOT the real hitbox system). `init.server.luau` = leftover dev/test remote handler ('Xiangling' sound) — no nil checks, no cooldown. |
| `Server/game/` | THE core game: rounds, stunning, hitReg, abilities, mapMechanics, misc systems. |
| `Server/game/misc/hitReg.server.luau` | **Melee M1 hit registration** (server). Validates client `hitReg` remote: distance + lag comp, cooldown 0.3s, iframes/dead/downed, teamVsTeam, blocking (incl. directional Salle hammer), Epitaph delayed hit, decoy 0-damage mirror. |
| `Server/game/abilities/` | One file per character: amy, sonic, shadow, tails, knuckles, rouge, blaze, cream, silver, sally, eggman, metalsonic, vanilla, others (spindash/choke/charge for EXEs), thiefAbilities + thiefHelpers + SpellThief (stolen-ability system). |
| `Server/game/stunning.luau` | Stun/damage/knockback engine. `ExeIframeBlocks`, `MirrorDecoyDamage`. |
| `Server/game/tortureState.luau` | Shadow-health "torture" system fed by hitReg points. |
| `Server/game/mapMechanics/` | hillFlooding, hazardWatchdog (buzzsaw + laser doors, 0.25s polling), hazardChain, springHandler_HILLTOP, **ChaosEmeralds.server.luau** (see §7). |
| `Server/game/rounds.luau` | Round loop. Ring hitboxes (dullRing/exeRedRing/escapeRing) via Touched. |
| `Server/game/misc/` | hitReg, DummySpawnerSystem (`_G.GetPlayerProxy` Studio-only), DarkFlash, AdminStickyChaos, StandShareSystem. |
| `Server/EmeraldPulseEffect.server.luau` | Visual pulse auras for the 7 emeralds (expects children `PulsingAura` + `ChaosEmerald` inside each emerald model; 0.03s tween-less polling loop; hooks workspace.ChildAdded). |
| `Server/admin/` | Admin commands + moderation GUI (modPanelOLD = legacy, moderationGui = current). |
| `StarterGui/client/` | Main client bundle (compiled-style `init.client.luau` wires ~40 modules via setter injection). |
| `StarterGui/client/secondary/objects.luau` | Client map-object logic: springs, rings (Touched → `actions:FireServer("ringCollected", model)`). NOTE: contains NO emerald detection. |
| `StarterGui/client/HitboxDebugger.client.luau` | DEBUG visualizer. Fires real `hitReg:FireServer(victim)` on touch. **Neutralized by `HitboxDebugger.meta.json` `Disabled: true`** — keep disabled in production. |
| `Client/` | Second client area (GUIHub, antiDex, antiDecompile, cleanup). GUIHub button table at line ~63 maps debug tools (`ownerSolo = true`). |
| `docs/` | Backups (*.bak), LEEME notes. CACHE.md + LEARNING.md belong here (user must upload). |
| `otros archivos.zip`, `src.rar` | Binaries at repo root — EXCLUDE from searches (rg over them hangs the sandbox). |

## 3. CORE ARCHITECTURE FACTS

- **Remotes** (`ReplicatedStorage.remotes`): abilities, actions, hitReg,
  morphs, gameStats, expressions, headRotation, blink, replication, infect,
  abilityCooldowns, movement, playerSounds, unreliableReplication.
- **Character state = CollectionService TAGS**: `exe`, `decoy`, `in-game`,
  `iframes`, `invincibility`, `dead`, `downed`, `stunned`, `blocking`,
  `team1`, `team2`, `alive`, `survivor`, `turret`, `Super`, per-character
  tags (`sonic`, `shadow`, `amy`, `sally`, `sallytrue`, `sallyspect`,
  `fiona`, `whisper`, `tangle`, `metalsonic`, ...).
  Attributes: `EpitaphActive`, `IsAmyPrime`, `IsSuperForm`, `DivaDoll`,
  `HammerOrientation`, `DamageDealtReduced`, `Collected` (emeralds).
- **displayPlayers** (ReplicatedStorage): per-player stat folders
  (`shieldHealth`, `evasionMeter`, `stunned`, `ping`, `cooldowns/...`).
- **Debounce conventions**: spindash 0.25s, charge 2s, hitReg global 0.3s.
- **Weapon ranges (hitReg)**: 13 default, 15 tailsdoll, 17 kolossos;
  desyncMargin 30 studs (generous), NO line-of-sight check.
- **`_G.` globals used across scripts**: `LogGameEvent` (GameLogger),
  `globalEmeraldsCollected` (emerald counter — see §7 bugs),
  `CastCustomLoadoutSpell`, `GetPlayerProxy`.

## 4. HITBOX AUDIT 2026-11-30 (Session 2) — FINDINGS

| # | Severity | Where | Issue |
|---|---|---|---|
| 1 | MEDIUM | `HitboxDebugger.client.luau:133` | Fires real `hitReg` — double-registers ability hits as melee. Safe only while meta Disabled:true + ownerSolo. Strip FireServer or keep disabled. |
| 2 | MEDIUM-LOW | `hitReg.server.luau:792` | desyncMargin 30 studs, no LOS raycast → M1 through thin walls within ~44 studs. |
| 3 | LOW | `Server/Main/init.server.luau:15-18` | No nil checks + no cooldown on 'Xiangling' handler. Leftover dev code. |
| 4 | LOW | `Airstrike/Jet/Bomb.luau:82` | Deprecated lowercase `.connect`. |
| 5 | TRIVIAL | `HitboxDebugger:20` | `lastHitTimes` unbounded growth. |
| 6 | TRIVIAL | `thiefHelpers.luau:331` | Bolt Touched conns rely on Debris cleanup — acceptable. |
| 7 | INFO | spindash/charge/choke/push | Pure `.Touched` can tunnel on fast targets; hammer throw already has Heartbeat proximity-sweep fix (amy.luau:605-627) others lack. |

## 5. CURRENT STATE / PENDING

- **PENDING (Session 1)**: `DiagnosticoEscudo.client.luau` removal — patch
  delivered (`download/remover-diagnostico-escudo.patch`), NOT yet applied by
  user (file still on GitHub as of Session 3 fetch).
- **PENDING (Session 3)**: emerald bugs found (see §7) — user not yet told
  which to fix; no code changed.
- No modifications have been applied to GitHub by me at any point.

## 6. HOW TO REPO-FETCH (Golden Rule 1)

```bash
cd /home/z/my-project && rm -rf src_repo && \
git clone --depth 50 https://github.com/AmyRose21/src.git src_repo
```
Then `git log --oneline` + compare with this cache's "Last updated" state to
detect user-side changes (Golden Rule 3: only re-analyze recently changed
files or files previously modified by me).

## 7. CHAOS EMERALDS SYSTEM (Session 3 deep-dive)

### Files
- **`Server/game/mapMechanics/ChaosEmeralds.server.luau`** (1261 lines) —
  the whole system: spawn, collection, orbit visuals, super transformation.
- `Server/EmeraldPulseEffect.server.luau` — decorative pulsing auras.
- `docs/LEEME_*` mention nothing about emeralds.

### How it works
1. **Spawn**: on `roundStarted` signal, if `TEST_MODE` or (room mechanic
   enabled + SPAWN_CHANCE roll): spawns the 7 emeralds ONE AT A TIME
   (`blue/cyan/green/purple/red/silver/yellow_emerald`) at
   `map.default.emeraldSpawns` (fallback: `rings.randomized`) + 3 studs up,
   5s after round start, 5s (SPAWN_DELAY) between spawns, each with a looped
   proximity sound (5-25 studs linear rolloff).
2. **Collection**: CLIENT detects touch (code NOT in this repo — presumably a
   client Script inside the emerald asset models in ServerStorage, or
   missing) → `actions:FireServer("emeraldCollected", emeraldModel)`.
   Server validates: char exists + HRP, not exe/minion/dead/downed, `alive`
   tag, not already `Collected`, distance ≤ 20 studs (anticheat warn above).
3. **On collect**: destroys the real emerald instantly, increments
   `_G.globalEmeraldsCollected` (SERVER-WIDE counter, pooled across all
   players!), plays collect sound, spawns a harmless visual clone from
   ServerStorage assets orbiting the collector (OrbitCenter part + Motor6D +
   Weld per emerald, radius 4.5, bobbing, arranged in circle, Heartbeat
   orbit thread).
4. **Super form at 7**: whoever collects the 7th (if tagged shadow/rouge/
   tails/cream/blaze/knuckles/silver/metalsonic/eggman/sonic) — everyone's
   orbiting emeralds are destroyed, 7 fresh clones orbit the collector,
   `triggerSuperForm`: freeze (WalkSpeed/JumpPower 0), play transform anim
   (markers "No music" → silence + "Super" → transform), absorb emeralds
   (tween C0 to center + fade), per-character visual recolor (part-name
   lists per character, colors in config), SuperGlow highlight +
   SuperSparkles emitter + SuperLight, LMS super music per character type
   via AmyMusicManager (SUPER_LMS_MUSIC table), then WalkSpeed 36 /
   JumpPower 75. On death/end: removes Super tag, destroys FX, resets
   `_G.globalEmeraldsCollected = 0`, THROWS the 7 emeralds back into the
   world with random velocities (CanTouch/CanQuery restored) for others.
5. **End of round**: destroys spawned emeralds + any emerald-named workspace
   children, cancels threads.
6. **Characters WITH visuals**: sonic, shadow, rouge (animated pulse tweens),
   tails, cream, blaze (coat/trim), knuckles, silver (also reused by whisper
   + tangle), metalsonic. Characters WITHOUT custom visuals (music only):
   amy (default), fiona, sally (+sallytrue/sallyspect), eggman.

### CONFIG STATE (important!)
`TEST_MODE=false`, `ENABLE_ROOM_MECHANIC=false`, `SPAWN_CHANCE=1` →
**with current config the system is DORMANT: emeralds never spawn**
(`willSpawn` stays false → early return). To activate: set
ENABLE_ROOM_MECHANIC=true (SPAWN_CHANCE=1 = 100%) or TEST_MODE=true
(always + no announcement messages).

### BUGS FOUND (Session 3)
| # | Severity | Where | Issue |
|---|---|---|---|
| E1 | HIGH | `ChaosEmeralds.server.luau:1145-1169` | Remote validation does NOT check `table.find(EMERALD_NAMES, emeraldInstance.Name)` nor membership in `activeSpawns`. Any alive survivor can `actions:FireServer("emeraldCollected", <anyModelWithin20Studs>)` → `collectEmerald` DESTROYS that model (line 934) and inflates the global counter. Exploit: destroy map objects / fake 7 collections to force super form. FIX: validate name + activeSpawns membership before anything. |
| E2 | MEDIUM | lines 1185 & 1260 vs 871-872/936-937 | Round start/end reset the LOCAL `globalEmeraldsCollected` var, but the real counter is `_G.globalEmeraldsCollected` (only reset when a super form ends). If a round ends with 1-6 collected, the count CARRIES OVER to the next round (players need fewer than 7). FIX: reset `_G.globalEmeraldsCollected = 0` in both roundStarted and roundEnded. |
| E3 | MEDIUM | whole file | NO client code in the repo fires `"emeraldCollected"` (only server listens; grep across all .luau = only the OnServerEvent line). Client detection presumably lives inside the emerald asset models (Studio-only, not in repo) — if it does NOT exist there, collection silently never happens. VERIFY in Studio: does an emerald model in ServerStorage/assets contain a client Script firing the remote? |
| E4 | LOW | lines 767-768 | Duplicated dead `elseif HasTag(character, "fiona")` branch (unreachable second copy). |
| E5 | LOW | lines 804-820 vs 759-780 | `track.Stopped` fallback lacks whisper/tangle (and fiona) branches present in the "Super" marker handler → if the anim marker never fires, whisper/tangle get NO super visuals and fall back to amy music. |
| E6 | TRIVIAL | line 893 | Deprecated `p.Velocity` (should be `AssemblyLinearVelocity`). |
| E7 | INFO | `EmeraldPulseEffect.server.luau` | Polling loop 0.03s per aura (≈33 Hz × 7) — could be a TweenService tween instead; also `task.wait(0.5)` inside ChildAdded can miss if destroyed quickly. Harmless. |
| E8 | INFO | counter design | `_G.globalEmeraldsCollected` is SERVER-WIDE pooled (not per-player): whoever grabs the 7th transforms (if eligible). Confirm this is intended design. |
