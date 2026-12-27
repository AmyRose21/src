# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub)

> PURPOSE: Security cache so any future chat/session instantly knows where
> everything lives and what it does. MUST be updated on every work session
> (Golden Rule 5). ALWAYS include this file in the delivery zip.
> Last updated: 2026-12-25 (Session 26 — ONE jump system for Dante AND the tree now lives in git: the whole 223-file CharacterMovesets (from the S25 dump of the user's Studio) is committed at ReplicatedStorage/CharacterMovesets with the InputControl patched (S11 PursuitTeam + S26 jump-block removal + ServerRemote). Wiring verified in code: SetJumpCooldown wired at bootstrap survives the in-place morph, keepJumpActive includes pursuitcore since S22. Previous: Session 24 — the "2 jump buttons" mystery SOLVED and neutralized: the copied PursuitCore InputControl is a FULL control system (CharModule clones it to the Backpack) with its OWN jump UI (GameGUI) whose jump path runs against the wrong Humanoid (FIRMA C, signal never even reaches the proxy). The S23 rescue only listened to humanoid.Jumping so it never saw those attempts. Fix: RAW-INPUT trigger (Space/ButtonA/native touch button register the attempt directly, all 6 gates still enforced), ANTI-DESTROYER rescue (re-creates the boost at ≥0.12 s while the 0.9 s attempt lives if a ghost destroys it), and an ALIEN-JUMP-BUTTON HIDER (hides non-native jump controls for pursuit chars, adaptive throttle 0.5 s idle / every frame for 1 s under a re-show attack, native TouchGui button untouched, one-shot GameGUI button inventory in console); see §19.13)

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
- **Default branch**: single `main`. GitHub API rate-limits from sandbox:
  use `git clone` instead. History now 8 commits (Initial → "ok" ae50753).
- **AS OF SESSION 8 (2026-12-22)**: user HAS applied the emerald V5/V6 cycle
  (commits "ewe"/"j"/"ok"), uploaded docs/CACHE.md + docs/LEARNING.md +
  APLICAR_V4/V5/V6 guides, removed DiagnosticoEscudo, deleted old *.bak
  backups + docs/testing/, removed src.rar & otros archivos.zip binaries.
  ALSO: repo root now has `StarterGui/StarterGui.rar` (user-uploaded copy of
  the PursuitCore dump subset — EXCLUDE from searches).
- **SOURCE-GAME DUMP (never confuse with this repo)**: user is porting data
  from **PursuitCore**, a decompiled Roblox game (extracted with
  UniversalSynSaveInstance "Join to Copy Games" / lua.expert). Local files:
  `upload/nucleo.rar` (full dump) + `upload/StarterGui.rar` (subset with
  identical GameModules/GameData). Extract at `work/nucleo/` &
  `work/StarterGui/`. Full map of that game: see §9.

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

---

## 9. PURSUITCORE DECOMPILED DUMP (Session 8 — source game for the data port)

> **What it is**: a DIFFERENT Roblox game (OC asymmetric survival TD,
> "Terminators vs Users") that the user is porting data FROM into this repo's
> Sonic.EXE TD. Uploaded as `upload/nucleo.rar` + `upload/StarterGui.rar`
> (subset). Zero filename/code overlap with this repo — never merge them.
> Extracted with UniversalSynSaveInstance ("Join to Copy Games",
> discord.gg/wx4ThpAsmw, lua.expert decompiler).

### 9.1 Hard limits of the dump
- **31 server scripts are 2-line placeholder stubs** ("[FilteringEnabled]
  Server Scripts are IMPOSSIBLE to save") — ALL server validation (DealDamage
  validation, round loop, economy/DataManager writes, Siphon QTE logic,
  CharacterSelect server, CommandsServer) is MISSING. Analysis = client-side
  only; do not claim server-side facts about PursuitCore.
- Full inventory: 485 .luau + 122 .meta.json, ~75.5k lines. `nucleo.rar`
  ⊇ `StarterGui.rar` (GameModules & GameData byte-identical; nucleo adds
  CameraScripts, CharacterMovesets, FXGui, GameGUI, LobbyGUI, MainController,
  RoundGUI, ShopGUI, Client/PlayerModule).

### 9.2 Architecture (contrasts with our repo!)
- **Remotes** (`ReplicatedStorage.Remotes`): Controller, MakeHitbox,
  DealDamage, LocalVisual, LocalHitbox, Hitmarker, ActivateLMS, ChangeCam,
  EscapeOpen, ChooseCharacter, VoiceCommand, Hitstop, DisplayAward,
  OutdatedFlag, DreamerEffectDisplay.
- **No CollectionService tags** (unlike us). State = `Character.Stats.*`
  value objects (WalkSpeed, RunSpeed, Sprinting, Cooldowns/<Move>,
  Variables/<flag>) + `ReplicatedStorage.GameData.State`
  ("Intermission"→"User Select"→"Game") + Timer + UserStacks + Objectives.
- **Combat pipeline**: client `MakeHitbox:InvokeServer(size, offset, range)`
  → server returns hitbox instance → client `DealDamage:FireServer(hitbox,
  dmg)` → DamageModule.Stun/Damage. Damage NUMBER chosen client-side
  (would be exploitable if server didn't clamp — server half lost, can't
  verify). HitboxModule.createRadius = proximity query helper.
- Round modes (GameData/SpecialRoundData.luau): Normal (7 Users vs 1
  Terminator), "The Disaster" (7v1, Users restricted to Dante/Mikaela/Nyan/
  Fukatsuki/Crafter/Vinnie/Roflpix), IWBTU (1 User vs 7 Terminators),
  "Super BLOCKBOY World" (7v1 BLOCKBOY), Versus (6v2, Max 1 termi/char).
- **Objective loop**: fuel generators — MapModule.TemplateObjectives spawns
  Fuel (7 + 1/player), FuelModule Carry/Drop (weld to `FuelAttach`,
  ProximityPrompt), MiniGen spawns, Objectives HUD reads
  `GameData.Objectives` NumberValues (ObjTag/Max attributes).
- **Music state machine** (GameGUI/Music.client.luau): per-map
  BackgroundMusic + Escape sounds, lobby = random of 7 ids, Select from map
  Panorama, Chase = per-character `Humanoid.Chase` sound, LMS on
  ActivateLMS remote. Music swaps keyed on GameData.State/Timer.
- **Other systems**: voice commands (Help/Healing/Come/Incoming →
  VoiceCommand remote; DefaultVoicelines per char), achievements
  (Bronze/Silver/Gold/Diamond/Special, BadgeService), ShopUI (Users/
  Terminators tabs, Unlisted attribute), CameraScripts (viewbob, roll,
  trailing, first-person ragdoll, FOV 70→80 sprint tween), sprint =
  LeftShift/L2 toggles WalkSpeed += RunSpeed−WalkSpeed.

### 9.3 Roster (CharacterDescriptions.luau = THE transferable data)
- **13 Users**: Dante, Mikaela, Nyan, Crafter, Fukatsuki, Roflpix, Vinnie,
  Tac9, The Kit (15HP glass cannon), Lilith, Sunstream, Trullian,
  prop_spawn. Baseline: 100HP, walk 16, run 30 (Vinnie 125HP).
- **7 Terminators**: Blankstare (6464HP/w13/r36), Partypwny (1982HP/r36),
  Sweep (1990HP/r35), DotX (2011HP/r38, only 3s i-frames), Limewire
  (2000HP/r34), Jack Noir (41300HP/r36), BLOCKBOY. ~2-5 moves each with
  full stat/cooldown/behavior descriptions in
  `StarterGui/GameModules/CharacterDescriptions.luau` (471 lines — full
  table reproduced in the Session 8 report docx).
- **7 zombie horde models** (Crafter/Dante/Fukatsuki/Mikaela/Nyan/Roflpix/
  Vinnie): Zombie Swing = 10 dmg, cooldown 2s, self-slow −15 on hit;
  BLOCKBOY zombie boss = SUPER SLAM (1.3s cd, footstep mute, AutoRotate off).
- Full stats+moves+cooldowns table for every character is in the Session 8
  report (`download/informe_pursuitcore_sesion8.docx` §4) — use it as the
  source of truth for the port.

### 9.4 Ability file pattern (what a PursuitCore move looks like)
Every move is a ModuleScript returning `{Stats={Mouse1, Cooldown, Icon,
LayoutOrder, Name=script.Name, Keybind}, Function(player),
FunctionEnd(player)?}` — shared client/server via
`runservice:IsServer()` branch, with a standard preamble (remotes/
tweenservice/runservice/hitboxmodule/damagemodule/animmodule). Aim-moves use
a `ClickPrompt/LocalScript.client.luau` child (mobile+desktop UI swap).
Zombie mode reuses same files (`Zombies/Model/<char>/` mirrors Users).
NOTE: moveset ModuleScripts live in ReplicatedStorage → they replicate →
they WERE saved in full (both branches incl. server-side code). The lost 31
are pure server Script instances (rounds, InputControl/Server ability
validator, Siphon QTE, DataManager economy).

### 9.5 CODE-LEVEL COMPARISON vs OUR TD (Session 8 follow-up, verified)
- **Trust model**: OURS is stronger. PursuitCore: client runs
  `v1.Function(LocalPlayer)` locally + `ServerRemote:FireServer`, and
  combat = `MakeHitbox:InvokeServer` → client fires
  `DealDamage:FireServer(hitbox, dmg)` — the damage VALUE travels from the
  client; the server validator (`InputControl/Server/init.server.luau`) is
  a lost placeholder. Ours: `hitReg.server.luau:817` OnServerEvent validates
  Model + per-user cooldown + stunned tag; `abilities/init.luau:625` has
  0.03s spam guard; `modules/cooldowns.luau` asserts types, server-side.
- **Ability architecture**: OURS = central dispatcher with named handlers
  (glide, armCannon…), executed server-side. PursuitCore = per-move
  ModuleScript running on BOTH sides via IsServer() branch; the client
  requires the moveset itself. PursuitCore's only anti-abuse on record is a
  CLIENT-side `player:Kick("ability overuse most likely from lag detected
  please rejoin thx")` — worthless vs exploiters.
- **Cooldowns**: same spirit (replicated value + countdown), different
  home: PursuitCore = IntValue under `Character.Stats.Cooldowns`; ours =
  NumberValue under `displayPlayers` with 10Hz loop + NoCd attribute
  (our [FIX RENDIMIENTO] made it cheaper than per-frame writes).
- **Code style**: ours = `--!strict`, typed, named constants
  (DROP_DASH_COOLDOWN=22), documented fixes ([FIX MEMORIA],
  PlayerRemoving cleanup). PursuitCore dump = decompiled single-letter vars
  (p1/v1/t1) — unfair to judge the original authors' style from decompiler
  output, but everything verifiable favors ours.
- **Scale**: our ~21 ability files for ~14 chars vs their ~76 moveset
  files for 20 chars; both 3-5 moves per char — comparable per-char
  complexity.
- **Worth PORTING (design, not code)**: ClickPrompt ready→aim→click
  pattern, universal console/mobile keybind map (ConsoleControls/
  ConsoleIcons), a single central data table like CharacterDescriptions.luau,
  per-map/per-char music state machine.
- **Do NOT port**: MakeHitbox→DealDamage client-authoritative pipeline,
  client-side Kick, their rbxassetid icons/sounds (TamaCorp assets).

### 9.6 COEXISTENCE TD x PursuitCore (Session 9 — character integration)
User goal: BOTH character families in one match, no errors. Key fact:
PursuitCore health = plain Humanoid.Health (SpectateUI listens
HealthChanged; DamageModule applies TakeDamage; movesets check
Health>0). Our TD health = NumberValue displayPlayers.health (with
maxHealth/temporalHealth attrs) + blood/shield/evasion/wounds; HUD
healthbars listens to those values; death = tag "dead" + isDead attr,
NOT Humanoid.Died. Rigs: Dante = outer Model with FacialExpressions +
NESTED inner Model holding R15 rig (Tail/Wings/FuelAttach/Weapon);
Amy = flat R6 + mesh folders (arm1/arm2/head/leg1/leg2/torso) +
embedded scripts (AnimSaves, exe, wounds). Movesets REQUIRE
Character.Stats (Cooldowns IntValue per move, StunTime, IFrames,
Sprinting+CanSprintToggle, Variables) — nil without pcall → silent death.
DECISION (plan doc, deliverable plan_integracion_personajes_
pursuitcore.docx + pdf): single source of truth = displayPlayers.health;
Humanoid becomes read-only mirror (HealthChanged hook re-injects
TakeDamage back via new hitReg.injectPursuitDamage — same
evasion→shield→temporal→health chain as hitReg.server.luau:561);
__tdMirrorBusy attr flag prevents write loops; statsProvider builds
Model.Stats for PursuitCore chars (from ReplicatedStorage.
CharacterMovesets tree, one IntValue per move); tag bridge
stunned<==>Stats.StunTime; rig stays native per char (R6_TO_R15 map
only for queries: Torso→UpperTorso+LowerTorso etc); discriminator
attr HasPursuitAdapter in executeHit avoids double damage. Phases 1-4
each reversible; kill-switch attribute PursuitBridgeEnabled like NoCd.
Files to create in TD: Server/game/misc/pursuitBridge/{healthBridge,
statsProvider,rigAdapter}.luau + small edits to hitReg + morphs.
Uploads: Dante explorer screenshot (R15 nested rig) + Amy explorer
screenshot (R6 + wounds/exe scripts) — analyzed via VLM.

### 9.7 SESSION 10 — IMPLEMENTATION (bridge files WRITTEN, not planned)
User passed the Dante FacialExpressions table (Neutral/Hurt/LastLife/
Dead = rbxassetid 137540087908659/128334068133310/85872897193123/
77979373176987). Verified in dump: FacialExpressionsModule.ChangeExpres
sion(Character,"Hurt",3) sets Character.Face.Face (Decal).Texture then
reverts to Neutral or LastLife by Humanoid attr "Downs"; DamageModule
line 266 calls it on damage. TD has NO face system (setHurtFrame =
screen flash only) → faceBridge ADDS one. InputControl facts: reads
char.Parent.Name (team folder workspace.Players.Users), PlayerGui.
LobbyGUI.SelectedUser, char.Stats.Cooldowns/StunTime; client fires
ServerRemote; server validator LOST (USI can't save server scripts).
AnimHandler.LoadAnimation = Animator:LoadAnimation + optional
<rig>.Animations override (works both rigs). Movesets remotes: Deal
Damage (9x), LocalVisual (15x), DreamerEffectDisplay. hitReg.server
.luau is a SCRIPT not ModuleScript → no require; TD inter-script
pattern = global/signals BindableEvents (roundEnded precedent).
DELIVERED (Server/game/misc/pursuitBridge/, 5 ModuleScripts, auto-
required by game/init.server.luau GetDescendants loop):
1. healthBridge: mirror applyMirror incl temporalHealth; HealthChanged
   capture→ re-inject via signal; __tdMirrorBusy flag; MAX_EVENTS_
   PER_HIT=6 anti-loop; re-attach clean on respawn.
2. statsProvider: Stats folder (Cooldowns per ModuleScript child of
   moveset, StunTime, IFrames, Sprinting+CanSprintToggle, Variables);
   bridge stunned tag<==>StunTime via stun.ApplyStun(character,dur,
   nil,nil,nil) REAL signature (5 args); iframes tag→IFrames=7.
3. faceBridge: TD-native face system; states Neutral/LastLife(<=35%
   maxHealth)/Dead(tag dead or hp 0); Hurt 3s on hp.Changed decrease;
   reads faces from character FacialExpressions ModuleScript require.
4. rigAdapter: R6_TO_R15/R15_TO_R6 maps, findCorePart recursive (Dante
   nested rig OK), loadAnimation tolerant wrapper.
5. pursuitHost: ensures compat remotes (DealDamage, LocalVisual,
   Hitmarker, LocalHitbox, Controller, DreamerEffectDisplay) si-falta
   pattern; SelectedUser value; RoundType="Classic" neutral; DEALDAMAGE
   server validator (range 25, cooldown 0.25, tags iframes/invinc/
   dead/downed, payload.Damage 0..10000) → fires signal; attach/detach.
PATCHES: morphs.server.luau (require pursuitHost + PURSUIT_CHARACTERS
= {["dante"]="Dante"} + attach after createDisplayFolder); hitReg.
server.luau (signal pursuitDamageRequested si-falta + listener
reusing executeHit chain evasion→shield→temporal→health + wounds
reveal + setHurtFrame). Rollback = comment 2 blocks. Balance-checked
(no luau binary in sandbox; paren/brace/keyword counts pass). Docs:
GUIA_SESION10.md (install + acceptance tests + rollback + honest
limits: server validator is OUR reconstruction, DataManager/Profile
Folder not ported). KEY ANSWER to user: yes animations work (anims
are rbxassetid over correct native rig; AnimHandler uses Animator);
yes 100% fix possible; "confusion" eliminated by single source of
truth + one-way re-injection + HasPursuitAdapter discriminator.


---

## 10. PURSUITCORE STANDARD + DANTE (Session 11 — SHIPPED, awaiting user upload)

> Delivered as a zip (modified/created files ONLY + this cache + LEARNING +
> GUIA_SESION11.md). NOT yet on GitHub unless the user uploaded it — check
> `Server/game/misc/pursuitBridge/` existence on the fresh clone next session.

### 10.1 What was built (this session)
- **pursuitStandard.luau** — THE "Personajes de PursuitCore" standard:
  REGISTRY (dante: displayName Dante, containerChild StarterCharacter,
  hipHeight 1.75, rigYOffset 0, health 100, walk 16, run 30, faces table with
  the user's 4 face IDs), isPursuitCharacter (tag "pursuitcore" OR name OR
  registry tag), prepareProxy (avatar direct-children only: hide parts,
  HRP collide, HipHeight, states off, Animate off, CollisionGroup Player —
  NO RigBuffer/shrink/5Hz loop), findPursuitRig (preferred child name, then
  any child Model with R15 Humanoid).
- **pursuitCharacter.luau** — attach(player, tdName): find rig, PivotTo +
  WeldConstraint(HRP→rig HRP, "PursuitCoreWeld"), rig parts CanCollide off
  CanQuery on, rig Humanoid like original CharModule (BreakJointsOnDeath
  false, Dead/FallingDown/Climbing off, CustomJumpPower or 60, DisplayName,
  DisplayDistanceType None, Downs=1, Downed=false), Hurtbox part welded to
  rig HRP, UsernameLabel billboard on rig Head, applyCharacterScripts from
  the ORIGINAL container into the RIG + DESTROYS the graft-copied
  CharacterScripts folder on the avatar (wrong context), bridges FIRST then
  deployInputControl LAST (PursuitTeam attribute race avoided), finally
  markPursuitCharacter.
- **pursuitHost.luau** — si-falta: ReplicatedStorage.Remotes (capital R;
  RemoteEvents DealDamage/LocalVisual/LocalHitbox/Hitmarker/Controller/
  ActivateLMS/ChangeCam/EscapeOpen/ChooseCharacter/VoiceCommand/Hitstop/
  DisplayAward/OutdatedFlag/DreamerEffectDisplay + RemoteFunction MakeHitbox),
  GameData (State "Game", Timer, RoundType "Classic"), Teams
  Terminator/Users/Zombies (AutoAssignable false), workspace.Players
  Users/Terminators/Zombies/Spectators; per-player PlayerGui.LobbyGUI
  (SelectedUser/SelectedTermi/Device) + HasPursuitAdapter +
  PursuitTeam="Users" attributes. MAKEHITBOX server: Part size/offset
  clamped (0.1..30, range 0..60) welded to caller HRP, Debris 3s.
  DEALDAMAGE validator: 0.25s anti-spam, HasPursuitAdapter required, hitbox
  BasePart descendant of attacker, damage floor+clamp 0..10000, victims via
  GetPartBoundsInBox with nested-rig resolution (model.Parent fallback),
  killer-side rule (victim must have tag exe or minion), protection tags,
  range 25 attacker↔victim → fires pursuitDamageRequested per victim.
- **healthBridge.luau** — mirror displayPlayers.health(+temporalHealth) →
  Humanoid.Health; foreign HealthChanged (delta = lastMirror - new > 0) →
  signal re-inject; __tdMirrorBusy flag; MAX 6 events / 0.5s window;
  BreakJointsOnDeath=false on attach; detach on AncestryChanged.
- **statsProvider.luau** — Stats folder on player.Character (the AVATAR,
  where copied modules look via player.Character): Cooldowns (one
  NumberValue per moveset child ModuleScript of CharacterMovesets.Users.
  <Dante> — name = script.Name convention, we never require them),
  StunTime, IFrames, Sprinting, CanSprintToggle=true, DamageSpeed=1,
  Carry ObjectValue(nil), TotalDamage, Variables/InSpectator; Humanoid attrs
  DamageMult=1 DamageAdd=0 Downs=1 Downed=false InChase=false; bridges:
  TD tag stunned→StunTime=3 / removed→0 (debounce skip if >0), StunTime.
  Changed>0 → stun.ApplyStun(char, val, nil,nil,nil) once per 0.25s, tag
  iframes→IFrames=7.
- **faceBridge.luau** — faces from container's FacialExpressions ModuleScript
  (case-insensitive ServerStorage.characters lookup) else REGISTRY.faces;
  target rig Face part + child Decal "Face" (fallback any Decal child);
  health.Changed decrease>0 → Hurt 3s then revert (Downs>0→Neutral else
  LastLife, revertToken cancels stale timers); first isDowned=true → Downs
  1→0 + Hurt+revert; isDead → Dead permanent; attach → Neutral.
- **rigAdapter.luau** — R6_TO_R15/R15_TO_R6 maps, findCorePart recursive,
  findEquivalent, loadAnimation (rig Animator first, Animations folder
  override by name).
- **Server/ProfileFolder/DataManager.luau** — STUB (Profiles={}, Data={},
  AwardPointsAndXP noop, GetData nil). Needed at require-time by copied
  GameModules. NOT auto-required (existence only).

### 10.2 Modified files (exact diffs, tabs preserved)
- **RigConverter.server.luau** (+44): require pursuitStandard si-falta (do
  block after roundEnded); guard at top of stabilizeRigPhysics; pursuit
  branch in the morphs listener (both call prepareProxy + return).
- **morphs.server.luau** (+66/-1): "dante" in characterNames; si-falta
  pursuitBridge require block after morphsRemote (character/host/health);
  case-insensitive selectionDummy fallback; dante {HipHeight 1.75} in
  outlaikIsDumb; final block before takenCharacters: ensureLobbyGUI +
  healthBridge.attach for ALL morphs + isPursuitName check →
  pursuitCharacter.attach.
- **hitReg.server.luau** (+103 appended): do block creating
  pursuitDamageRequested si-falta in global/signals + listener: attacker
  damage stat += ; victim protection tags; chain evasion (consume all) →
  shield → temporalHealth → health.Value + hitAnimation + setHurtFrame +
  bloodyHitParticles + wounds reveal. NO melee stun/knockback (movesets do
  their own visuals; this is the DAMAGE chain only).
- **dataStorage.luau** (+37): names+=dante; survivors+=dante; characters.
  dante={-0.2,16,6,30}; animations.dante all 0 (placeholders, documented);
  abilityIcons danteQuickSwing=93128054651045 danteWingbeat=13456497554.
- **healthbars/shortcuts.luau** (+5): characterInfo.dante {danteQuickSwing,
  danteWingbeat, nil, UDim2(-0.03,0,-0.1,0)}.
- **abilityBasics/init.luau** (+6): elseif v4=="dante" then return (before
  the blaze else).
- NEW **abilityBasics/dante/init.luau**: stub returning {setDanteVariables
  = noop} so require(script["dante"]) never errors.

### 10.3 Architecture decisions (WHY — do not relitigate)
- GRAFT (avatar=proxy) over REPLACEMENT (player.Character=clone): the whole
  TD client (animator/abilities/healthbars closures) captures the first
  character instance; replacing player.Character breaks every captured
  upvalue. Graft keeps player.Character instance stable across morphs —
  zero client regressions. PursuitCore fidelity preserved by nesting the
  original rig inside (like Session 9/10 design).
- Dante gets NO TD ability buttons: his moves come from the copied
  InputControl (original UI/keybinds/icons). The abilities/init morphed
  closure hangs on v58 WaitForChild(arm1...) for pursuit chars — accepted
  (blocks only that closure; the TD ability HUD simply never appears for
  him — intended).
- The copied InputControl needs a 1-LINE patch (team folder via
  char:GetAttribute("PursuitTeam") or char.Parent.Name) + a ServerRemote
  RemoteEvent created inside it (lost with dump). Both in GUIA_SESION11 §3.
- DealDamage validator is killer-side only (victim must be exe/minion):
  pursuit User moves must never hurt other survivors.
- DataManager stub is a FILE (Server/ProfileFolder/DataManager.luau),
  not runtime-created: scripts cannot set .Source at runtime.

### 10.4 Key facts for the next session
- The user's nucleo.rar THIS session ≠ Session 8's: it now contains ONLY
  CameraScripts + CharacterMovesets/{InputControl, Terminators} (83 files,
  NO Users movesets, NO GameModules). GameModules + CharacterDescriptions
  live in repo's StarterGui/StarterGui.rar (extract at work/startergui/).
  Users/Dante movesets exist ONLY in the user's Studio copy of PursuitCore
  (or the old Session 8 zip they still have) — GUIA tells them to copy from
  Studio. Old full-dump = upload/nucleo.rar was overwritten by the new one.
- Dante canonical stats (CharacterDescriptions.luau): Health 100, Walk 16,
  Run 30, LMS "Double all stun times", Quick Swing (stun 1s, cd 22, icon
  93128054651045), Wingbeat (leap in camera dir; hit terminator ⇒ cd -10s;
  stun 1.5s; cd 20/30, icon 13456497554).
- Original FacialExpressionsModule semantics (decompiled, work/startergui/
  GameModules/FacialExpressionsModule.luau): ChangeExpression(player, expr,
  dur) server-only; Face decal = Character.Face.Face (Decal).Texture; revert
  task.delay(dur) → Downs>0 ? Neutral : LastLife. DamageModule line 266
  calls ChangeExpression(player,"Hurt",3) on damage>0. "Downs" = REMAINING
  downs (line 290: Downs<=0 ⇒ "Killed" 10pts, else "Downed" 5pts) — NOT a
  counter of downs used. Our faceBridge maps Downs start=1, first downed
  ⇒ 0 (TD has 1 down per life).
- Original CharModule.SetChar (work/startergui/GameModules/CharModule.luau):
  clone=(skin|container).StarterCharacter:Clone(); SetPrimaryPartCFrame at
  old char; clone.Name=player.Name; DisplayName; DisplayDistanceType None;
  CustomJumpPower or 60; BreakJointsOnDeath false; Hurtbox clone+weld;
  CollisionGroups UserPlayer/TerminatorPlayer; player.Character=clone;
  UsernameLabel on Head; Universal.CharScripts; applyCharacterScripts;
  parent workspace.Players[folder]; ChangeCam; states Dead/FallingDown/
  Climbing off; AutomaticScaling false; wait Stats; require movesets;
  InputControl clone→Backpack.
- morphs flow order for pursuit chars: graft re-parents container children
  into avatar (FacialExpressions ModuleScript NOT grafted — stays in
  discarded clone; faceBridge reads the ORIGINAL from ServerStorage — same
  pattern as the original game reading ServerStorage.CharacterFolders).
- TD init.server.luau auto-requires ALL descendants of Server/game
  (GetDescendants loop line 13-17) — pursuitBridge modules load at startup;
  Server/ProfileFolder is NOT under game (existence only, correct).
- morphs tags order: AddTag(characterName)+AddTag("morphed") happen
  synchronously BEFORE RigConverter's 0.3s wait — pursuit tag
  ("pursuitcore" set in attach) is always present when RigConverter checks.
- The td client "morphed" tag listeners fire for the pursuit char:
  animator uses animations.dante + characters.dante (both added, no nil
  errors); healthbars retry uses characterInfo.dante (added).

---

## 11. SESSION 12 (2026-12-23) — "Dante no se selecciona" FIX (SHIPPED)

> User report: selecting DANTE in the carousel "looks like it selects but the
> game acts like I chose nothing". Root cause found by asking for their Studio
> structure: TWO SIBLINGS named "Dante" in ServerStorage.characters — a Folder
> "Dante" (holding only FacialExpressions) and a Model "Dante" (the R15 rig).
> The Session-11 resolver (case-insensitive GetChildren first-match) picked the
> FOLDER (created first) as selectionDummy -> graft copied nothing (ModuleScript
> is not Folder/Config/Model) -> avatar hidden + tags added + attach() found no
> rig -> ghost player, no stage dummy (WaitForChild("dante dummy") hang),
> nothing visible = "nothing happened".

### 11.1 What was fixed (7 code files + docs)
- **pursuitStandard.luau**: NEW `resolveParts(tdName)` — THE single source of
  truth for finding pursuit parts. Accepts 3 layouts: (A) container
  {FacialExpressions, StarterCharacter(rig), CharacterScripts?}, (B) SIBLINGS
  same-name Folder{faces} + Model(rig) [the user's real layout], (C) Model(rig)
  with faces inside. Returns {rig, container, facesModule}; warns if
  ServerStorage has 2+ "characters" folders (breaks ALL TD lookups) or no
  characters folder. Also warns naming the 3 valid layouts when rig missing.
- **morphs.server.luau**: PURSUITCORE_NAMES hard guard list (dante) — if the
  name is whitelisted but the bridge folder is missing -> selectionError child
  + warn + return (no more ghost). Pursuit chars: resolveParts -> rigClone ->
  selectionDummy=nil; the TD clone/graft/joint-migration/scale path is SKIPPED
  (guards on newMorphedCharacter/isOMMap/morphHumanoidRootPart/dummyTorso);
  rig injected as DIRECT CHILD of the avatar at the graft step. Guard
  `if not selectionDummy and not pursuitRigClone`. Final pursuit check uses
  the top-loaded standard (no re-require). standard added to the si-falta
  load block (pursuitBridge.standard).
- **pursuitCharacter.luau**: attach step [6] container via resolveParts
  (fallback to old findContainer); better warn when rig not in avatar.
- **faceBridge.luau**: loadFaces tries resolveParts().facesModule FIRST (any
  layout), then the legacy direct lookup, then REGISTRY.faces.
- **pursuitHost.luau**: provisionSelectionDummies — si-falta creates
  "<name> dummy" in ReplicatedStorage.dummies.selection for every REGISTRY
  entry, cloned from the real rig: anchored, PrimaryPart=HRP, Humanoid
  DisplayDistanceType None, + "controller" (AnimationController+Animator —
  the client contract). Runs in task.spawn retrying up to 30s for
  ServerStorage.characters (init.server requires modules concurrently and may
  run BEFORE morphs moves workspace.characters).
- **StarterGui/client/selection/init.luau**: v67 heights table += lilac
  (pre-existing crash: setSelectionDummy does Vector3.new(0, v67[char], 0)
  UNGUARDED for survivors -> error) + dante = 5 (tunable).
- **StarterGui/client/dataStorage.luau**: characterIcons.dante =
  {QuickSwing icon, Wingbeat icon, repeat} (official origin icons; loadout GUI
  portrait was hidden without it).
- **StarterGui/client/default.luau**: dante added to the keepJumpActive tag
  list (TD 1.8s jump-cooldown-on-land does not apply — faithful to origin).

### 11.2 KEY new facts (do not forget)
- **selectionError recovery (native TD)**: the client's selection screen
  listens character.ChildAdded; a child named "selectionError" makes the
  select buttons VISIBLE AGAIN. Server silent `return`s never used it — our
  pursuit failure paths now parent a StringValue "selectionError" (Debris 2s)
  so a failed selection is re-tryable instead of a dead screen.
- **dummies.selection client contract** (setSelectionDummy): clone of
  "<tag> dummy" must contain HumanoidRootPart + child "controller"
  (AnimationController — passed to createAnimation -> LoadAnimation); dummy
  height offset comes from the v67 table in selection/init.luau (MISSING ENTRY
  = runtime error for survivors — exe path is guarded, survivor path is NOT).
- **GetChildren order = creation order**: with duplicate child names the
  FIRST created wins every FindFirstChild/loop — the user's Folder beat the
  rig Model. Never rely on "the Model will be found".
- **init.server.luau requires ALL Server/game ModuleScripts concurrently**
  (task.spawn per module) — any module needing ServerStorage.characters (moved
  from workspace by morphs AT ITS LOAD) must retry/defer, not assume.
- **TD dummies live in workspace.characters in Studio**; morphs moves that
  folder to ServerStorage at load (line 20-22). If the user ALSO creates a
  ServerStorage.characters by hand, TWO "characters" folders exist and every
  lookup uses the first one -> resolveParts warns about this now.
- The avatar graft appends the rig LAST among children, so
  hidePlayerParts(currentCharacter) — which searches RECURSIVELY — always
  finds the avatar's OWN Head/HumanoidRootPart first (R6 or R15 avatar) and
  never touches the rig's. Fragile but verified for both rig types.
- OM maps: pursuit rigs are NEVER scaled (isOMMap guard skips ScaleTo for
  pursuit; pre-existing bug for container-style pursuit chars also fixed by
  the same guard). Proxy HipHeight still x1.25 via outlaikIsDumb.

### 11.3 Files delivered Session 12 (zip contents = ONLY these)
Server/game/morphs.server.luau, Server/game/misc/pursuitBridge/
{pursuitStandard,pursuitCharacter,pursuitHost,faceBridge}.luau,
StarterGui/client/selection/init.luau, StarterGui/client/dataStorage.luau,
StarterGui/client/default.luau, docs/CACHE.md, docs/LEARNING.md,
GUIA_SESION12.md. (healthBridge/statsProvider/rigAdapter/abilities/dante
stub/hitReg/RigConverter/healthbars NOT touched this session — Session 11
versions still valid.)

## 12. SESSION 13 (2026-12-23) — bridge install made bulletproof (SHIPPED)

> User report: console screenshot with the S12 warning repeating on every
> Dante selection attempt: "[PursuitCore] El personaje dante esta en la
> whitelist pero Server/game/misc/pursuitBridge NO esta instalado..." plus
> "[RigStabilizer1] Fix aplicado a AmyRose_Dm0" (a NORMAL TD native fix line).
> DIAGNOSIS: the warning firing per attempt PROVES morphs.server.luau fully
> initialized (a hung loader would show NO warning at all — infinite yield on
> a missing folder/child). So in the user's Studio the folder AND the 4
> directly-required children EXIST, but one `require()` threw or returned
> nil inside the S12 pcall — which swallowed the error SILENTLY. The GitHub
> repo (fetched same day, commits 9f2bbb6 S11 + e9b5d4b S12, both pushed
> 2026-12-22 ~22:12, one minute AFTER the 22:11 test) contains ALL bridge
> files BYTE-IDENTICAL to our deliveries — repo state != Studio state; the
> zip is applied by hand and something in the folder (empty/truncated paste,
> Script instead of ModuleScript, renamed child) failed to load.

### 12.1 What was shipped (3 code files + docs)
- **Server/game/misc/pursuitBridge.luau — NEW SINGLE-FILE EDITION**: all 7
  bridge modules merged into ONE ModuleScript (~85 KB, 2153 lines). Install
  = create ModuleScript "pursuitBridge" inside game/misc + ONE paste.
  - Merge method (scripts/build_pursuitbridge_single.py): each module body
    copied byte-identical except 3 surgical sibling-lookup replacements
    (pursuitCharacter.siblings(), faceBridge.loadStandard(), pursuitHost's
    provisionSelectionDummies require) — all redirected to an internal
    `Registry` table keyed by the OLD folder filenames, so lazy
    `get("pursuitStandard")` logic works unchanged. Each body wrapped in
    `local X = (function() ... end)()`; build order rigAdapter ->
    pursuitStandard -> healthBridge -> statsProvider -> faceBridge ->
    pursuitHost -> pursuitCharacter (all cross-refs are lazy,
    no load-time cross-calls). ZERO internal require/WaitForChild remain
    (verified on comment-stripped code; the only 3 `require(` left are the
    LEGIT dynamic ones: faceBridge x2 on the user's FacialExpressions
    ModuleScript, statsProvider x1 on Server/game/stunning).
  - Public API = same keys the folder loader built (character/host/health/
    standard) + extras (rig/stats/faces/registry). require() is cached by
    Roblox, so morphs and RigConverter requiring the same ModuleScript run
    its body (incl. host.init()) exactly once.
- **morphs.server.luau — S13 diagnostic dual-path loader** (block at the
  top, after morphsRemote): prefers a ModuleScript named "pursuitBridge"
  (case-insensitive GetChildren scan) over a Folder; prints when BOTH exist
  ("se usa el ModuleScript... puedes borrar la carpeta vieja"). No
  WaitForChild ANYWHERE (no infinite-yield landmine). Failure modes now
  produce EXACT Spanish console messages at SERVER START (not at selection
  time): misc missing / nothing named pursuitBridge / wrong ClassName /
  ModuleScript exists but fails to require (error text included — catches
  empty & truncated pastes) / folder incomplete (per-module "falta" or
  "es Script (debe ser ModuleScript)") / folder complete but a module fails
  (error text). Success prints "pursuitBridge cargado (ModuleScript unico,
  Sesion 13): Dante disponible." (or "(carpeta de 7 modulos)").
  Selection-time warning reworded to point at the startup message. The
  result table is SHAPE-VALIDATED (bridgeOk: character/host/health/standard
  must be tables) — a module returning nil is as fatal as a throw and is
  now reported instead of silently disabling Dante.
- **RigConverter.server.luau — S13 dual-path loader**: same ModuleScript-
  first preference; on ModuleScript it takes `result.standard`; failure
  warns "[RigStabilizer]: ... NO tendran proteccion R15". Legacy folder
  path unchanged. (Without this, a single-file install would have silently
  lost the anti-R15 bypass = wrecked Dante.)

### 12.2 NOT touched (still valid / by design)
- Folder edition Server/game/misc/pursuitBridge/*.luau — UNCHANGED and still
  fully supported by the dual-path loaders (user's GitHub repo has them).
  pursuitHost.luau:448 still has WaitForChild("pursuitStandard") but the
  landmine is DEFUSED: the S13 loader validates all 7 children exist BEFORE
  requiring anything, and morphs only requires pursuitHost when
  pursuitStandard was found+loaded. Do not "fix" the folder files without
  re-running the S13 analysis.
- hitReg.server.luau, healthbars, abilities, client files — untouched
  (verified byte-identical to the repo clone).

### 12.3 Session 13 zip contents (ONLY these)
Server/game/misc/pursuitBridge.luau (NEW), Server/game/morphs.server.luau
(modified), Server/global/RigConverter.server.luau (modified), docs/CACHE.md,
docs/LEARNING.md, GUIA_SESION13.md. Download:
download/sesion13-puente-archivo-unico.zip.

### 12.4 Acceptance test (user)
Studio Play -> server console MUST show, in order:
"[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13)..." AND
"[RigStabilizer]: Estándar PursuitCore detectado..." (both loaders!), then
"[PursuitCore] Host listo..." and "[PursuitCore] Dummy de seleccion 'dante
dummy' creado...". Selecting DANTE -> dummy on stage + "Dante attach
completo". If instead a [PursuitCore] WARN appears at startup, it names the
exact problem (missing / wrong type / failed require with error text).

## 13. SESSION 14 (2026-12-23) — "el error exacto no me sale" → live diagnosis (SHIPPED)

### 13.1 User report that triggered it
Dante still refuses to select (buttons come back = designed cancellation, no
red error). New console evidence (user screenshot 22:30:29-31):
  [PursuitCore] "dante no se selecciono: el puente NO cargo. Mira el mensaje
  [PursuitCore] que aparecio AL INICIAR el servidor" (= morphs.server.luau
  L379, Session 13 edition running). The user CANNOT find that startup
  message among hundreds of console lines, so from their side "el error
  exacto no me sale" — the diagnostic pointed at a log they can't locate.
Also confirmed harmless/normal: [RigStabilizer] "Fix aplicado a AmyRose_Dm0
(Movimiento libre restaurado)" = RigConverter L233 applying the normal TD
fix to their regular character at spawn. Not Dante-related.
VERIFIED BEFORE SHIPPING: user's GitHub push b01b37b — pursuitBridge.luau
(85298 B), morphs.server.luau, RigConverter.server.luau all byte-identical to
the Session 13 delivery. So the bridge CODE is complete; the failure lives in
the STUDIO INSTALL STATE (ModuleScript missing / created as Script / empty
paste / only the old broken folder). Only the game itself can reveal which.

### 13.2 What was shipped (1 code file + docs)
Server/game/morphs.server.luau ONLY (1143 lines):
- Loader block rewritten (L34-246):
  * pursuitBridgeReason / pursuitBridgeFix captured in EVERY branch
  * bridgeWhy(): names the missing key ("sin .character") instead of the
    useless "table: 0x..." tostring
  * livePursuitDiagnosis() (L76): live re-scan of game/misc + re-require in
    pcall + #Source size probe; returns a line-by-line report
  * RESUMEN DE ARRANQUE warn (L244) = LAST line of the loader block
- Selection-time branch (L499-510): calls livePursuitDiagnosis() and warns
  each line right at the moment of the failed selection — bottom of the
  console, exactly where the user is looking
- selectionError.Value now carries the reason (native client ignores the
  value; mechanism unchanged, still restores the buttons)
- All Session 13 branch messages kept verbatim (plus the new reason vars).

### 13.3 NOT touched
pursuitBridge.luau (single file), RigConverter.server.luau, client
selection/dataStorage/default — byte-identical to the Session 13 state.

### 13.4 Session 14 zip contents (ONLY these)
Server/game/morphs.server.luau (modified), docs/CACHE.md, docs/LEARNING.md,
GUIA_SESION14.md. Download: download/sesion14-diagnostico-en-vivo.zip

### 13.5 Acceptance test (user)
Play -> read the LAST [PursuitCore] line of startup:
  - OK case: "[PursuitCore] pursuitBridge cargado (ModuleScript unico,
    Sesion 13): Dante disponible."
  - FAIL case: "[PursuitCore] RESUMEN DE ARRANQUE: el puente NO cargo.
    MOTIVO EXACTO: <reason>. ARREGLO: <fix>" — first thing to read, ever.
Then select Dante:
  - bridge fine -> selection dummy on stage + "Dante attach completo"
    (unchanged behavior).
  - bridge nil -> a 10-line "DIAGNOSTICO EN VIVO" block appears at the bottom
    of the console (points 1-5 + ARREGLO). That block IS the fix
    instruction; apply it, re-Play, re-test.

## 14. SESSION 15 (2026-12-23) — ROOT CAUSE FOUND & FIXED: syntax errors in the bridge itself (SHIPPED)

### 14.1 What the live diagnosis (S14) revealed
User screenshot: require fails with Roblox's generic "Requested module
experienced an error while loading". With the repo byte-identical to the
S13 delivery, suspicion moved to MY OWN FILE — correct: the bridge itself
had syntax errors since its birth (folder edition S10 AND single-file S13).
Diagnosis toolchain brought into the sandbox: official Luau 0.751 binaries
(GitHub releases work from the sandbox: /releases/latest redirect -> tag,
asset URL pattern luau-ubuntu.zip). Copied persistent at
tools/luau/{luau,luau-compile,luau-analyze} — future sessions MUST
compile-check every .luau with them; scripts/luau_validator.py is only a
smoke test (it BALANCED fine on broken code — state machines cannot catch
grammar errors like ambiguity).

### 14.2 The actual errors (official compiler, verbatim)
pursuitBridge.luau(1704,17) and (1988,17):
  "Ambiguous syntax: this looks like an argument list for a function call,
   but could also be a start of new statement; use ';' to separate statements"
Same pattern in the folder edition: pursuitCharacter.luau(169,17),
pursuitHost.luau(402,17). Pattern rule: a statement STARTING with '(' after
a statement whose last token is a VARIABLE (callable) is ambiguous; after a
string literal or keyword it is not (why only 4 of the 10 leading-paren
statements in the file were illegal). Roblox require() wraps the syntax
error into the generic message under pcall — hiding the root cause since
Session 10 ("el puente NO esta instalado" era falso; nunca PUDO cargar).

### 14.3 Fix (4 one-character edits, exactly what the compiler prescribes)
Append ';' to the preceding line:
- pursuitBridge.luau:1703 'inst.Name = name' -> '...name;'
- pursuitBridge.luau:1987 '(weld :: any).Part0 = rootPart' -> '...rootPart;'
- pursuitBridge/pursuitCharacter.luau:168 '(weld :: any).Part0' -> +';'
- pursuitBridge/pursuitHost.luau:401 'inst.Name = name' -> +';'
Verification chain (all green):
  1. luau-compile: 3 files, 0 errors.
  2. REAL-RUNTIME load test: module body executed in luau CLI with stub
     Roblox globals (scripts/rt15/combined_test.luau) -> returns the API
     table with all 8 keys (character/faces/health/host/registry/rig/
     standard/stats). "Host listo" prints TWICE at load (provision called
     from two sections; idempotent, harmless — expected in console too).
  3. Sweep of all previous deliveries (morphs S14, RigConverter S13,
     client selection/dataStorage/default S12): all compile OK.
  4. Full-repo sweep (376 files): 2 PRE-EXISTING errors in files never
     touched by us (NOT fixed, reported to user): movementGuard.server.luau
     (446,10) uses 'ñ' (U+f1) as an identifier; springHandler_HILLTOP.
     server.luau (126,1) extra 'end'. Both fail to compile in Roblox too.

### 14.4 Session 15 zip contents (ONLY these)
Server/game/misc/pursuitBridge.luau (modified, 2 chars),
Server/game/misc/pursuitBridge/pursuitCharacter.luau (modified, 1 char),
Server/game/misc/pursuitBridge/pursuitHost.luau (modified, 1 char),
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION15.md.
Download: download/sesion15-fix-sintaxis-real.zip

### 14.5 Acceptance test (user)
Apply -> Play. Startup MUST show: "pursuitBridge cargado (ModuleScript
unico, Sesion 13): Dante disponible." + "Estándar PursuitCore detectado" +
"Host listo..." (twice is normal) + "Dummy de seleccion 'dante dummy'
creado". Select DANTE -> dummy on stage, "Dante attach completo (rig R15
nativo + puente)", character becomes Dante (tail+wings, no invisibility).
The S14 live diagnosis block should NOT appear anymore (it only fires on
bridge failure).

## 15. SESSION 16 (2026-12-23) — the 4 post-selection problems (SHIPPED)

### 15.1 User report (after S15, Dante finally selects)
Four problems, all diagnosed in code before touching anything:
1. No intro/running during selection like other survivors.
2. Cannot move AT ALL once the round starts.
3. Character never resets at round end (others reset immediately).
4. "Why does the kill test reset the exe player? It should only kill the exe,
   not the player's humanoid (dying = reset)."

### 15.2 Root causes found (per problem)
P2+P1(stage): the nested rig keeps an ACTIVE R15 Humanoid welded to the
  proxy HRP -> two humanoids fight for balance/height -> character freezes
  (never runs in selection, stuck in round). Compounded if the user's model
  came with Anchored parts (welded anchored rig freezes the assembly).
P3 (double, both mine): (a) prepareProxy DISABLED the Dead state on the
  proxy humanoid -> Died can never fire -> no auto-respawn; (b) healthBridge
  restored the mirror 0.1s after any foreign write -> rounds.luau's kill
  (hum.Health=0 at round end / escape) was "revived" away. TD resets BY
  KILLING (rounds.luau:223 & :502), it never LoadCharacters there.
P1 (intro screen): dataStorage.animations.dante = all 0 placeholders ->
  the intro ViewportFrame animates the dummy with id 0 (stiff dummy).
P4 (NO code bug): DEBUG_KILLEXES (AmyVariantGUI "MATAR EXES (TEST)" button)
  fires variantRemote -> AmyVariantSystem zeroes display health+blood (NEVER
  touches the humanoid) -> downed.server onHealthChanged -> exe branch ->
  handlePlayerDeath (freeze + spectate, no LoadCharacter) -> rounds.luau
  match loop: "not hasExe -> shouldEnd" (no living exe = Game Over) ->
  endRound resets EVERYONE incl. the exe player. The reset the user sees IS
  the round-end Game Over reset — the kill test never kills the humanoid.
  Changing it = game-design change (round without exe), offered, not applied.

### 15.3 Fix shipped (16 edits, 5 code files, both editions kept in sync)
- pursuitStandard.luau + single (A): prepareProxy no longer disables Dead on
  the proxy (comment explains: TD resets by killing; disabling = never resets).
- pursuitCharacter.luau + single (B1/B2): every rig BasePart gets
  Anchored=false + Massless=true in the attach loop; rig Humanoid goes to
  Physics state (pcall) + WalkSpeed=0 + AutoRotate=false — the rig is a
  VISUAL PUPPET, zero balance forces, the proxy alone drives physics.
- healthBridge.luau + single (C1-C4): applyMirror gains a state.dead guard;
  state table gains dead=false; onForeignHealthChange treats newHealth<=0 as
  KILL INTENT (zeroes the TD health value so the downed chain sees it, flags
  dead, NO damage re-inject, NO mirror restore); Died handler now sets
  state.dead (mirror stops after death).
- intro/init.luau client (D): run animation falls back to the game's default
  run (136766999330568, the same one DummySpawnerSystem uses) when a
  character has no run animation loaded (dante = 0 placeholders).
Verification: luau-compile clean on all 5; runtime harness (scripts/rt15)
loads the single-file bridge and returns all 8 API tables.

### 15.4 NOT touched
morphs.server.luau, RigConverter, rounds.luau, downed.server.luau,
DummySpawnerSystem (dante already falls back to DUMMY_ANIMS.default),
dataStorage.animations.dante (left as 0s on purpose — see guide: real Dante
animation IDs must come from the user's model in Studio).

### 15.5 Session 16 zip contents (ONLY these)
Server/game/misc/pursuitBridge.luau, Server/game/misc/pursuitBridge/
{pursuitStandard, pursuitCharacter, healthBridge}.luau,
StarterGui/client/secondary/intro/init.luau, docs/CACHE.md, docs/LEARNING.md,
GUIA_SESION16.md. Download: download/sesion16-4-problemas-post-seleccion.zip

### 15.6 Acceptance test (user)
Select Dante: he must RUN/WALK around the selection stage like the others
  (P2 gone). Round start: full movement (WASD). Round end: Dante resets
  immediately like everyone (console may show the new healthBridge line
  "muerte externa aceptada"). Intro screen: Dante's dummy runs across.
  Kill test on exe: exe dies (frozen corpse + spectate), round ends Game
  Over, everyone (incl. exe player) resets together — by design (P4).

## 16. SESSION 17 (2026-12-23) — "Dante still cannot move" → animator chain hang fixed + movement guards (SHIPPED)

> User report: after S16, Dante STILL cannot move at all ("como anclado").
> Evidence: console screenshots — (1) intro:180 "attempt to get length of a nil
> value"; (2) SIX infinite-yield warnings: mechanics L225/L295 (torso),
> abilities L26 (arm1), default L414, headRotation L65, playerSounds L28 (leg1).
> Repo state verified: user HAS uploaded ALL S11-S16 work (commits 9f2bbb6 →
> 2319aba), both bridge editions contain the S16 rig-puppet code.

### 16.1 ROOT CAUSE (the one that freezes him — proven in code)
`animator/playerSounds/init.luau` L28-29 waits `WaitForChild("leg1"/"leg2")`
SYNCHRONOUSLY inside `setPlayerSounds`, which `animator/init.luau` L161 calls
INSIDE the "morphed" tag callback. Dante's proxy is R15 (no R6 leg folders) →
**infinite yield → the callback thread dies right there** → lines 162-361 of
animator/init.luau NEVER RUN for him, including:
- L172-175 `movement.lockClimbingMovement` / `setRunningMechanic` /
  `setMovementAttributes` / `setSpeedAttributes` — **setMovementAttributes is
  THE movement controller** (WalkSpeed/canMove/canJump/canRun/isRunning wiring);
- every animation/state connection below.
Result: Dante only ever got the one-time WalkSpeed at L65 and NOTHING that
manages/protects it afterwards — any 0-writer or stuck state froze him forever.
The other 5 yields (mechanics/headRotation/default/abilities) were parallel
hangs, each silently killing its own subsystem (water drowning, shields,
tilting, HUD cleanup).

### 16.2 Fix layers (defense in depth — 11 code files + docs)
1. **playerSounds/init.luau**: leg1/leg2 → `FindFirstChild or
   WaitForChild(_, 2)` + nil-guards on the shadow shoe effects. THE critical
   fix: the animator chain now completes for pursuit chars.
2. **animator/init.luau** (+speed floor after L65): client-side 1 Hz loop,
   pursuitcore-tag-gated: if WalkSpeed <= 0 AND canMove/isDowned/isDead/
   isStunned do NOT ask for it → restore stats.walkingSpeed (or 16). CLIENT
   side on purpose: canMove is written client-only (intro), the server cannot
   see it — a server-side floor would fight the intro freeze.
3. **mechanics.luau** (4 spots), **headRotation/init.luau**, **default.luau**
   (tilting), **abilities/init.luau**: all morphed-callback R6 part waits →
   FindFirstChild + 3s timeout + nil-guard/early-return. abilities exits clean
   (accepted S11 design: no TD HUD for pursuit chars — now WITHOUT the leak).
   mechanics: the "water" connection now wires for Dante too (drowning works).
4. **intro/shortcuts.luau**: dante tips table (fixes the intro:180 red error:
   requestTips("dante") returned nil → `#tips` exploded) + generic-tips FALLBACK
   in requestTips — the functional test caught a PRE-EXISTING bug: sallyspect,
   vanilla, fiona, maria, whisper, tangle and lilac ALSO returned nil (the
   same red error for 7 more characters today). 26/26 selectable characters
   now return tips (verified by executing the delivered file with lupa).
5. **dataStorage.luau**: animations.dante.run 3→4 placeholders (TD reads
   run[1..4]; exeRun was nil — insurance).
6. **morphs.server.luau** (+9 lines before selectionDummy): if the character
   carries "pursuitcore" but the NEW selection is a TD character → remove the
   tag (force-select after Dante would otherwise leave the tag stuck: RigConverter
   would prepareProxy a TD rig + the client floor would stay active for it).
7. **pursuitCharacter.luau + pursuitBridge.luau (BOTH editions, same inserts)**:
   - attach: proxy unfreeze (PlatformStand=false, Sit=false, AutoRotate=true,
     WalkSpeed floor 16 if <= 0);
   - rig Humanoid StateChanged re-forcer → Physics (S16's one-shot ChangeState
     can revert on landings; two-humanoid fight returns if it does);
   - SERVER movement guard, 1 Hz, pursuitcore-gated: frees stuck
     PlatformStand/Sit (skipped when downed/stunned/dead/knocked/grabbed/
     ragdolled or HRP intentionally Anchored = torture/Requiem/KingCrimson),
     un-anchors+Massless any re-anchored rig part (rig welded+anchored =
     frozen assembly), throttled warns (1/5s);
   - diagnostic print 3s post-attach: "Diagnóstico de movimiento de Dante:
     WalkSpeed | PlatformStand | Sit | HRP anclado | rig parts anchored".

### 16.3 Verification stack (this session)
- REAL Lua compile (lupa 2.7 LuaRuntime `load()`): the 8 pure-Lua client files
  COMPILE (decompiled files carry no Luau-only syntax). morphs + both bridge
  files use Luau syntax (type annotations, +=) → covered by the baseline-
  validated Python block-balance checker (scripts/luau_check.py, 11/11 pass,
  validated against known-good originals first).
- Behavior tests (lupa, 1:1 transcribed logic + Roblox mocks): 9/9 PASS —
  no-hang for legless rigs, instant find for TD rigs, floor restores 0→16,
  floor respects intro canMove=false, guard frees PlatformStand, guard
  respects downed + intentional HRP anchor, rig un-anchor works.
- Line-by-line `git diff -w` review of every hunk (git alignment noise was
  double-checked with repr dumps of the real file — S11 lesson applied).

### 16.4 Session 17 zip contents (ONLY these)
StarterGui/client/animator/{init.luau, playerSounds/init.luau},
StarterGui/client/secondary/{mechanics.luau, headRotation/init.luau,
intro/shortcuts.luau}, StarterGui/client/abilities/init.luau,
StarterGui/client/default.luau, StarterGui/client/dataStorage.luau,
Server/game/morphs.server.luau, Server/game/misc/pursuitBridge.luau,
Server/game/misc/pursuitBridge/pursuitCharacter.luau, docs/CACHE.md,
docs/LEARNING.md, GUIA_SESION17.md.

### 16.5 Acceptance test (user — see GUIA_SESION17.md §5)
1. Console at startup: no "[PursuitCore]" warnings.
2. Select Dante → after ~3 s the line "[PursuitCore] Diagnóstico de movimiento
   de Dante: WalkSpeed=… | PlatformStand=false | Sit=false | HRP del proxy
   anclado=false | partes del rig ancladas=0" MUST appear.
3. WASD: Dante walks/starts running (Shift to run at 30) during selection AND
   after round start. Intro screen: he freezes like everyone (canMove) and
   releases after.
4. NO infinite-yield warnings about torso/arm1/leg1 (headRotation:65,
   playerSounds:28, mechanics:225/295, default:414, abilities:26 all gone).
5. No red intro error; Dante's tips show on the intro screen.
6. If he STILL cannot move: copy the Diagnóstico line + anything the
   "[PursuitCore] Guardián de movimiento:" / "Piso de velocidad" warns print —
   that pinpoints the remaining writer. Remaining unknown: the user's
   ReplicatedStorage.CharacterMovesets.InputControl copy (never seen in any
   dump — if the freeze survives S17, paste its init.client.luau in the next
   chat: a ControlModule:Disable() in it would be the last suspect standing).

## 17. SESSION 18 (2026-12-23) — "keys don't move Dante but pushes do" → post-stun WalkSpeed=0 leftover (SHIPPED)

> User report: Dante STILL cannot move; the exe clone's hits PUSH him around
> (proving he is NOT anchored), but keyboard movement does nothing. User
> suspected the hits ("los hip") — CONFIRMED: it IS hit-related.

### 17.1 Root cause (verified in code — the exact symptom mechanism)
1. `stunning.luau applyStunEffectsToCharacter` (L447) sets `WalkSpeed=0`,
   `JumpPower=0`, `AutoRotate=false` on stun; a 0.1 s watcher re-applies while
   the tag "stunned" is on.
2. `removeStunEffectsFromCharacter` (L481) restores ONLY `AutoRotate` — the
   WALKSPEED RESTORE IS THE CLIENT'S JOB (animator/movement.luau reacts to
   stats.isStunned → setWalkSpeed). That chain runs from the animator's
   "morphed" callback — exactly the chain that breaks for pursuit chars
   (S17 hang, or any later death of the callback, or the copied InputControl
   fighting it). With the chain dead, WalkSpeed stays 0 FOREVER after the
   first stun that ends.
3. With WalkSpeed=0, movement.luau's Heartbeat velocity-forcer (L322-346)
   pins the character to ZERO velocity every frame while grounded
   (targetVel = MoveDirection * 0) — it only yields while a
   LinearVelocity/BodyVelocity pushes the HRP (isBeingPushed check). That is
   EXACTLY the reported symptom: the clone's knockback (LinearVelocity
   "knockback", applyServerSideKnockback L499) pushes Dante, but keys do
   nothing. "Anchored" is disproved by the pushes; the proxy is fine.
4. Knockback push while WalkSpeed=0 therefore does NOT mean the stun system
   is alive — it means physics + the forcer-bypass work and NOTHING restores
   speed. JumpPower is zeroed the same way (stun) and also never restored.
NOTE: `hrp.Anchored=true` (downed L94 / torture / KingCrimson) WOULD block
pushes too — user's evidence rules the anchored family OUT for this bug.

### 17.2 Fix (2 new layers; S17 layers unchanged and still in place)
- **NEW StarterGui/client/pursuitMovementGuard.client.luau** (LocalScript,
  standalone — requires NOTHING from the animator, survives any callback
  death): 0.5 s loop, pursuitcore-gated:
  a) speed floor: WalkSpeed<=0 / JumpPower<=0 without legit hold → restore
     (stats.walkingSpeed / stats.jumpPower, defaults 16/60); respects the
     intro freeze (stats.canMove==false — client-only attribute, that is WHY
     this layer must live client-side);
  b) instant PlatformStand / stuck-Sit (no SeatPart) release;
  c) ControlModule watchdog: move keys held + MoveDirection==0 for >1.5 s →
     require PlayerModule:GetControls():Enable() + warn naming the copied
     InputControl as suspect (the S17 "last suspect" is now auto-handled);
  d) full keyboard diagnostic line every 5 s while immobile-with-input
     (WalkSpeed/JumpPower/MoveDirection/PlatformStand/Sit/Anchored/canMove/
     isStunned/controls state/tags) — the line to paste if anything survives;
  e) whole tick pcall-wrapped: an error can never kill the guard (S17 lesson).
- **pursuitBridge.luau + pursuitCharacter.luau (BOTH editions, same inserts,
  +49 lines each)**: [SESION 18] post-stun hook — on tag "stunned" REMOVED,
  after 0.25 s, if no legit hold and HRP not anchored: WalkSpeed<=0 →
  config.walkSpeed (16), JumpPower<=0 → 60. Instant, server-side,
  intro-safe (intro freeze uses canMove, never the tag). Cleanup via
  AncestryChanged. Diagnostic print 3 s post-attach upgraded: + JumpPower,
  + full tag list.
- S17 client files NOT re-delivered (byte-identical to the S17 zip; only the
  2 bridge files + the new script + docs changed this session).

### 17.3 Verification (all green)
- luau-compile (official 0.751 binaries, re-downloaded to tools/luau): the 3
  delivered files + the 9 S17 files still in play: 12/12 OK.
- Runtime harness (scripts/rt18_guard_test_gen.py → rt18_guard_test.luau):
  executes the REAL guard source via loadstring with Roblox mocks; 12
  scenarios: TD untouched / restore 16 / stunned- intro- downed- dead-
  anchored-respected / PlatformStand+Sit freed / stats 22+75 honored /
  ControlModule.Enable called + warn + diagnostic printed / no internal
  errors / 12 ticks: **12/12 PASS**.
- Post-stun hook 1:1 transcription test (scripts/rt18_poststun_test.luau):
  restore 16+60, other-char ignored, re-stunned/downed/dead/anchored
  respected, client-already-restored → no-op, config 22 honored, Parent=nil
  safe, AncestryChanged disconnect: **12/12 PASS**.
- Full bridge load test (scripts/rt18_bridge_load.luau, S15-style stub env):
  module body executes, returns API table 8/8 keys, getConfig("dante").
  walkSpeed=16, attach present, S18 block + CollectionService local
  verified: **PASS**.
- Harness lessons (see LEARNING): fake os.clock must start >5 s (warn
  throttle) and advance >1.5 s per call (controls grace); LocalPlayer stub
  needs PlayerScripts→PlayerModule chain for getControls; every scenario
  step must reset ALL state (tag leakage caused a false alarm that the
  guard itself was fine).

### 17.4 Session 18 zip contents (ONLY these)
StarterGui/client/pursuitMovementGuard.client.luau (NEW),
Server/game/misc/pursuitBridge.luau (modified),
Server/game/misc/pursuitBridge/pursuitCharacter.luau (modified),
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION18.md.
Download: download/sesion18-golpe-congela-a-dante.zip.

### 17.5 Acceptance test (user — see GUIA_SESION18.md)
1. Apply zip → Play. Select Dante → after ~3 s: Diagnóstico line (now with
   JumpPower + tags). Walk (WASD) → walks; Shift → runs at 30.
2. THE test: let the exe (or clone) HIT Dante → after the stun wears off he
   MUST be able to walk again within ~0.5 s (console may print
   "[PursuitCore] Post-stun de Dante: WalkSpeed restaurado..." and/or the
   client guard's "WalkSpeed estaba en 0... restaurado").
3. While pressing keys and NOT moving (if it ever happens): the
   "Diagnóstico de teclado" line prints every 5 s — copy it to the chat.
4. If controls were being disabled by the copied InputControl: warn
   "ControlModule REACTIVADO (estaba DESACTIVADO...)" — then patch/remove the
   Disable() call in the user's ReplicatedStorage.CharacterMovesets.
   InputControl copy (still never seen in any dump).

---

## 18. SESSION 19 (2026-12-24) — Dante's REAL movesets runtime: adapted GameModules + no R6 clamps (SHIPPED)

> User's framing (locked): PursuitCore is a minimalist version of this same
> game lineage — so mechanics ADAPT to their TD equivalent (never reinvented),
> and size/range restrictions designed for small R6 bodies must NOT apply to
> the larger PursuitCore rigs ("the hip / model is bigger, so pursuit ones
> shouldn't be affected by the restriction"). Scope: ONLY what the copied
> movesets need to run without erroring.

### 18.1 What shipped (4 NEW files + 3 modified + docs)
- **StarterGui/GameModules/AnimHandler.luau** (NEW): adapted AnimHandler.
  LoadAnimation(humanoid, anim) same signature; prefers same-named Animation
  INSIDE the rig (recursive; Dante's rig stores anim children directly, not in
  an "Animations" folder); creates Animator if missing; pcall-wrapped.
- **StarterGui/GameModules/HitboxModule.luau** (NEW): adapted createHitbox.
  Server-side overlap (GetPartsInPart) with the EXACT volume the moveset asked
  (no R6 clamps: 4x5x6 quick swing, 7.5x7x7.5 wingbeat materialize as-is);
  returns the victim's Hurtbox part (v4.Parent = victim model -> moveset does
  damagemodule.Stun(v4.Parent...)); victim filter = killer-side only
  (exe/minion/decoy tags, alive, no iframes/invincibility/dead/downed);
  attacker self-parts never hit; createRadius kept for compat.
- **StarterGui/GameModules/DamageModule.luau** (NEW): adapted Stun/Damage.
  Stun -> TD official route stunning.ApplyStun(victimPlayer, duration) (the
  bridge's statsProvider already mirrors Stats.StunTime <-> tag "stunned" both
  ways, so copied movesets read what they expect); manual knockback ONLY as
  fallback if official route unavailable. Damage -> fires the existing
  "pursuitDamageRequested" signal (hitReg listener applies the official TD
  chain: evasion -> shield -> temporalHealth -> health + wounds) — one single
  damage path with the bridge's DealDamage. Killer-side guard inside.
  ToggleRagdoll = documented no-op (Dante movesets never use it; TD has its own
  knock/ragdoll systems). DataManager award calls stay no-op via existing stub.
- **StarterGui/GameModules/StatusEffectIndicators.luau** (NEW): same
  AddStatusEffectIndicator/RemoveStatusEffect signatures; TD has no GameGUI so
  it prints diagnostics ONLY in Studio (zero runtime cost); if the user ever
  copies the real GameGUI, it writes the status child si-falta.
- **pursuitBridge.luau + pursuitHost.luau (BOTH editions) + statsProvider.luau**:
  1. provisionFromMovesets now ALSO reads each move's Stats.Variables
     ({{name,type,default}}) and creates the values in Stats.Variables —
     Wingbeat's WingbeatJump/WingbeatReady existed as VALUES before, but the
     moveset-declared Variables are now provisioned from the moveset itself
     (require'd inside pcall; Dante movesets are pure {Stats, Function} tables,
     safe at require time);
  2. host.init provisions GameData.UserStacks si-falta (one IntValue=1 per
     pursuit REGISTRY name — the movesets read UserStacks.Dante.Value for the
     stack-scaling of stun: v18 = 1.5 - 0.1*(stacks-1));
  3. ensureLobbyGUI now reflects touch devices: Device.Value="Mobile" when
     TouchEnabled and no keyboard (copied InputControl + ClickPrompt UIs read
     it; Wingbeat's prompt has a MobileFrame);
  4. **ensureGameGUI(player) si-falta** (NEW, wired into attachPlayer): the
     copied InputControl's line 7 does gui = player.PlayerGui.GameGUI and
     clones AbilityFrame.Ability per move; reads JumpCooldown.LocalScript.Event
     + ExtraControls.Drop. TD players have no GameGUI -> InputControl would die
     at line 7. We provision a minimal functional one (Ability template with
     Icon/AbilityName/Keybind/Splatter/click sound, ExtraControls>Drop,
     JumpCooldown with LocalScript.Event BindableEvent + Timer NumberValue) —
     if the user copies the real PursuitCore GameGUI it is respected untouched.
  5. **R6 clamps REMOVED**: MakeHitbox OnServerInvoke no longer clamps size to
     0.1..30/axis nor range to 0..60 (kept NaN/negative guards only);
     DealDamage validator no longer enforces the fixed 25-stud attacker-victim
     distance (the hitbox overlap itself defines who is hit — the volume the
     move asked for IS the range). DEALDAMAGE_RANGE constant deleted.

### 18.2 Why this is "adapt the equivalent", not a rewrite
- The movesets themselves (Users/Dante/Quick Swing + Wingbeat + zombie
  Leap/Swing from the dump) run UNMODIFIED — user copies them from their
  PursuitCore Studio copy as-is (same as S11 guide step 4).
- Every adapted module keeps the ORIGINAL signatures the movesets call:
  createHitbox(player,size,offset,frames) -> part; DamageModule.Stun(victim,
  duration, knockback, sourcePos, attacker); AnimHandler.LoadAnimation(humanoid,
  anim); StatusEffectIndicators.Add/Remove; damage numbers route through ONE
  TD chain (pursuitDamageRequested), stun routes through ONE official
  ApplyStun. Nothing parallel invented.
- Killer-side rule preserved: pursuit User moves only affect exe/minion/decoy
  (TD hitReg's own rule for survivor attacks — mirrored in both DealDamage
  validator and adapted modules).

### 18.3 Verification (all green)
- luau-compile (official binaries re-downloaded to work/td/tools/luau):
  7/7 files OK (4 new GameModules + single-file bridge + statsProvider +
  pursuitHost folder edition).
- Runtime harness (work/rt19/run_tests.luau, sources inlined + loadstring with
  mocked DataModel): 15/15 scenarios GREEN — Stun routes ApplyStun(1.5) to the
  right player; garbage args safe; Damage fires signal(20) for exe and
  REJECTS survivor; StatusEffects no-GameGUI safe; AnimHandler loads through
  Animator + prefers rig-named Animation + nil-safe; HitboxModule returns exe
  Hurtbox, filters iframes/survivor/self, garbage-safe.
- Cross-surface check: Dante movesets' call surface = animmodule.LoadAnimation,
  damagemodule.Stun, datamanager.AwardPointsAndXP, hitboxmodule.createHitbox,
  statusmodule.AddStatusEffectIndicator/RemoveStatusEffect — all covered by the
  adapted modules + existing stub.
- ensureGameGUI structure checks: single-file & folder editions identical
  (template/ExtraControls/JumpCooldown.Event/Timer).

### 18.4 Session 19 zip contents (ONLY these)
StarterGui/GameModules/AnimHandler.luau (NEW),
StarterGui/GameModules/HitboxModule.luau (NEW),
StarterGui/GameModules/DamageModule.luau (NEW),
StarterGui/GameModules/StatusEffectIndicators.luau (NEW),
Server/game/misc/pursuitBridge.luau (modified),
Server/game/misc/pursuitBridge/statsProvider.luau (modified),
Server/game/misc/pursuitBridge/pursuitHost.luau (modified),
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION19.md.

### 18.5 Acceptance test (user — see GUIA_SESION19.md)
1. Copy from your PursuitCore Studio: ReplicatedStorage.CharacterMovesets
   (Users/Dante + InputControl with the S11 1-line PursuitTeam patch +
   ServerRemote) — the GameModules folder: use THIS zip's adapted files
   (do NOT copy the original GameModules over them).
2. Play, select Dante: Quick Swing (E) stuns the EXE ~1s (cd 22; sounds + axe
   fire/trail play from the rig); Wingbeat (Q) = camera-direction leap,
   invulnerable indicator, hit terminator -> big stun + cd reduction.
3. Moveset buttons render in the provisioned GameGUI (name/keybind/icon) and
   count down as cooldowns tick. On a phone the ClickPrompt shows MobileFrame.
4. If anything errors, the console lines prefixed [PursuitCore] pinpoint it.


---

## 19. SESSION 21 (2026-12-24) — "Dante no salta" FIXED (SHIPPED)

> User report: Dante walks and runs fine, but normal jump fails; spamming
> jump near a ledge sometimes makes him fall/jump. Movement was already OK
> (S17/S18) — this session was jump-ONLY.

### 19.1 Root cause (verified in code — the exact mechanism)
The TD stun (`Server/game/stunning.luau:472` applyStunEffectsToCharacter)
sets BOTH `WalkSpeed = 0` AND `JumpPower = 0` on the proxy Humanoid while
the tag "stunned" is on (watcher re-applies every 0.1s, line ~840). When the
stun ENDS, `removeStunEffectsFromCharacter` (line ~484) only restores
`AutoRotate` — NOTHING restores the two zeros. The official TD restorer is
CLIENT-side (`animator/movement.luau:221-236`): it writes JumpPower ONLY in
reaction to GetAttributeChangedSignal("canJump"/"jumpPower") — if those
attributes never change (they don't on stun end), the JumpPower=0 SURVIVES.
The S18 safety net (pursuitCharacter post-stun hook) DID restore JumpPower,
but only inside the same `if` chain as WalkSpeed — and the S18 client guard
(pursuitMovementGuard, 0.5s tick) usually restores WalkSpeed BEFORE the
server hook fires (0.25s after tag removal + replication). Result: server
hook sees WalkSpeed>0, skips the whole restore, JumpPower stays 0 forever.
Symptom match: "walks/runs fine (WalkSpeed restored), never jumps normally"
— spamming near a ledge works because the landing window re-checks the
HumanoidStateType.Jumping state (default.SetJumpCooldown 1.8s cycle) and
occasionally slips a real jump through.

### 19.2 Fix layers (defense in depth — 4 code files)
1. **pursuitCharacter.luau + pursuitBridge.luau (BOTH editions)** [server,
   root fix]: post-stun hook now restores WalkSpeed and JumpPower
   INDEPENDENTLY (two separate `if`s). JumpPower restore reads the official
   `PlayerGui.stats.jumpPower` attribute (morphs sets it: 60, or 75 on OM
   maps) with fallback 60, and re-asserts `UseJumpPower = true`.
2. **pursuitMovementGuard.client.luau** [client, net]: new block — if the
   HumanoidStateType.Jumping STATE is disabled while: JumpPower > 0, feet on
   ground (FloorMaterial ~= Air), no active knockback (hrp children
   "knockback"/"knockbackOrientation") and no legit game freeze
   (stats.canMove false returns earlier), then re-enable the Jumping state
   AND repair an orphan `stats.canJump = false` back to true. Throttled
   warn topic "jumpstate". This heals the OTHER half of the jump pipeline
   (TD's default.SetJumpCooldown disables the Jumping state after every
   jump and re-enables it ONLY if canJump == true at landing+1.8s).
3. **intro/init.luau** [client, prevention]: dummy lookup nil-safe
   (FindFirstChild + continue instead of indexing
   `selectionDummy[name .. " dummy"]` which ERRORS for characters without a
   TD dummy — dante when provisionSelectionDummies lost the race) and tips
   nil-safe (generic "Survive." fallback). An error inside the dummy parade
   loop killed the intro's task.delay(3) thread; the visible=false closer
   runs in a SEPARATE task.delay(13) thread, but any error before the
   parade (tips indexing) could keep canJump=false for the whole round.

### 19.3 Jump pipeline map (TD, verified this session — keep for future)
- morphs.server.luau:1110-1119 sets `stats.jumpPower` attr (60/75 OM) AND
  `humanoid.UseJumpPower=true, JumpPower=60/75, JumpHeight=8.5/10`.
- default.SetJumpCooldown (bootstrap, ALL chars incl. Dante): on
  Humanoid.Jumping → wait land → Jumping state OFF → 1.8s → ON only if
  stats.canJump==true. canJump=false also sets state OFF immediately
  (attribute listener). knockback ChildAdded sets canJump=false, restores
  on knockback Destroying.
- movement.setMovementAttributes (animator, morphed chain, runs for Dante):
  canJump=false → JumpPower=0; canJump=true → UseJumpPower=true,
  JumpPower=stats.jumpPower or 63. Only fires on ATTRIBUTE CHANGES.
- intro/init.luau: introFrame.Visible=true → canMove=false + canJump=false;
  Visible=false → both true. Two separate delays (3s open thread with the
  parade, 13s closer thread).
- Copied PursuitCore InputControl has its OWN jump cooldown (StateChanged →
  wait land → Jumping OFF → 1.5s → ON) on the same proxy Humanoid — the two
  cooldown systems coexist (both re-enable; last writer wins, both end ON).
- keepJumpActive list (default.luau): rouge/eggman/cream/tails/shadow/sonic/
  sally/sallytrue/sallyspect/vanilla/fiona — Dante NOT in it (irrelevant:
  that list only softens the 1.8s cooldown for double-jump chars).

### 19.4 Verification (all green)
- luau-compile --binary: 4/4 modified files compile clean.
- Runtime harness (work/rt21/run_tests.luau, 8 tests / 14 checks GREEN):
  post-stun restores JumpPower when WalkSpeed already restored (THE bug),
  legit states (downed) untouched, guard re-enables Jumping state + repairs
  orphan canJump, guard does NOT act mid-air or during knockback, intro
  survives missing dummy, tips fallback works, real dante tips intact.
- git diff reviewed per file; both bridge editions byte-equivalent in the
  patched region; intro continue is inside the inner for loop (valid Luau).

### 19.5 Session 21 zip contents (ONLY these)
StarterGui/client/secondary/intro/init.luau (modified),
StarterGui/client/pursuitMovementGuard.client.luau (modified),
Server/game/misc/pursuitBridge/pursuitCharacter.luau (modified),
Server/game/misc/pursuitBridge.luau (modified),
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION21.md.

### 19.6 Acceptance test (user — see GUIA_SESION21.md)
1. Select Dante, join a round: jump works normally (Space / A button),
   repeatedly, no spam needed.
2. Get stunned by the EXE (M1): after the stun ends, walk AND jump both
   work again (console may show `[PursuitCore] Post-stun de Dante:
   JumpPower restaurado a 60`).
3. Knockback (hammer etc.): no jump DURING the knockback (correct), jump
   works right after.
4. Intro screen: parade still shows all TD dummies; console may show one
   `[PursuitCore] intro: sin dummy de selección para 'dante'` (harmless,
   means the provisioned dummy lost the replication race — the round is
   NOT affected anymore).


### 19.7 SESSION 21b (2026-12-24, same day) — the REAL killer: bridge crash (SHIPPED)
User re-tested S21: jump sound plays, Dante never leaves the ground, console
shows `GetInstanceAddedSignal is not a valid member of Model
"Workspace.AmyRose_Dm0"` with stack pursuitBridge L1037 (attachTagBridges) ←
L1018 (statsProvider.attach) ← L2374 (characterBridge.attach) ← morphs L1139.
(AmyRose_Dm0 = the PLAYER's username, any character.)

ROOT CAUSE (worse than S21's diagnosis): `statsProvider.attachTagBridges`
called `character:GetInstanceAddedSignal("stunned")` / `:GetInstanceRemovedSignal`
— **those methods DO NOT EXIST on Instance/Model; they belong to
CollectionService**. 8 call sites: 4 in statsProvider.luau (folder edition) +
4 in pursuitBridge.luau (single-file edition), for tags "stunned" and
"iframes". The error crashed `characterBridge.attach` mid-way → host,
GameGUI, faceBridge, healthBridge, post-stun hooks (the S21 JumpPower fix!),
movement guards — NONE of them ran. That's why the S21 fix did nothing:
its code never executed. The jump SOUND playing = TD's own pipeline
(animator/playerSounds via the id-0 animation tracks) works fine; the
physical bridge state was dead.

FIXES (3 code files):
1. **statsProvider.luau + pursuitBridge.luau (both editions)**: all 8 sites
   now `CollectionService:GetInstanceAddedSignal/RemovedSignal(tag)` (same
   pattern already used by pursuitCharacter's post-stun hook); the existing
   `inst == character` filters inside the callbacks already scope the global
   signal. Added `local CollectionService` to statsProvider (single-file
   edition already had it).
2. **morphs.server.luau**: `pursuitBridge.character.attach` now wrapped in
   pcall — a bridge crash warns `[PursuitCore] character.attach fallo ...
   (el morph TD continua)` instead of killing the morph thread. Defense in
   depth so NO future bridge bug can half-kill a TD morph.
3. NOT FIXED ON PURPOSE: `ContentId: rbxassetid://0 failed` (screenshot 2)
   — dante's TD animation placeholders are 0; the tracks are REAL and the
   jump SOUND depends on their IsPlaying signal. Making createAnimation
   return nil/inert for id<=0 would break animator wiring (whenJumping
   nil-crash). Console noise is harmless; left as is.

VERIFICATION: 6/6 files compile (luau-compile --binary); harness
work/rt21b/run_tests.luau 12 checks GREEN — reproduces the original crash,
proves tag bridges fire ONLY for the owning character (stunned/iframes
added+removed, cross-character isolation), and proves the pcall shield lets
the morph complete while the bridge failure is reported.

S21b zip contents (ONLY these): Server/game/misc/pursuitBridge/statsProvider.luau,
Server/game/misc/pursuitBridge.luau, Server/game/morphs.server.luau,
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION21B.md. (The S21 zip files are
also still unapplied-in-repo since user got them via zip — full merged set
lives in the 21b zip? NO: 21b zip contains ONLY 21b files; user already has
S21 zip. If applying from scratch, apply S21 zip FIRST, then 21b.)

Acceptance: select Dante, join round — NO "GetInstanceAddedSignal" error in
console; jump works normally; after an EXE stun, walk AND jump both return
(console: `[PursuitCore] Post-stun de Dante: JumpPower restaurado a 60`).


### 19.8 SESSION 21c (2026-12-24) — downed killed the proxy; stuck isDead killed the jump (SHIPPED)
User re-tested S21b: jump sound plays, never leaves the ground. New console
screenshot: NO more GetInstanceAddedSignal error (S21b fix confirmed working);
instead `Infinite yield possible on 'Workspace.AmyRose_Dm0:WaitForChild("torso")'`
from default.luau L414 (setTiltingSystem). User ALSO reported: "cuando el
personaje entra en tag isDead el humanoid se resetea o muere y no debería".

FULL ROOT-CAUSE CHAIN (read code, not guesses):
1. EXE hits drop TD health to 0 -> downed.server handlePlayerDowned writes
   `health.Value = 0` FIRST, `blood.Value = 300` SECOND (same frame, sequential).
2. In that instant our healthBridge.applyMirror reacted to health's Changed
   with effectiveHealth = health(0) + temporalHealth(0) = 0 -> wrote
   proxy.Health = 0 -> **proxy DIED** -> Roblox respawned it (the "humanoid
   resets" the user saw). TD natives have NO mirror, which is why they stay
   downed on the floor — the mirror made Dante uniquely mortal mid-downed.
3. In the same window (health=0 AND blood=0), client downed.luau's checkStats
   sets `stats.isDead = true`. After respawn/revive nothing cleared it.
4. With stats.isDead=true: movement.luau never re-applies jumpPower, and
   default.luau SetJumpCooldown only re-enables HumanoidStateType.Jumping when
   stats.canJump==true (which requires the isDead flags clear). Result: jump
   sound plays (humanoid.Jumping signal still fires) but the state engine
   never enters Jumping => Dante NEVER leaves the ground. All symptoms match.
5. Bonus finding: morphs.server sets `humanoid.UseJumpPower = true; JumpPower
   = 60; JumpHeight = 8.5` — if anything flips UseJumpPower=false, the
   humanoid jumps by JumpHeight and our guard's JumpPower floor was a mirage.

FIXES (4 files):
1. **healthBridge.luau + pursuitBridge.luau (both editions)**:
   effectiveHealth now includes blood when health<=0 (downed state: blood IS
   the remaining life, exactly like a TD native). Mirror=300 at downed,
   decreasing with bleed, =0 only at real death (bleed-out) or when TD truly
   kills (rounds.luau) — then the death flows natively as before. Also covers
   the 0-frame window because applyMirror for health's change now sees
   blood>0... NOTE: in the very first window blood is still 0 — that mirror
   write of 0 is now harmless-in-practice ONLY IF blood arrives same-frame;
   verified order in downed.server (health then blood, sequential, same task)
   — mirror fires on health.Changed synchronously before blood is set. SO the
   real protection: applyMirror is skipped when target<0 only; for target=0
   with blood pending we rely on... NO — re-verified: effectiveHealth reads
   blood LIVE, and downed.server sets health=0 THEN blood=300 in the same
   synchronous block; Changed fires are deferred (Roblox fires Changed
   immediately on write). FINAL DESIGN: mirror writes max(health+temporal,
   blood-if-health<=0) — during the same-frame window the write is 0 but
   humanoid.Health=0 triggers Died... => added guard in applyMirror: if
   target would be 0 BUT blood.Value>0 OR displayFolder.isDowned==true,
   skip the write entirely (never mirror a downed player to death).
   [SEE CODE — final implementation: effectiveHealth returns blood when
   health<=0; plus applyMirror skips 0-writes while isDowned attribute true.]
2. **pursuitMovementGuard.client.luau**: (a) UseJumpPower=false restored to
   true + jumpPower re-synced (blind spot); (b) stuck stats isDead/isDowned/
   isStunned cleared when humanoid.Health>0 and no legit hold (with one-shot
   warn). Respects frozenByGame (intro) and real death (Health<=0).
3. **default.luau setTiltingSystem**: WaitForChild("torso") now has 5s
   timeout (R15 pursuit rigs never have a torso folder; kills the infinite
   yield from the screenshot — tilting is cosmetic, skip cleanly).

VERIFICATION: 4/4 files compile; harness work/rt21c/run_tests.luau 12 checks
GREEN — reproduces the same-frame downed window (pre-fix mirror=0 => death),
verifies mirror=blood during downed/bleed/revive transitions, real death
still mirrors 0, stuck-stats cleanup respects real death, UseJumpPower blind
spot restored.

S21c zip: Server/game/misc/pursuitBridge/healthBridge.luau,
Server/game/misc/pursuitBridge.luau, StarterGui/client/pursuitMovementGuard.client.luau,
StarterGui/client/default.luau, docs/CACHE.md, docs/LEARNING.md, GUIA_SESION21C.md.
Apply over S21+S21b (cumulative; those files' other fixes remain intact).

Acceptance: Dante downed by EXE -> stays DOWNED on the floor (no respawn, no
"reset"), revive or bleed-out works like a TD native; after revive, jump
works (guard warns if a stuck flag was cleaned); NO infinite-yield torso line
in console.


### 19.9 SESSION 21d (2026-12-24) — GOLDEN RULE: the character NEVER resets itself (SHIPPED)
User escalation: "cada que mi personaje muere (YA NO SOLO DANTE, cualquier
personaje TD normal) se reinicia, se crea un humanoid nuevo. ESO ANTES NUNCA
PASABA. ESTA SUPER PROHIBIDO: solo se puede reiniciar si el jugador lo pide
o el servidor manda la orden de reinicio."

THE GOLDEN RULE (user-defined, now a hard invariant of this project):
**a character reset only ever happens when the PLAYER requests it or the
SERVER orders it. Never spontaneously.**

Root cause — verified against the ORIGINAL game (nucleo_extract, 365 client
scripts): NOBODY ever writes Health=0 to a humanoid in the original TD:
- DamageModule/init.luau L176-178: if a lethal blow would drop Health to 0,
  it CLAMPS to `Humanoid.Health - 1` (the original devs coded the exact same
  rule!).
- No LoadCharacter / CharacterAutoLoads / RespawnTime anywhere.
- TD death (bleed-out) is INTERNAL: forceGroundAndFreeze anchors the body,
  spectate GUI shows; the humanoid STAYS ALIVE — which is why a dead TD
  native never respawns. rounds.luau DOES write hum.Health=0 directly, but
  that is the SERVER-ordered reset (user's own original code, untouched) —
  allowed by the rule.

Our healthBridge was THE ONLY death writer in the entire game: it mirrors TD
health (incl. blood during downed, S21c) into proxy.Health, and on real TD
death (bleed-out: health=0 AND blood=0) effectiveHealth returns 0 ->
applyMirror wrote proxy.Health=0 -> humanoid died -> Roblox auto-respawn ->
brand-new humanoid. It attached to EVERY morphed player (S21c made that
explicit), which is why the bug now hit ALL characters, not just Dante.
Also S16's onForeignHealthChange comment claimed "rounds.luau pone Health=0
... respawn automatico de Roblox" — a wrong model of the original game that
S16 baked in ("la muerte fluya por la via nativa (downed + Died + respawn
automatico de Roblox)"). The original has NO such respawn flow.

FIX (both editions: pursuitBridge/healthBridge.luau + pursuitBridge.luau):
applyMirror now NEVER writes a value <= 0 (early return true). On TD death
the proxy simply keeps its current health; the TD flow anchors/spectates it
exactly like a TD native — no death, no respawn, no new humanoid. The S21c
same-frame downed window block became redundant (target=0 -> never written,
blood's own Changed re-syncs to 300 when it arrives) and was replaced by the
simpler golden-rule guard. Header updated with the rule. rounds.luau's
server-ordered Health=0 and the player's own reset (Roblox button/hotkey,
which kills the humanoid itself) are the ONLY death paths, as in the
original. onForeignHealthChange's <=0 branch (accept external kill intent,
set TD health to 0, stop mirroring) was kept — but note it only triggers
when something ELSE writes the humanoid to <=0 (e.g. an admin kill), which
is by definition an external order, allowed; it does not write 0 itself
anymore via the mirror (it writes the TD NumberValue, not the humanoid).
Wait — it sets healthValue.Value = 0 which then triggers applyMirror...
which now refuses to write <=0, so the humanoid survives an external kill
unless the killer wrote the humanoid directly (they did — that's what
triggered this branch). Consistent.

VERIFICATION: both editions compile; harness work/rt21c/run_tests_21d.luau
13 checks GREEN: TD bleed-out death on ANY character never zeroes the proxy
(proxy keeps 300, no death, no respawn), normal hits/heels still mirror,
revive works, server-ordered reset (rounds) and player-requested reset still
die natively, S21c same-frame downed window still safe. (run_tests.luau and
run_tests_extended.luau from 21c remain green for their scope: their
"real-death mirrors 0" expectations are superseded by the 21d rule — see
run_tests_21d.luau TEST 1 which asserts the NEW behavior.)

S21d zip: Server/game/misc/pursuitBridge/healthBridge.luau,
Server/game/misc/pursuitBridge.luau, docs/CACHE.md, docs/LEARNING.md,
GUIA_SESION21D.md. Apply over 21c (cumulative; the S21c downed-window block
was replaced by the golden-rule guard).

Acceptance: any TD character (Sonic, Amy, anyone) dies by bleed-out ->
body stays anchored on the floor in spectate, NO new humanoid, NO
auto-respawn; Dante downed/revive flows keep working; the only resets are
the player's own and the server's (round end).


### 19.10 SESSION 21e (2026-12-24) — jump still broken: ship diagnostics, not a 5th guess (SHIPPED)
User: "lo de morir ya esta arreglado pero el salto no. Hagamos algo: añade un
sistema debug para el apartado de dante, para que este explique a detalle y
te pueda decir lo que este informa." (Death/21d confirmed FIXED by the user.
The jump has now failed through S21, S21b, S21c — each a DIFFERENT culprit:
orphan canJump, post-stun JumpPower=0, stuck stats.isDead + UseJumpPower
blind spot. A 5th blind fix would be guessing.)

DELIVERABLE: StarterGui/client/danteDebug.client.luau — a READ-ONLY live
diagnostics system for the jump. Read-only is the design constraint: after
4 sessions of us WRITING to the character, the debug layer must be unable to
change behavior; it only explains. It must never be required by anything.

WHAT IT SHOWS (mapped 1:1 from the game's real decision chain):
- HUD panel (ScreenGui "DanteDebugPanel", DisplayOrder 9000, draggable,
  ResetOnSpawn=false, IgnoreGuiInset) visible ONLY when the character has
  the "pursuitcore" tag. Verdict header: "SALTO OK — todas las compuertas
  abiertas" (green) / "SALTO BLOQUEADO" (red).
- The 13 GATES in the game's real order, each OK/XX + live value:
  1 Health>0, 2 no legit tag (downed/stunned/dead/knocked/grabbed/ragdolled
  — same set as the S18 guard, never invent tags), 3 HRP not Anchored,
  4 stats.canMove~=false (intro freeze), 5-7 stats.isDead/isDowned/isStunned
  false (the stuck-flag killers of S21c), 8 UseJumpPower true (S21c blind
  spot), 9 JumpPower>0 (S21b), 10 stats.canJump true (S21 orphan), 11
  HumanoidStateType.Jumping enabled (SetJumpCooldown's 1.8s cooldown),
  12 on floor + no knockback child, 13 PlatformStand/Sit clear.
  Below the list: ">>> CULPABLE: <gate> (<live value>)" — first failing gate.
- Event log (ring buffer, 120 entries, timestamps): every jump signal, real
  liftoff (Freefall within 0.5s of a Jumping signal = "DESPEGUE: salto real
  ✔"), gate-snapshot transitions, stats.canJump/canMove/isDead/isDowned/
  isStunned changes, JumpPower/UseJumpPower changes, knockback child added,
  humanoid Died (flagged as possible golden-rule breach), character spawns.
  All console lines carry the [DANTE-DEBUG] prefix.
- FAILED-JUMP AUTO-DETECT: Jumping signal fired + all gates OK + 1s without
  liftoff = the "sound plays but never leaves the ground" case -> prints the
  full report automatically (throttled to 1 per 3s).
- F9 toggles the panel, F8 prints the full report (one line per gate +
  culprit + last events) formatted for copy-paste into chat.

KEYS: reads stats via PlayerGui:FindFirstChild("stats") (may appear late —
reconnects via PlayerGui.ChildAdded); wiring per character (CharacterAdded)
and per Humanoid (ChildAdded if Humanoid not yet present); the main loop is
pcall-wrapped (an internal error can NEVER break the game — S17/S18 lesson).

ROJO MAPPING: added to GuardiaSoulHub.project.json under
StarterGui.client.danteDebug -> StarterGui/client/danteDebug.client.luau.

VERIFICATION: luau-compile OK; harness work/rt21c/run_tests_21e.luau 24
checks GREEN — 12 scenarios, each historical bug produces its correct named
culprit (S21 orphan canJump -> gate 10, S21b post-stun JumpPower=0 -> gate
9, S21c stuck isDead -> gate 5, S21c UseJumpPower=false -> gate 8, Jumping
state off -> gate 11) plus legit holds (downed tag, anchored torture, intro
canMove) reported at the RIGHT gate, knockback, death (golden rule), air,
and healthy-jump. All 21c/21d harnesses still green (36 checks).

S21e zip: StarterGui/client/danteDebug.client.luau,
GuardiaSoulHub.project.json, docs/CACHE.md, docs/LEARNING.md,
GUIA_SESION21E.md. Rollback = delete danteDebug.client.luau + revert
project.json (nothing depends on it).

Acceptance (user-side): select Dante -> panel appears top-left, "SALTO OK"
while healthy; press Space -> log "Salto intentado" + "DESPEGUE: salto real
✔"; get hit by EXE/downed -> gates flip red live with the named culprit;
jump fails with all gates OK -> console auto-prints the report; F8 anytime
for the report; paste it to me and the culprit line ends the guessing.

### 19.11 SESSION 22 (2026-12-24) — FIRMA C solved: same-frame Jumping-state kill (SHIPPED)
User pasted the S21e debug output (2 screenshots). Decoded:
- TRAZADO DE SALTO (18 frames): `JMP en=0 jp=60 velY=-0.0 canJump=true
  suelo=si` — jump input alive for 420 ms, JumpPower 60, on floor, Y velocity
  pinned at -0.0 the WHOLE time.
- `FIRMA C. ESTADO ENTRO PERO IMPULSO CANCELADO (vel Y max=0.0) — el humanoid
  paso a Jumping/Freefall pero la velocidad ya fue reseteo. Es el MISMO bug
  que tuvo el trampolin ('el Humanoid en Running fija su velocidad Y a 0')`.
  (The user's previous chat shipped this enhanced tracer in danteDebug; the
  GitHub danteDebug is still the S21e version — the tracer upgrade lived only
  in that chat/zip. Its findings were the breakthrough.)

ROOT CAUSE (read against code, not a guess): `default.luau` SetJumpCooldown
(L507) connects to `humanoid.Jumping` (v164, L602). THE SAME FRAME the jump
signal fires, for any character NOT in keepJumpActive (rouge/eggman/cream/
tails/shadow/sonic/sally*/vanilla/fiona — DANTE NOT THERE) it runs
`SetStateEnabled(Jumping, false)` (L552). The state machine never commits the
liftoff; the humanoid stays/returns to Running; a grounded Running humanoid
pins AssemblyLinearVelocity.Y to 0 each physics step ("gana el pulso"). The
jump SOUND plays (TD's own audio pipeline), the state briefly enters
Jumping/Freefall (FIRMA C "estado entro") but the impulse is cancelled the
same frame (velY max 0.0). This is EXACTLY the trampoline bug family: the
spring was fixed by writing the impulse OUTSIDE the state machine
(springHandler_HILLTOP L71 AssemblyLinearVelocity + acPhysGrace tag).

FIX LAYER 1 — default.luau (root cause, 1 line + comment): `pursuitcore` added
to the keepJumpActive tag list. TD no longer kills the Jumping state in the
jump-signal frame for pursuit chars. The 1.8 s landing cooldown still applies
via the keepJumpActive branch (state disabled only after Landed, re-enabled
when canJump==true) — jump cadence stays bounded, no infinite bunny-hop.
TD natives: byte-identical behavior (verified: knuckles/amy still false).

FIX LAYER 2 — pursuitMovementGuard.client.luau (belt & suspenders, the
trampoline solution): JUMP EXECUTOR. Listens to humanoid.Jumping (per
character, re-wired on CharacterAdded + a 0.5 s tick fallback because the
proxy's Humanoid can appear after CharacterAdded — S12 race lesson). On the
next Heartbeat after a jump signal, if there was NO physical liftoff
(FloorMaterial ~= Air, velY < 5) and ALL gates are green (health>0, no legit
tag, HRP not anchored, no knockback child, not frozen by intro canMove,
JumpPower>0), it executes the jump BY HAND exactly like the spring fix:
`hrp.AssemblyLinearVelocity = Vector3.new(vel.X, JumpPower, vel.Z)` +
`humanoid:ChangeState(Freefall)` (Freefall releases Running's velY pin so the
impulse is not re-zeroed next frame). JumpPower sourced from stats.jumpPower
(official 60/75 OM) with humanoid fallback + floor 60. Anti-abuse: one rescue
per attempt (signal expires after 0.25 s), 0.4 s rescue cooldown, warn
throttled. pursuitcore-gated: TD natives NEVER touched.

VERIFICATION (Golden Rule 6):
- luau-compile --binary (rebuilt official toolchain from luau-lang master at
  tools/luau — the old 0.751 binaries were lost with the sandbox): 2/2 OK.
- Runtime harness (scripts/s22_harness.py, executes the REAL patched guard
  source via lupa with Roblox mocks + fake advancing clock): 18/18 PASS —
  FIRMA C rescue (impulse 60 + Freefall), no double-impulse when velY>=5,
  mid-air/frozen/downed/knockback/dead/JumpPower-0 all correctly NOT rescued,
  stale signal dropped, rescue cooldown enforced, stats.jumpPower 75 honored,
  TD native untouched, CharacterAdded rewiring, nil character safe, zero
  internal errors.
- keepJumpActive behavior test (1:1 transcription): Dante true / knuckles
  false / sonic true / amy false — fix surgical, natives unchanged.
- HARNESS CAUGHT A REAL BUG: lastJumpRescue initialized to 0 blocked the
  first rescue whenever os.clock() < 0.4 (Studio client uptime is big so
  production would not hit it, but the init was fragile) -> changed to
  -math.huge. Lesson re-confirmed: always run the harness, not just compile.

S22 zip: StarterGui/client/default.luau (modified),
StarterGui/client/pursuitMovementGuard.client.luau (modified, cumulative over
S18+S21+S21c), docs/CACHE.md, docs/LEARNING.md, GUIA_SESION22.md.
Apply over the S21..S21e zips (cumulative).

Acceptance: select Dante, jump — lifts off normally, repeatedly; console may
show "...salto de <jugador> RESCATADO a mano..." at most during the first
jumps if any OTHER writer still kills the impulse (the executor then
guarantees the jump anyway and the warn names it); TD characters jump exactly
as before; after EXE stun/downed/revive the jump keeps working.

### 19.12 SESSION 23 (2026-12-24) — jump FIRMA C: full trampoline recipe (SHIPPED)
User: debug STILL shows FIRMA C after applying S22; Dante still won't lift off;
"make a full sweep, review the tiniest detail, TD characters DO jump normally,
could it be the R15?"; then "test it yourself over and over until you find the
failure".

FULL SWEEP RESULT (read against code, every velocity/state writer in repo):
- movementGuard.server (AC): whitelists + 5-sample sustain -> NOT the killer.
- movement.server / setMovementReplication: others-only replication -> no.
- downed.server: zeroes X/Z, KEEPS Y -> no.
- stunning knockback LinearVelocity: Debris-limited, has canJump gate -> no.
- animator/movement.luau Heartbeat forcer: preserves velY (L345) -> no.
- dante rig Physics state + re-force: rig Humanoid, not the proxy's -> no.
- CRITICAL DISCOVERY: TD natives (knuckles/amy) have keepJumpActive=FALSE —
  SetJumpCooldown kills the Jumping state in the signal frame FOR THEM TOO and
  they still jump fine. Frame simulation (scripts/s23_jump_sim.luau + python
  twin) proves the native impulse applies ON STATE ENTRY, before the disable.
  => the S22 same-frame-kill theory was INSUFFICIENT as the root cause.
- The real killer: a writer that re-clamps velY to 0 AFTER the impulse and
  runs ONLY for pursuit chars. The 3 Dante-only differentiators NOT in this
  repo (live in the user's Studio): the copied CharacterMovesets.InputControl
  (Backpack), the CharacterScripts embedded in the rig, the rig's 2nd Humanoid
  welded to the assembly. We cannot read or edit those — so we OUT-MUSCLE
  them with physics.
- PROOF BY PRECEDENT: the working trampoline fix (objects.luau L236-260) uses
  a 3-part recipe: persistent LinearVelocity (MaxAxesForce high) + immediate
  write + ChangeState(Freefall). S22 had only parts 2-3: a one-frame write
  any ghost writer eats next frame. Missing part 1 was the gap.

FIX (1 file: StarterGui/client/pursuitMovementGuard.client.luau, cumulative):
jump executor rescue now applies the FULL recipe:
- LinearVelocity "PursuitJumpRescue" on HRP: Y-only (MaxAxesForce (0,100000,0)),
  VectorVelocity (0, jp, 0), RelativeTo World, Vector mode, PerAxis limits;
  reuses existing attachment (creates "PursuitJumpRootAttachment" si-falta).
- Lifetime 0.18 s (~11 frames) via task.delay -> :Destroy() always. No
  infinite flight possible; healthy liftoff hands over to normal physics.
- Immediate write + ChangeState(Freefall) kept from S22.
- NEW hardening: if AssemblyLinearVelocity (or vel.Y) is unreadable, executor
  returns (retry next Heartbeat while signal alive) instead of erroring —
  an error there would kill ALL future rescues (found by the stress harness).
- Gates/cooldown/one-shot-per-attempt/TD-native-untouched all unchanged.
default.luau NOT touched this session (S22's pursuitcore keepJumpActive entry
stays: harmless, keeps the 1.8 s cadence via the landing branch).

VERIFICATION (Golden Rule 6, run over and over as the user demanded):
- luau-compile OK.
- scripts/s23_harness.py (REAL guard source via lupa + Roblox mocks incl. a
  physics-accurate LinearVelocity mock that re-applies velocity every frame):
  18/18 — GHOST WRITER (re-clamps velY=0 every frame, the exact FIRMA C from
  the screenshots) still lifts off at 60; boost dies at 0.18s; no stacking;
  stats.jumpPower 75 honored; all 6 legit gates block; TD native untouched;
  healthy jump not rescued; stale signal dropped; Freefall called; attachment
  reused; zero internal errors.
- scripts/s23_stress.py (fresh env per scenario, adversarial): 8/8 — ghost
  DESTROYER (kills the constraint every frame) self-heals on next attempt;
  30 consecutive jumps vs ghost: 30/30 lift off; button mash: max 1 boost,
  lifts off, fresh mash after cooldown rescued; ghost re-clamping Running
  state: velY stays 60; boost lifetime bounded.
- 5 consecutive rounds of BOTH harnesses: 10/10 ALL GREEN.
- Harness itself caught 2 real bugs during development: fragile f-string
  brace escaping in the stress mock (test bug) and the unreadable-velocity
  crash path (guard bug, now hardened).

S23 zip: StarterGui/client/pursuitMovementGuard.client.luau (cumulative
S18+S21+S21c+S22+S23), docs/CACHE.md, docs/LEARNING.md, GUIA_SESION23.md.
Rollback = restore previous pursuitMovementGuard (single file, nothing else
depends on the new code paths).

Acceptance (user-side): select Dante -> Space -> LIFTS OFF (ghost or no ghost);
10 jumps in a row all lift; console may show "RESCATADO con impulso
persistente" while the Studio-side killer lives (the rescue beats it); TD
natives identical; post-stun/downed/revive jump keeps working. If it STILL
fails after this, the only remaining suspects DESTROY the constraint or
anchor the HRP — both would be named in console, and the copied InputControl
itself becomes the file to inspect in Studio (grep for AssemblyLinearVelocity
there).

### 19.13 SESSION 24 (2026-12-24) — "why are there 2 jump buttons?": raw-input trigger + anti-destroyer + alien-button hider (SHIPPED)
User: "Aun sigue pasando... supongo que el InputControl es el que esta
causando problemas... LA verdad no entenderia xq hay 2 botones de salto o si?"
(The S23 rescue was verified 39/39+11/11 green yet the jump still failed.
The user's observation — TWO jump buttons on screen — was the missing clue.)

THE TWO BUTTONS (confirmed in code, not a guess):
1. NATIVE Roblox jump: TouchGui > TouchControlFrame > JumpButton — the one
   the TD itself styles (default.setCustomJumpButton L69: adds icon/stains/
   ring, sets ImageTransparency=1; mobileButtons.getJumpButton reads the
   same). Talks to ControlModule -> proxy Humanoid. WORKS.
2. The COPIED PursuitCore InputControl's own jump UI (GameGUI). Original
   CharModule.luau L148: game.ReplicatedStorage.CharacterMovesets.
   InputControl:Clone().Parent = p8.Backpack — the InputControl is the source
   game's COMPLETE control system, and per S19 knowledge it reads
   GameGUI.JumpCooldown.LocalScript.Event etc. In the TD world its jump
   executes against the wrong Humanoid (rig, not physics proxy) -> the
   attempt dies with FIRMA C and, critically, humanoid.Jumping of the proxy
   NEVER FIRES for that press.
WHY S23 COULD NOT CATCH IT: the executor listened ONLY to the proxy's
humanoid.Jumping. Pressing the alien button = an attempt our rescue never
saw. Perfect rescue, blind trigger.

FIX (1 file: StarterGui/client/pursuitMovementGuard.client.luau, cumulative
S18+S21+S21c+S22+S23+S24; default.luau S22 re-shipped unchanged for users
who skipped that zip):
a) RAW-INPUT TRIGGER — UserInputService.InputBegan (wired once, frame 1,
   no character needed):
   * Space / ButtonA with gameProcessed==false -> jumpInputAt = clock.
     (chat-typed space correctly ignored)
   * Touch with gameProcessed==true (a GuiButton is always gameProcessed):
     resolve playerGui.TouchGui.TouchControlFrame.JumpButton; if the touch's
     Position falls inside its AbsolutePosition/AbsoluteSize -> jumpInputAt.
     (touch outside the button ignored)
   * Attempt window 0.9 s (vs 0.25 s for the humanoid signal). The executor
     now runs on EITHER source; all 6 gates (health, legit tags, anchored,
     knockback children, intro canMove, JumpPower>0) apply identically to
     raw attempts. TD natives untouched (pursuitcore-gated as always).
   * State vars: jumpInputAt, attemptStartAt (first source of the current
     attempt; distinguishes "first rescue" from "re-creation").
b) ANTI-DESTROYER RESCUE — if the boost we created is gone and the character
   is STILL grounded with velY < 5, a ghost destroyed it: re-create (min
   interval 0.12 s) while the 0.9 s attempt lives. First rescue of an
   attempt still honors the 0.4 s cooldown (anti-spam); re-creations bypass
   it (the 0.4 s cooldown was a gift to the destroyer ghost). Attempt
   closes on: FloorMaterial==Air, OR velY >= 5 from ANY source (native
   healthy jump, spring, launch — we never stack our 60 on top of, say, a
   100-velocity launch), OR window expiry. Max 1 boost alive at any time
   (verified). New warn: "boost de salto ... DESTRUIDO antes de despegar
   (ghost writer) -> RE-CREADO".
c) ALIEN-JUMP-BUTTON HIDER — for pursuit chars only:
   * hides GuiButtons whose Name or Text matches jump/salto (case-insensitive
     substring) EXCEPT the native one (identified by its exact route
     TouchGui>TouchControlFrame>JumpButton; the whole TouchGui is skipped by
     path so native controls are untouchable).
   * Throttle: forced sweep at spawn/respawn + CharacterAdded; Heartbeat
     sweep at 0.5 s idle; if a sweep hides something, every Heartbeat for
     1 s after the LAST hide (a ghost re-showing every 3 frames never sees
     us idle) then back to 0.5 s. First clean sweep does NOT disarm (that
     was a real bug the stress harness caught: fast mode disengaged after
     one clean sweep, leaving the alien visible up to 27 frames).
   * One-shot inventory of ALL GameGUI buttons printed once per session
     ("[PursuitCore] Inventario de botones del GameGUI") — if the duplicate
     has a name that does not match jump/salto, the log names it and the
     next session adds it to the filter.
   * Warn on each hide: "2do botón de salto DETECTADO y ocultado ...
     '<name>' (hijo de '<parent>' en '<gui>')" — names the exact culprit.
   * Non-jump GameGUI buttons (Drop, Ability clones) NEVER touched (tested).

VERIFICATION (Golden Rule 6):
- luau-compile OK (guard + default).
- scripts/s24_harness.py (REAL guard source, lupa + Roblox mocks incl.
  native TouchGui tree + GameGUI with alien jumpButton/Drop/Ability):
  39/39 — raw Space/ButtonA rescue with the humanoid signal DEAD (the exact
  alien-button scenario); all 6 gates block raw input; chat-space ignored;
  touch outside button ignored; native touch inside button registers;
  anti-destroyer (ghost kills boosts 18 frames -> still grounded -> ghost
  stops -> boost re-created -> velY 60, no stacking); attempt expiry 0.9 s;
  alien hidden + native intact + Drop/Ability untouched; re-show re-hidden;
  FULL S23 regression (G1..G10) green; zero internal errors.
- scripts/s24_stress.py (fresh env per scenario): 11/11 — 30 consecutive
  jumps vs destroyer ghost (kills boosts on 70% of frames): 30/30 lift;
  60-press mash: max 1 boost, lifts off; ghost re-shows alien every 3 frames
  for 5 s: hidden at every sweep, native never touched; held Space expires
  quietly; TouchGui tree removed/rebuilt nil-safe; stats missing (jumpPower
  fallback 60); zero internal errors.
- 5 consecutive rounds of BOTH suites: 10/10 ALL GREEN.
- Bugs the testing caught (fixed): harness tag leakage between scenarios
  (S18 lesson recurring), orphan boost instances surviving reset() in the
  mock physics, fast-mode disarm-after-one-clean-sweep, harness type
  stripper missing optional types (force: boolean?).

S24 zip: StarterGui/client/pursuitMovementGuard.client.luau (cumulative),
StarterGui/client/default.luau (S22 re-ship, only for users who skipped it),
docs/CACHE.md, docs/LEARNING.md, GUIA_SESION24.md. Rollback = restore the
previous pursuitMovementGuard (single file; nothing else depends on the new
code paths).

Acceptance (user-side): select Dante -> ONE jump button visible (native,
bottom-right); if the alien one existed, console names it "DETECTADO y
ocultado". Space / native button -> lifts off, 10/10 times, even under the
ghost. Pressing the InputControl's own button (if it somehow survives) also
lifts off — the attempt is registered from raw input BEFORE its system dies.
TD natives identical. Post-stun/downed/revive jump keeps working. If it
STILL fails, the console now has everything: RESCATADO / RE-CREADO /
2do botón DETECTADO lines name the exact failure mode.

## 20. SESSION 26 (2026-12-25) — ONE jump system for Dante: InputControl jump block REMOVED (user decision)

> User decision (verbatim intent): "wouldn't it be better to just leave Dante
> with the TD jump? The Dante jump and the TD jump are the same thing anyway,
> I don't even know why I have 2." Verified correct against code before
> executing: the S25 audit had already documented both cooldowns (K1
> InputControl 1.5s vs K2 TD SetJumpCooldown 1.8s) writing
> SetStateEnabled(Jumping) on the SAME proxy Humanoid — two writers racing is
> the intermittence. The blocks are functionally equivalent (same mechanic,
> different duration), so ONE is enough. K1 was removed at the source.

### What was removed (EXACTLY this, nothing else)
`ReplicatedStorage/CharacterMovesets/InputControl/init` — the 17-line
`char.Humanoid.StateChanged:Connect(function(p9))` block (old dump lines
234-250, marker `-- line: 283`): fires JumpCooldown UI "wait", waits for
landing, disables Jumping state 1.5s, re-enables. Replaced by a `[SESION 26]`
comment marker. The rest of the script is UNTOUCHED — verified 9/9 checks:
moveset loader, ActivateMove + keybinds (Dante abilities are Q/E/F, none use
Space so the Space→ability block stays for other chars), carry/drop (G),
Downed handler all intact. The JumpCooldown UI counter is now permanently
dormant (it only wakes on "wait", and its only emitter was the removed
block; no hang, no error — S24 hider keeps non-native jump controls hidden
anyway).

### What Dante's jump is NOW
100% TD-native path: morphs sets UseJumpPower/JumpPower=60/75; jump goes
through default.SetJumpCooldown like every native. keepJumpActive (S22) still
applies — note it does NOT exempt him from the cooldown, it only moves the
state-disable from the jump frame to the landing frame (kills the impulse
bug); Dante keeps a 1.8s post-land cooldown identical to natives. The S18
guard / S23 executor / S24 anti-destroyer / S25 re-arm all remain active as
a safety net — they now protect a pipeline with a single writer.

### Files (S26 zip)
`InputControl_SIN_COOLDOWN_SALTO.luau` (full patched script, 284 lines —
paste-over the LocalScript in Studio), `s26_bloque_eliminado.txt` (the 17
removed lines — rollback), `s26_diff.txt` (diff), `GUIA_SESION26.md` (Studio
steps + in-game verification + rollback), updated `audit_matrix.json` (K1 →
ELIMINADO EN ORIGEN). Studio edit target: ReplicatedStorage →
CharacterMovesets → InputControl → init (the TEMPLATE; deployInputControl
clones it to the Backpack per morph, no bridge change needed).

### S26-BIS (same session, user pushback — BOTH complaints valid)
User: "if you check my git src I have NO CharacterMovesets folder, and you
should have checked the root and organized folders yourself" + "how do you
assure leaving only the TD jump (which maybe you should wire) will work?".
Both verified TRUE against the repo:
1. The CharacterMovesets copy only ever existed in the user's STUDIO (pasted
   by hand in S19 per GUIA_SESION11/19 instructions); git never received it.
   My first S26 delivery told the user to edit an asset that was not in git —
   wrong target. FIXED: the whole live tree (223 files, from the S25 dump of
   the user's Studio) is now committed at
   `ReplicatedStorage/CharacterMovesets/` with the InputControl PATCHED
   (S11 PursuitTeam line + S26 jump-block removal + ServerRemote.meta.json
   RemoteEvent child + README_S26.md). 12/12 checks green.
2. The "wiring" question — answered with code, not promises:
   - `SetJumpCooldown` is wired ONCE at client bootstrap (init.client.luau
     L254) on the SPAWN character's Humanoid.
   - The pursuit morph is IN-PLACE (statsProvider.attach works on
     player.Character; no character destroy/re-create) so that wiring SURVIVES
     the morph and covers Dante's proxy.
   - `keepJumpActive` (default.luau L540-597, S22) explicitly includes tag
     `pursuitcore` (added S22; bridge adds it in pursuitBridge.luau L276 /
     pursuitStandard.luau L145): Dante gets the Landed/Climbing -> disable ->
     1.8s -> enable branch, same as natives. NO new wiring needed.
   - MovementGuard L823-847 (S25 re-arm) repairs orphan writers (canJump=false
     stuck, Jumping disabled) as a safety net.
   - Race simulation (scripts/s26_race_sim.py, 20k cycles, params from the
     real code): with BOTH writers, presses at 1.8-2.0s post-land succeed only
     34-83% (the reported "sometimes jumps, sometimes doesn't"); with K1
     removed, 100% deterministic, identical to natives.

### Verification (sandbox-side, all green)
Block located by CONTENT not line numbers; 9/9 functional checks (no leftover
SetStateEnabled(Jumping,false), no "wait" emitter, abilities/keybinds/carry/
downed/Space-block intact, marker present); block/paren/string balance check
OK (no luau-compile binary in this sandbox — used an equivalent balance
checker). User-side acceptance (GUIA_SESION26 §4): 10/10 plain jumps, jump
after landing respects the single 1.8s native cooldown, Q/E/F abilities
unchanged, carry/drop + downed unchanged, one native (Sonic/Sally) unchanged.
Rollback: paste the 17 lines back (or restore the original script); nothing
else depends on the removed block.

### Related open thread from S25 (unchanged)
K9 SpellThiefGUI (17× AssemblyLinearVelocity = Vector3.zero, client-side)
remains the only LIVE suspect — contained to its owner character today;
containment audit is the natural future session if a freeze ever leaks.

## 21. SESSION 27 (2026-12-25) — FIRMA C persistent: the killer was default.luau's not-keepJumpActive branch (S22 list), NOT the InputControl

> User sent a screenshot: [DANTE-DEBUG] trace f02..f16 (+23ms..+408ms) JMP
> en=0 jp=60 velY=-0.0 canJump=true suelo=si -> FIRMA C + "DESPEGUE:
> Freefall tras señal ✓", jump still dead, ZERO [PursuitCore] guard lines.
> Decoded against code: the disable arrived +23ms after the jump signal =
> SAME frame. The S26-removed InputControl block disabled at +200ms
> (task.wait(0.2) first) -> it was never the (only) killer. The only writer
> that disables on the signal frame is default.luau v164's
> `if not keepJumpActive -> SetStateEnabled(Jumping,false)` branch. And the
> guard's silence: all 3 of its gates early-return without tag "pursuitcore"
> — the screenshot shows the downed menu (KILL ME/CONTINUE); a character
> recreated after downed/revive can lose the tag until re-morph.

### Fix (3 client files, cumulative)
A) default.luau: keepJumpActive = true UNCONDITIONALLY. The signal-frame
   disable branch is GONE for everyone. The 1.8s cooldown remains but only
   post-landing (3 landing branches untouched). Natives unaffected or
   cosmetic (+1 frame of enabled state).
B) pursuitMovementGuard: new isPursuitCharacter() helper = tag
   "pursuitcore" OR attribute HasPursuitAdapter (written by the bridge,
   pursuitBridge L2007). All 3 gates converted (executor L264, tick L724,
   hider L597). Immune to tag loss after downed/revive.
C) danteDebug: every trace now prints a CONTEXTO line first (char name,
   class, adapter attr, tags, whether keepJumpActive would apply) — the next
   screenshot is conclusive by itself.

### Verification (sandbox)
Isolated-block parse (luaparser, plain Lua) OK for all 3 inserted blocks;
delimiter delta vs HEAD balanced for all 3 files (raw parity was always off
by 3 in the original guard: ":)" inside warn strings — not a real issue).
9/9 functional checks: keepJumpActive unconditional, signal-frame branch
gone, 3x task.wait(1.8) intact, 3x landing SetStateEnabled intact, helper
defined + used 3x, HasPursuitAdapter recognized, CONTEXTO line present.
User-side: GUIA_SESION27.md §4 (10 plain jumps, downed->CONTINUE->jump
immediately — the exact screenshot scenario, post-land 1.8s window, native
control, abilities, CONTEXTO line if anything else fails).

### Lesson (LEARNING)
The S22 fix protected Dante by ADDING him to a list; the S27 fix protects
EVERYONE by deleting the harmful branch. List-membership fixes are fragile:
any character that loses its tag (downed/revive recreate) falls back into
the broken path AND simultaneously loses the guard safety net. Prefer
removing the footgun over granting exemptions from it.

## 22. SESSION 28 (2026-12-25) — The impulse that never was: UseJumpPower/JumpHeight mirage (FIRMA F) + Y-pin constraints (FIRMA G); protection must not be tag-gated

> User's post-S27 screenshot: CONTEXTO char='AmyRose_Dm0' adapter=? tags=[]
> keepJumpActive-entra=false; f01..f12 JMP en=1 jp=60 velY=-0.0 canJump=true
> suelo=si. Three facts: (1) en=1 ALL frames — S27 patch works, the gate
> stays open, and the impulse STILL never fires -> the gate was never the
> impulse killer; (2) Jumping state held 283ms+ with jp=60 and velY=-0.0 ->
> motor entered Jumping but applied ZERO impulse. With the gate open that
> means either UseJumpPower=false + JumpHeight=0 (jp=60 is a decoy — motor
> jumps by JumpHeight when UseJumpPower=false) or an orphan constraint pinning
> Y; (3) user's char has NO pursuitcore tag and NO HasPursuitAdapter -> the
> entire S21-S27 guard was OFF for their character (zero [PursuitCore] lines
> in console). User's ramp clue fits both: dead impulse never escapes on flat
> ground (contact never breaks), but on a slope + A/D the contact flickers
> one frame and the motor's impulse escapes occasionally.
> MY S27 BUG confessed: I used CollectionService in danteDebug without
> defining it — pcall swallowed the error, so 'tags=[]' was UNRELIABLE (user
> may have had tags we didn't see). Fixed in S28.

### Fix (2 client files)
A) danteDebug: CollectionService defined; every frame now logs useJP, jh
   (JumpHeight), hip, ws (WalkSpeed), anc (HRP anchored), pinY (names of
   LinearVelocity/BodyVelocity constraints pinning Y=0 with Y force); two new
   firmas: F (mirage: useJP=false or jh=0 with live signal) and G (constraint
   pin); CONTEXTO line extended with useJP/jh/hip/anc. Next screenshot is
   conclusive by itself.
B) pursuitMovementGuard: healJumpMirage (every Heartbeat, ANY character of
   the player, NO tag gate): stats.canJump=true + UseJumpPower=false +
   JumpHeight<=0 -> repair to UseJumpPower=true + official jumpPower (warn
   FIRMA F). During a live jump attempt, disable Y-pinning constraints on the
   HRP (warn FIRMA G; never touches the guard's own boost or knockback).
   Executor (S23 trampoline rescue) no longer tag-gated either — BUT new
   gate: if Jumping state is DISABLED (TD's legit 1.8s landing cooldown) the
   game wins, no rescue (prevents breaking native TD jump rhythm).

### Verification (sandbox)
Isolated-block parse OK (luaparser); delta-balance vs HEAD OK both files;
18/18 functional checks + B4 gate check. Note: luaparser does NOT support
Luau typed syntax (': Player') — parse blocks in isolation, never whole
files. Also: `x and A : B` (Luau if-then-else expr) is NOT valid Lua —
use `x and A or B` for universal compatibility.

### Lesson (LEARNING)
1) Tag-gating protection was a design flaw: the bug doesn't respect tags, so
   the healer must not either. Gates belong on LEGITIMATE STATES (cooldown,
   knockback, canMove, death), not on identity. 2) A property you don't log
   is a bug you can't see: JumpPower=60 hid UseJumpPower=false+JumpHeight=0
   for 7 sessions. 3) The user's 'sometimes works on ramps' clue was the
   single most diagnostic piece of info in the whole case — ask for and
   treasure environmental/behavioral clues. 4) Check your OWN patches for
   swallowed errors (the S27 CollectionService bug made 'tags=[]' a lie).

## 23. SESSION 28 CLOSURE (2026-12-25) — JUMP FIXED. Case closed with FIRMA D after 8 sessions

> User: "Esta solucionado. ya salta Ahora si quedo. Ahora salta como todo
> personaje normal." Closure screenshot (02:55:09): DESPEGUE: Freefall tras
> senal de salto; f01 JMP velY=79.5 -> f11 velY=-6.5 (full parabolic arc,
> 433ms); suelo=si->no from f03; FIRMA D: SALTO REAL (vel Y max=79.5).
> CONTEXTO now shows tags [dante morphed in-game alive canGrab canHit
> canPlay selected solo] (CollectionService S28 fix confirmed working — the
> S27 'tags=[]' was indeed my bug) and healthy props: useJP=true jh=10.0
> jp=75 hip=1.75 anc=no — exactly the OM-map morph values from
> morphs.server.luau L1115-1119 (jumpPower 75, jumpHeight 10).
> NOTE: no [PursuitCore] FIRMA F repair line visible in the closure shot —
> the properly-morphed dante gets healthy properties from the morph path
> itself; the S28 healer remains as the safety net for the ORIGINAL failing
> scenario (the un-morphed death-recreated character with no tags, which was
> the context of the failing capture). Status: CLOSED — do not reopen unless
> the zero-impulse signature (JMP state + velY pinned at -0.0) returns.
> User's next task (they will handle it themselves): Dante ANIMATIONS, then
> abilities. Animation map for that work: AnimHandler at
> StarterGui/GameModules/AnimHandler.luau (124 lines; LoadAnimation(humanoid,
> animationInstance) with pcall + parent-model animator preference + proxy
> rig retarget logic at L52); Dante player moveset at
> ReplicatedStorage/CharacterMovesets/Users/Dante/ (Quick Swing.luau uses
> script:FindFirstChild("Swing"..swing) children; Wingbeat/init.luau uses
> script.WingbeatPrepare/.WingbeatLeap/.WingbeatHit); Dante terminator
> moveset at ReplicatedStorage/CharacterMovesets/Zombies/Dante/ (Swing.luau
> script.Swing; Leap/init.luau). Animations are child Animation instances of
> each ability script.
## 24. SESSION 28b — MAPA DE ANIMACIONES DANTE (verificado en codigo)

> Pregunta del usuario: "donde modifico las animaciones de Dante?" Hechos
> verificados: (1) Las instancias Animation son HIJAS de los scripts de
> ability en Studio y NO existen en git — el tree S26 capturo solo .luau
> (cero .model.json en todo el dump). GuardiaSoulHub.project.json tampoco
> mapea ReplicatedStorage/CharacterMovesets, asi que Rojo NO las toca: se
> editan SOLO en Studio (Properties -> AnimationId). (2) Hijos exactos que
> busca cada script: Users/Dante/Quick Swing.luau L87 busca "Swing"..swing
> con swing alternando 1/2 (L32-35) => hijos Swing1, Swing2;
> Users/Dante/Wingbeat/init.luau L64/123/124 => hijos WingbeatPrepare,
> WingbeatLeap, WingbeatHit; Zombies/Dante/Swing.luau L29 => hijo Swing;
> Zombies/Dante/Leap/init.luau L60/119/120 => mismos Wingbeat*. (3)
> AnimHandler (StarterGui/GameModules/AnimHandler.luau, 124L) NO fija
> AnimationPriority (grep sin resultados): si una anim nueva la pisa el
> idle/walk, setear Priority=Action EN la instancia Animation de Studio.
> (4) Retarget: AnimHandler L52 prefiere el Animator del modelo padre —
> primer lugar a mirar si una anim no se ve (rig anidado PursuitCore).
> (5) Sonidos NO estan en los scripts: Quick Swing L46/67 reproduce hijos
> Sound "Swing1"/"Swing2"/"Hit" de Character.Weapon (dentro del rig en
> ServerStorage.characters.Dante); ahi tambien estan UpperFire/UpperTrail.
> (6) Locomocion (idle/walk): pursuitCharacter.luau no tiene referencias a
> Animate — el rig PursuitCore se inyecta completo y trae lo suyo; para
> tocar idle/walk editar el Animate del rig en ServerStorage.characters.

## 25. SESSION 29 — "EL ANIMATE ESTA VACIO" (screenshot del rig de Dante)

> User screenshot (upload/pasted_image_1798298635298.png): Explorer shows the
> Animate script INSIDE the Dante rig. Children: ScaleDampeningPercent (Num),
> then NumberValues climb/crawl/die/downed/fall/idle/jump/run/sit/toolnone/
> walk (all with expand arrows), then PlayEmote (LocalScript, selected) and
> SprintJump (Script). => Custom PURSUITCORE Animate (downed/crawl/SprintJump
> are not Roblox defaults; NumberValue states instead of StringValues; layout
> mirrors standard Roblox Animate otherwise). KEY clarifications given:
> (1) The # children are CONTAINERS — the Animation instances go INSIDE each
> NumberValue (that is why each has an expand arrow); "empty" must be checked
> by expanding walk/run and reading the child Animation's AnimationId in
> Properties, not by the icon list. (2) Edit the ServerStorage.characters
> Dante MASTER (source of truth; every morph clones from it), never the live
> Workspace copy. (3) VERIFIED RISK — the S16/S17 bridge forces the rig
> Humanoid into Physics state permanently (pursuitCharacter.luau: WalkSpeed=0
> L199, ChangeState(Physics) L193-196, re-forced on every StateChanged
> L231-240). If this Animate detects movement via the RIG humanoid's events
> (Running/GetState/StateChanged) it will NEVER fire — the PROXY is the one
> that walks. Original game nested the rig too, but Physics-forcing is OUR
> fix, so the original Animate logic may silently no-op here. SYMPTOM: Dante
> glides in static pose even with IDs filled. PATCH: inside the Animate,
> take events/states from the PROXY humanoid (script.Parent.Parent:
> FindFirstChildOfClass("Humanoid") — Animate.Parent=rig, rig.Parent=avatar
> proxy) but load tracks on the RIG's humanoid/Animator. TEST ORDER: fill
> walk+run IDs -> run in game -> if static glide, apply the proxy-patch.
> (4) If a NumberValue has NO Animation child inside: insert Animation
> under it, set AnimationId, name it as the script source expects (read the
> Animate source code — it references its state children directly).

## 26. SESSION 30 — ANIMACIONES DANTE: driver de locomoción psur-fiel (SHIPPED)

> User: "Sigue caminando en pose T... tendriamos que copiar el sistema de
> animaciones de psur para que sea mas fiel aqui tienes el nucleo x si se
> borro". Uploaded upload/nucleo.rar (full psur dump), extracted at
> work/nucleo/ (Client/Server/StarterGui; the movesets + GameModules).
> ANALYSIS OF PSUR (verified in its CharModule.luau): the rig IS the
> character — SetChar does p8.Character = clone.StarterCharacter:Clone(),
> Humanoid alive, its internal Animate (NumberValue drawers idle/walk/run/
> jump/fall/sit/die/downed/crawl/toolnone + PlayEmote + SprintJump) fires
> from the rig's OWN events. AnimHandler there is ONLY for ability anims
> (finds <model>.Animations override, else uses passed Animation). THE DUMP
> HAS NO RIGS (ServerStorage.CharacterFolders not dumped) — the real
> Animation IDs live ONLY in the user's Studio rig (drawers already have
> expand arrows = they contain Animation children).
> ROOT CAUSE OF T-POSE (why "fill the drawers" was never enough): the TD
> bridge (S16/S17) forces the rig Humanoid into Physics state permanently
> (pursuitCharacter L199 WalkSpeed=0, L193 ChangeState(Physics), L231-240
> re-forced on every StateChanged) — the rig's Animate NEVER fires because
> the PROXY is the one that walks. Same-root bug found in passing: ABILITY
> anims (Swing/Wingbeat) were loading on the PROXY's Animator (invisible) —
> movesets call AnimHandler.LoadAnimation(Character.Humanoid) and TD's
> AnimHandler had resolveAnimHost as DEAD CODE (never called).
> SHIPPED (3 files, all in git commit S30):
> 1) NEW Server/game/misc/pursuitBridge/pursuitAnimate.luau (ModuleScript,
>    9th sibling; morphs.server EXPECTED list untouched — loader only
>    requires the 7 it knows, pursuitCharacter gets the new one via
>    siblings()): psur-fiel state machine adapted proxy->rig. Events from
>    the PROXY Humanoid (Running w/ live speed, Jumping, StateChanged
>    Landed/Seated/Dead/Freefall/Jumping/Climbing, Seated, Died), tracks on
>    the RIG's Animator (created if missing, same one ability anims use).
>    Reads the rig's OWN drawers: Animate.<state> NumberValue -> Animation
>    child (accepts drawer-IS-Animation too). States: downed tag wins >
>    die > sit > jump > fall > climb > speed<2 idle else run (WALK_
>    THRESHOLD=2). Priority=Core, blend 0.2. Empty drawer = state skips
>    animation but still STOPS previous track (no stale walk loop). Safety
>    net: Heartbeat re-evaluate at 2 Hz (TD velocity-forcer moves proxy
>    without Running bursts). Idempotent per rig (active[rig] guard BEFORE
>    any Connect); cleanup on AncestryChanged + stopForPlayer in detach.
>    ALSO disables the rig's internal Animate (BaseScript.Enabled=false,
>    not Destroy — master in ServerStorage keeps its Animate intact).
> 2) pursuitCharacter.luau: +16 lines, 3 surgical insertions (get
>    "pursuitAnimate" in attach & detach; animateBridge.attach(player, rig,
>    humanoid) after the other bridges BEFORE deployInputControl;
>    stopForPlayer in detach). Zero existing lines modified.
> 3) StarterGui/GameModules/AnimHandler.luau: [FIX SESION 30] activated the
>    dead resolveAnimHost — gated by hostModel:GetAttribute("HasPursuitAdapter")
>    (set by pursuitHost.attachPlayer which runs BEFORE the driver; natives
>    unaffected); named-Animation search + track load now target the
>    RESOLVED host (nested rig), fixing invisible-Animator ability anims.
> VERIFICATION: scripts/s30_state_sim.py — state machine transcribed 1:1,
> 19/19 firmas PASS (A idle->run w/ blend & stop, B stop->idle, C full jump
> cycle jump/fall/land->idle, D downed tag beats Running + recovers on tag
> removal, E seated cycle, F Heartbeat safety-net w/ MoveDirection*WalkSpeed,
> G empty drawer = no track + previous stopped + recovers on next state,
> H die keeps playing, I second attach blocked by active[rig] guard).
> Syntax: luaparser OK on pursuitAnimate (after ::cast stripping);
> pursuitCharacter fails IDENTICALLY at HEAD (20 sessions working in the
> user's game) = parser limitation on Luau constructs, not a patch defect.
> INSTALL (GUIA_SESION30.md): create ModuleScript pursuitAnimate inside the
> pursuitBridge FOLDER (user's Studio runs the folder edition — S16-S28
> patches applied there successfully), replace pursuitCharacter + AnimHandler
> contents wholesale. NO Studio rig edits needed, NO IDs to fill: the driver
> reads the drawers the rig already ships.
> ACCEPTANCE: console line "[PursuitCore] Animación de <user> activa:
> driver proxy->rig (cajones Animate: N, ...)" then Dante walks animated
> (run), jumps (jump/fall), downed pose via tag, Quick Swing VISIBLE (first
> time — was loading on the invisible proxy).
> IF STILL T-POSE ON WALK: expand Animate.walk/run in the
> ServerStorage.characters.Dante MASTER and check each drawer holds an
> Animation child with AnimationId (create if missing). That is the ONLY
> remaining Studio-side dependency.

## 27. SESSION 31 — T-POSE PERSISTENTE: causa raíz del driver v1 (server-side Humanoid events) + pursuitAnimate v2 (SHIPPED)

> User: "Todavia dante se ve en pose T. Se supone que deberia utilizar las
> animaciones de animate no?... Fijate bn que el sistema de TD no este
> comprometiendo las animaciones de Dante". Git fetch: user pushed "ewe"
> commits containing S30 BYTE-IDENTICAL (pursuitAnimate 380L, pursuitCharacter
> +16, AnimHandler retarget) => install was EXACT, T-pose persists = driver
> design bug, not install. TD-INTEGRITY VERIFIED CLEAN (user's hypothesis
> checked piece by piece): rig welded root-to-root only (WeldConstraint
> PursuitCoreWeld L166-174, Motor6D untouched), hidePlayerParts searches R6
> names ("Torso","Left Arm"...) absent in the R15 rig, morphs only sets
> CollisionGroup/transparency on descendants, rig cloned from ServerStorage
> MASTER (L584) and injected L795 BEFORE attach L1139 (driver sees drawers).
> ROOT CAUSE (2 bugs, both mine):
> BUG 1 (lethal): v1 listened to Humanoid.Running / StateChanged / Jumping /
> MoveDirection of the proxy FROM THE SERVER. Those signals/properties are
> simulated by the OWNING CLIENT — they do NOT fire/update on the server for
> player characters. The server-side driver never saw movement => stuck
> pre-idle. Evidence in TD itself: decoyAI (the ONLY server-side animator in
> the game) works because the decoy is SetNetworkOwner(nil); grep shows no
> other server script uses Humanoid.Running.
> BUG 2: v1 resolved drawers ONLY as "NumberValue container with Animation
> child". psur pattern is the ID stored in the NumberValue's .Value
> ("rbxassetid://"..walk.Value); if the user's drawers follow the psur
> format, v1 found nothing at all => not even idle => T-pose.
> SHIPPED — pursuitAnimate.luau v2 (REWRITE, only file changed; attach/
> detach wiring + AnimHandler from S30 remain, already in user's Studio):
> * MOVEMENT = POSITION SAMPLER: Heartbeat at 10 Hz reads the proxy HRP
>   .Position (replicated every network frame) and computes horizontal
>   delta/dt = observed speed. NO Humanoid events, NO MoveDirection, NO
>   GetState — nothing the server cannot see.
> * AIR = AssemblyLinearVelocity.Y of proxy HRP (replicated): >+12 => jump,
>   <-12 => fall.
> * States: downed tag > die (Health<=0) > sit (Seated does replicate) >
>   jump/fall (velY) > speed<2 idle else run.
> * DRAWER RESOLUTION — 4 formats accepted per drawer: (A) numeric .Value =
>   ID (psur pattern), (B) Animation child inside container, (C) drawer IS
>   an Animation, (D) string .Value ("rbxassetid://..." or numeric string).
>   Plus run<->walk alias (rigs shipping only walk).
> * DIAGNOSTIC on attach: one console line listing per drawer the resolved
>   id (idle=rbxassetid://111 | walk=(vacio) | ...); if ZERO drawers have
>   ids => warn with the exact Studio instruction (fill NumberValue .Value
>   or add Animation child in the ServerStorage.characters MASTER, then
>   re-select Dante since each morph re-clones).
> * Rig's internal Animate disabled (BaseScript.Enabled=false); Animator on
>   rigHumanoid shared with ability anims (AnimHandler S30 retarget).
> VERIFICATION: scripts/s31_sampler_sim.py — 20/20 firmas PASS: idle after
> quiet samples (v1 could not even do this server-side), 16 studs/s => run
> with idle stopped, stop => idle, velY +50/-60 => jump/fall then land =>
> idle, downed tag beats movement + recovers, ALL 4 drawer formats resolve
> to the right id, run-alias-walk, empty drawer = no track + previous
> stopped + no error, diagnostic counts, second attach blocked by
> active[rig]. Syntax: luaparser OK on v2 (pursuitCharacter still fails the
> parser at HEAD identically = parser limitation, unchanged file).
> INSTALL: replace ONLY pursuitAnimate.luau inside the pursuitBridge folder
> (pursuitCharacter + AnimHandler already correct from S30). Re-select
> Dante. READ THE CONSOLE: "[PursuitCore][Anim] <user> cajones: idle=... |
> walk=... | run=..." — that single line now tells whether the drawers have
> ids at all (the S29 "fill the drawers" step may still be pending user-
> side; with format A they only need numbers in the .Value fields).

## 28. SESSION 31b — DUMP COMPLETO DEL RIG DANTE: cajones SÍ tienen ids; v2.1 (SHIPPED)

> User pasted the FULL rig dump (Workspace.characters.dante, 12498
> descendants). KEY FACTS: (1) Drawers HAVE ids via Animation CHILDREN
> (idle has Animation1+Animation2 variants; walk and run SHARE id
> 119704731157430; jump/fall/downed/die/crawl all set; climb/sit=0;
> toolnone=182393478 numeric) => "empty drawers" hypothesis from S29
> DISCARDED; format B (Animation child) is the real one, plus format A for
> toolnone. (2) The rig's internal Animate script is EMPTY (save tool
> stripped the code: "Saved by UniversalSynSaveInstance... Decompiling is
> disabled") => the rig could NEVER self-animate in TD; our driver is the
> only path. Dump's own conclusion matches. (3) HumanoidRootPart
> Anchored=true in the master — pursuitCharacter.attach already unanchors
> all BaseParts (S16). (4) Stats folder confirmed: WalkSpeed=16,
> RunSpeed=30, Sprinting=true, plus Wingbeat vars (flight) and Quick Swing
> cooldown. (5) HURTBOX 3x6x3 already IN the rig (CanCollide) — our attach
> adds one only if missing. (6) RISK REALIZED: ids are 15-digit assets
> published by the ORIGINAL game's account; a copied game under another
> account may NOT be allowed to load them (rbxassetid requires ownership
> unless public) => v2 must detect load failure, not assume.
> Git check: origin/main still at "ewe" (S30) => user had NOT installed
> v2 yet when they reported T-pose; v2 (commit b7bb8f3) + v2.1 now both
> pending install.
> SHIPPED — pursuitAnimate.luau v2.1 (same single file; wiring from S30
> untouched):
> * walk/run split using the rig's OWN Stats: runThreshold = midpoint of
>   Stats.WalkSpeed and Stats.RunNumber (16/30 => 23 studs/s). Observed
>   speed < 23 => walk, >= 23 => run. No Stats folder => threshold=2 (all
>   movement is run, v2 behavior). Bug caught by sim: first draft used
>   math.huge which sent EVERYTHING to walk; fixed to SPEED_THRESHOLD.
> * Random VARIANT among Animation children of a drawer (idle's
>   Animation1/Animation2 like classic Roblox Animate).
> * verifyLoadAfter3s: 3 s after attach, every loaded track with
>   Length==0 is reported: "[PursuitCore][Anim] <user>: ids que NO
>   cargaron (track.Length=0): ... Causa usual: animaciones publicadas
>   por la cuenta del juego ORIGINAL... PLAN B: publica los
>   KeyframeSequence del rig (ServerStorage.RBX_ANIMSAVES.dante) desde TU
>   cuenta (Studio: right-click KeyframeSequence > Save to Roblox) y
>   reemplaza los ids en los cajones del rig MASTER."
> * Kept from v2: position sampler 10 Hz, velY air detection, 4 drawer
>   formats, run<->walk alias, per-drawer diagnostic line, downed/die/sit
>   priority, rig-internal Animate disabled, shared Animator with ability
>   anims (AnimHandler S30).
> VERIFICATION: scripts/s32_dump_sim.py 8/8 PASS (16=>walk, 30=>run,
>   threshold exactly 23, 22.9=>walk, no-Stats=>run, variants valid,
>   Length=0 detection lists idle+walk, no false report for uncached
>   states); s31_sampler_sim.py regression 20/20 PASS; luaparser OK
>   (rewrote the Luau if-expression into classic form for portability).
> NEXT if T-pose persists after installing v2.1: read the TWO console
> lines (drawer diagnostic + load verification). Either the drawers have
> no ids (impossible per dump) or the ids fail to load (ownership) —
> plan B above. Wingbeat/SprintJump/sounds are ability-side (AnimHandler
> + movesets), not locomotion — separate work if user wants them.

## 29. SESSION 35 (2026-12-27) — Dante's TWO ATTACKS adapted to our pursuitcore (Quick Swing + Wingbeat, SHIPPED)

> User request: "adaptar los ataques ambos ataques al juego a nuestra version
> propia de pursuitcore las 2 habilidades de dante sus mismas funciones todo
> igual tienes el nucleo asi que eso te puede servir". Fresh fetch (61bb2d0,
> 2026-12-26) + nucleo.rar re-extracted to work dir.

### 29.1 GAP DISCOVERED (the blocker nobody had seen): NO COOLDOWN TICKER
> The original game's server had a 1 Hz loop decrementing Stats.Cooldowns.<move>
> and Stats.IFrames — LOST with the dump ("Server Scripts are IMPOSSIBLE to
> save"). Without it, moveset writes "Wingbeat = 22" and it NEVER reaches 0:
> the ability works ONCE and stays dead forever, and IFrames.Value 0.8/0.5
> windows stay stuck (permanent pseudo-invulnerability for movesets that read
> it). S19 had shipped the Stat VALUES but not the decay loop.

### 29.2 What shipped (2 movesets adapted + bridge patches, BOTH editions)
- **ReplicatedStorage/CharacterMovesets/Users/Dante/Quick Swing.luau** (REWRITTEN,
  --!nonstrict + S35 header): same original logic/flow/values (E key, cd 22,
  IFrames 0.8, "Invulnerable" indicator 1.2 s, hitbox 4x5x6 @ (0,0,-2) r15,
  Stun 1-0.1*(stacks-1) kb 25, XP 5/15, swing alternation Swing1/Swing2,
  UpperFire/UpperTrail VFX). TD adaptations ONLY where original paths can't
  exist in TD:
  * `#game.Teams.Users:GetPlayers() <= 1` (host's Team Users is AutoAssignable
    =false, nobody assigns it in TD => always 0 => solo-double never fired):
    equivalent `soloSurvivor()` = count chars tagged survivor/alive, not
    dead/downed; <= 1 => stun 2 (LMS-equivalent, faithful).
  * `v1.Parent.Parent == workspace.Players.Zombies` (no such container in TD):
    equivalent `victimIsKillerSide()` = victim model tagged exe/minion => cd
    /= 2 (faithful to "half cooldown vs enemy-side").
- **ReplicatedStorage/CharacterMovesets/Users/Dante/Wingbeat/init.luau**
  (REWRITTEN, --!nonstrict + S35 header): client branch kept 1:1 (ClickPrompt
  clone + Device mobile frame, WingbeatPrepare aim loop 666 ticks @1/240,
  JumpPower lock, WingbeatLeap + BodyVelocity cam*80+20up decaying 15/tick,
  landing raycast, MightAswellJump FireServer(true/false,"Cancel"), OnClient
  Event victim-face turn). Server branch kept 1:1 with same two TD
  equivalences (soloSurvivor => stun 3 [original 1.5->3]; killer-side => cd
  20/2=10) + same stats writes (30/10/20/4/0, Sprinting/CanSprintToggle
  flight lock, WingbeatReady gate that blocks Quick Swing mid-flight,
  6-attempt air hitbox 7.5x7x7.5 @ (0,-0.5,0) r3, FireClient(victim) to
  spin the attacker, Quick Swing reset-to-0 after a hit landing).
- **pursuitHost (folder + single-file editions)**: [S35] TICKER DE STATS —
  0.1 s server loop draining every Stats.Cooldowns NumberValue and
  Stats.IFrames (iframes-tagged chars frozen: TD's own 7 s mirror is
  tag-bridged, not ticked) + [S35] host.connectMovesetRemotes(player):
  binds the copied InputControl's inner "MightAswellJump" RemoteEvent
  (server-side flight listener the dump lost: validates owner +
  HasPursuitAdapter + alive, sets PursuitWingbeatAirborne attribute).
- **pursuitCharacter (both editions)**: deployInputControl now calls
  host.connectMovesetRemotes after cloning InputControl to the Backpack.

### 29.3 Verification (scripts/ persisted)
- scripts/s35_syntax.py: desugars Luau (annotations/casts/compound/continue/
  directives) -> Lua 5.5 load(): 6/6 files SYNTAX OK (incl. untouched Pistol
  control); + 20 content guards PASS; + 0 forbidden ACTIVE code (Teams/Users
  & Zombies refs only remain in comments).
- scripts/s35_final_check.py (QS+ticker): 15/15 PASS — IFrames .8, cd 22->11
  (killer-side halving), stun 1.0 normal / 2.0 solo-survivor / kb 25 / XP
  award / miss-silent / minion routed; ticker 22->21.7 & .8->.5; IFrames
  frozen while TD iframes tag set.
- scripts/s35_suite_wb.py: 7/7 PASS — WingbeatReady gate, cd 30, Sprinting
  locks, flight IFrames .5 refresh, QS floor 4, hit => FireClient(victim) +
  Stun + XP + cd 20->10 + QS reset 0, post-flight Sprinting/Ready restore.
- KNOWN SIM LIMITS (mock, not code): task.wait no-op made the flight
  repeat-loop unbounded -> bounded via 8-call counter in the mock; vector
  mocks needed __add (Position + Velocity) and Weapon.shriek direct field —
  all MOCK artifacts.

### 29.4 Zip (ONLY modified/created): the 2 movesets + pursuitHost +
pursuitCharacter + pursuitBridge.luau (single-file edition) + docs/CACHE.md +
docs/LEARNING.md + GUIA_SESION35.md. NOTE: repo has BOTH root CACHE.md
(2298 L, current through S31b) and docs/CACHE.md (1941 L, stale at S25) —
the ROOT one is the live copy; docs/ gets the S35 continuation this session
(zips always ship docs/ per convention, the root file stays the user's).

### 29.5 Acceptance (user, in Studio): select Dante ->
* E: swing + fire VFX + sounds (needs rig Weapon children present in the
  user's Studio copy), stun 1 s on EXE (2 s when last survivor), cd 22 s
  counting DOWN in the ability button (ticker!), 11 s if the victim is
  exe/minion.
* Q: aim (camera-lock ~2.8 s) -> click => leap; while flying the button shows
  the QS floor 4; hit an EXE mid-air => big stun + victim-face turn + cd
  20->10 + QS reset 0. Cancel => cd 10.
* Kill (or wait) => cooldowns keep ticking for every morphed character.

## 30. SESSION 36 (2026-12-27) — "no veo los botones" + "saltar lagea el cliente" (SHIPPED)

> User report after S35: (1) ability buttons (icons/keybind letters) never
> appear; (2) jumping lags the client. Both root-caused in code:

### 30.1 WHY THE BUTTONS NEVER APPEARED — three replication races + a dead
> script (all in the copied InputControl, which starts the FIRST frame the
> Backpack clone exists):
> * RACE 1 (L7 `gui = player.PlayerGui.GameGUI`): GameGUI is provisioned
>   SERVER-side during the morph and replicates asynchronously — a direct
>   index in frame 1 throws "GameGUI is not a valid member" and kills the
>   script INSTANTLY => 0 buttons, silently. task.wait(1) came AFTER the
>   read; it never helped.
> * RACE 2 (L69 `char.Stats.Cooldowns:FindFirstChild`): Stats also
>   replicates late; nil index kills the button `for` on the FIRST move.
> * RACE 3 (L88 `script.ServerRemote.OnClientEvent`): the RemoteEvent child
>   of the InputControl exists only if the user manually created it (S11
>   guide asked them to); missing => the for dies as well.
> FIX (InputControl/init.client.luau, [S36] header): WaitForChild(GameGUI,30)
> + warn-and-abort if missing; re-read Character after the wait; per-move
> `v4` resolved with FindFirstChild + WaitForChild fallback (button still
> renders without live cooldown count if Stats never shows); v4 nil-safe in
> ActivateMove gate and the until-loop (`v4 == nil or ...`); ServerRemote
> consumed only if it exists.
> ALSO: pursuitHost/pursuitBridge now PROVISION the ServerRemote inside the
> cloned InputControl if missing (the manual Studio step from S11 §3 step 6
> is obsolete).

### 30.2 THE MISSING LISTENER SINCE S11 — the reason abilities did nothing
> even when buttons worked: InputControl fires ServerRemote:FireServer(v1)
> on every key press; in the ORIGINAL the server CharModule listened and ran
> moveset.Function(player) ON THE SERVER (hitbox/stun/cooldown/XP branch).
> Our bridge NEVER had that listener — S35 movesets' server branches were
> unreachable through the input path (only Wingbeat's client leg worked).
> FIX: host.connectMovesetRemotes [S36] binds ServerRemote.OnServerEvent:
> validates owner + HasPursuitAdapter + alive, resolves the moveset
> ModuleScript by Stats.Name under PursuitTeam + LobbyGUI.SelectedUser
> folder, requires the ORIGINAL from ReplicatedStorage (the RemoteEvent
> payload is a serialized copy — never require it), pcall-runs
> Function(player) server-side, and FireClients the module back so the
> InputControl drops its debounce (like the original echo). "DropCarrying"
> and strings: ignored (no carry system in TD).

### 30.3 "JUMPING LAGS THE CLIENT" — double impulse + state stomp
> The movement guard's jump executor fired the rescue on the SAME Heartbeat
> as the raw jump input: LinearVelocity(0,100000,0) + velY write +
> ChangeState(Freefall) ON TOP of the now-healthy native jump (S25/S26 fixed
> it) => double impulse (60+60), Freefall stomping the native Jumping state
> (broken jump animation), and the anti-ghost re-creation churn during the
> 0.9 s window => visible stutter. FIX: JUMP_NATIVE_GRACE = 0.25 s — the
> FIRST rescue of an attempt now waits for the native liftoff; if the jump
> is healthy the executor returns earlier (FloorMaterial Air / velY >= 30)
> and touches NOTHING. Anti-ghost re-creations (non-first rescues) keep the
> 0.12 s throttle, unaffected by the grace.

### 30.4 Verification
> scripts/s36_final_check.py 8/8 (handler: valid payload -> server branch,
> forged rejected, string ignored, non-owner rejected; grace blocks at
> 50 ms, allows at 300 ms, anti-ghost unaffected). Regression: S35 suites
> 15/15 + 7/7 + syntax ALL OK after edits. s35_syntax.py extended to elide
> Luau if-expressions for parse (InputControl uses `x = if c then a else b`).

### 30.5 Zip contents (ONLY these): InputControl/init.client.luau,
> pursuitHost.luau (folder), pursuitCharacter.luau unchanged this session
> (S35 version stays), pursuitBridge.luau (single-file),
> StarterGui/client/pursuitMovementGuard.client.luau, docs/CACHE.md,
> docs/LEARNING.md, GUIA_SESION36.md.

## 31. SESSION 37 (2026-12-27) — Wingbeat (carpeta) sin rama server + salto FIRMA C retrasado (SHIPPED)

> User report after S36: (1) the two Dante ability buttons now SHOW (S36 fix
> worked) but using them "does nothing" and a consola error mentioning
> 'speelthief/(esta habilidad no está cableada)'; (2) jump got bad AGAIN.

### 31.1 THE ABILITY BUG — Wingbeat is a FOLDER, not a ModuleScript
> host S36 resolves the move by Stats.Name via
> charFolder:FindFirstChild(moveName):IsA("ModuleScript"). For Quick Swing
> (a plain ModuleScript) that works; for WINGBEAT it is a FOLDER containing
> init.luau (Dante/init.luau requires children — folders are the game's own
> convention). IsA("ModuleScript") = false -> return SILENCIO -> Wingbeat's
> server branch (flight, stun, cooldowns, XP) NEVER ran: Q pressed → client
> anim played (InputControl calls v1.Function locally) but nothing happened
> server-side, which the user reads as "habilidad no cableada".
> FIX [S37]: if the resolved child is a Folder, look for `init` inside and
> use that ModuleScript; if still not a ModuleScript, warn explicitly
> (no more silent returns). Applied to BOTH editions (pursuitHost.luau
> folder edition + pursuitBridge.luau single-file).
> The 'speelthief' mention: web search found no such system (it's a Roblox
> game name); the only similar warn in OUR repo is spellThief.luau L126
> "[SpellThief] Fase de habilidad no implementada" — that's the TD's own
> stolen-spell system (unrelated to Dante), most likely noise the user saw
> next to OUR silent failure. Root cause of "ability not wired" was the
> folder bug above.

### 31.2 THE JUMP REGRESSION — grace 0.25 s + Jumping-state gate
> Two compounding problems for Dante (FIRMA C — native liftoff NEVER
> happens): (a) JUMP_NATIVE_GRACE 0.25 s meant a VISIBLE 0.25 s dead time
> on every single jump ("aprieto y no pasa nada"); (b) worse: the TD's
> SetJumpCooldown disables HumanoidStateType.Jumping for 1.8 s after each
> landing, and jumpGatesOpen returns false while disabled -> during that
> window the rescue NEVER fires even after the grace -> Dante can't jump
> again for ~2 s = "se puso mrd otra vez".
> FIX [S37]: grace 0.25 -> 0.10 s (native healthy liftoff takes 1-2 frames;
> FIRMA C users no longer perceive delay) + gate exception: a PURSUIT
> character with a LIVE attempt (jumpSignalAt or jumpInputAt) may be
> rescued even while the Jumping state is disabled — the rescue doesn't
> need the state (it writes velY + Freefall directly). TD natives keep the
> full gate because their native jump DOES depend on the state. Blanket
> bypass avoided: pursuit WITHOUT live attempt still blocked.

### 31.3 Verification
> scripts/s37_final_check.py 9/9 (folder+init resolves to inner ModuleScript,
> folder w/o init stays folder, plain ModuleScript passes, grace 0.10 blocks
> 50 ms / allows 200 ms, FIRMA C exception matrix: pursuit+attempt allowed,
> TD native blocked, healthy allowed, pursuit w/o attempt blocked).
> Regression: S36 8/8, S35 15/15 + 7/7, syntax ALL OK.

### 31.4 Zip contents: pursuitHost.luau (folder edition),
> pursuitBridge.luau (single-file), StarterGui/client/pursuitMovementGuard
> .client.luau, docs/CACHE.md, docs/LEARNING.md, GUIA_SESION37.md.
> InputControl + pursuitCharacter unchanged from S36 zip.

## 32. SESSION 37b (2026-12-27) — "speelthief no cableada" era el HUD del TD + LAG del dummy de selección (SHIPPED)

> User (after fetching upstream git — upstream == our S37 + their own edits):
> pressing the two Dante ability buttons shows a 'speelthief... esta
> habilidad no está cableada' error; and FPS drop in the selection screen
> when Dante's model is generated + lag when jumping.

### 32.1 THE REAL 'speelthief' ERROR — the user's own HUD buttons
> The user added Dante buttons to the TD ability HUD
> (abilities/init.luau: createAbility("quickSwing","E") / ("wingbeat","Q")).
> Pressing them flows: HUD keybind -> CastCustomLoadoutSpell
> (SpellThiefGUI.client.luau _G hook) -> thiefRemote:FireServer(
> "CastStoredSpell", pos, "quickSwing") -> server executeStolenSpell ->
> thiefAbilities["quickSwing"] == nil -> warn "[SpellThief] Fase de
> habilidad no implementada: quickSwing". Dante's moves are PURSUIT movesets,
> not thief spells — the router was simply wrong.
> FIX [S37b] in CastCustomLoadoutSpell: intercept spellName
> "quickSwing"/"wingbeat" BEFORE the thief path, resolve the moveset
> (reusing the S37 folder->init.luau resolution for Wingbeat), run its CLIENT
> branch locally (pursuitMove.Function(LocalPlayer)), echo to the server via
> the InputControl clone's ServerRemote (host S37 runs the server branch),
> brief setNativeButtonState feedback. Real spells (fireTornado etc.) are
> untouched. Note: the gate P0 in spellThief.luau only blocks outside
> Studio, so the warn DID reach the user in Studio testing.

### 32.2 THE LAG — two contributors, one ours to fix
> (1) OURS: provisionSelectionDummies (host) cloned the ENTIRE rig as the
> selection dummy. The folder edition (the user's) did NOT strip scripts
> (only the single-file edition did, S18): LocalScripts inside the dummy
> START on every client once parented to ReplicatedStorage.dummies.selection
> and run forever in the lobby. Sounds and RemoteEvents also stayed alive.
> FIX [S37b]: sanitize the dummy clone in BOTH editions — destroy
> BaseScript/RemoteEvent/RemoteFunction/Sound descendants; keep visuals
> (BaseParts/Decals/textures). Also aligned physics: only HRP anchored
> (S22 pattern: tween moves HRP, Motor6D drags the body), CanTouch/CanQuery
> off on all parts.
> (2) NOT ours: the rig's own render weight (meshes/textures live in the
> user's Studio, not in git). If FPS still drop while LOOKING at the dummy
> after this fix, the rig itself is heavy — advise checking its texture
> sizes / mesh detail / any ParticleEmitters in the rig.
> Jump-time lag spikes = the rescue burst (constraint + velY write +
> ChangeState) are per-jump one-offs, not per-frame; the guardian is
> throttled in idle (0.5 s sweeps, 0.10 s grace).

### 32.3 Verification
> scripts/s37_final_check.py EXTENDED: 19/19 PASS (base 9 + diversion
> matrix: quickSwing/wingbeat divert to the right moveset name, real spell
> NOT diverted, dummy sanitizer removes BaseScript/RemoteEvent/
> RemoteFunction/Sound, keeps BasePart/Decal, folder->init reuse). Syntax
> 4/4 OK (incl. SpellThiefGUI). Regression: S36 8/8, S35 15/15 + 7/7.

### 32.4 Zip contents (S37b): pursuitHost.luau (folder ed.),
> pursuitBridge.luau (single-file), StarterGui/client/
> SpellThiefGUI.client.luau + docs + GUIA_SESION37b.md.
> pursuitMovementGuard unchanged this round (S37 kept).

## 33. SESSION 38 (2026-12-27) — PURSUITCORE RETIRED: Dante is now a NATIVE TD character (SHIPPED)

> User decision: "ELIMINAREMOS ESTA MRD del pursuit; pasaremos todo a que
> sea tipo TD el personaje, pero las habilidades hay que adaptar al
> sistema, y creame un bat para borrar los luau que no vamos a usar mas."

### 33.1 The port (TD-native re-implementation, no bridge)
> Server: Server/game/abilities/dante.luau (pattern knuckles.luau) —
> quickSwing (windup 0.1, range 15, stun 1 - 0.1*(stacks-1), 2 if LMS,
> knockback 25, invincibility tag 0.8 s, cd 22 -> 11 vs exe/minion),
> wingbeatStart/End/Hit (tag "flying", invincible while flying, air hit
> stun 1.5 -> 3 solo, FireClient "wingbeatFace" to face the victim).
> Registered in abilityHandlers (abilities/init.luau) + require(script.dante).
> Client: abilityBasics/dante/{init,quickSwing,wingbeat}.luau — the HUD
> button path requires abilityBasics/<class>/<move>.luau children and calls
> module[move](inputState), so EACH MOVE IS ITS OWN FILE exposing
> v0.<move> (learned from knuckles/punch.luau). Wingbeat flight follows the
> tailsdoll/fly.luau pattern (RenderStepped + AssemblyLinearVelocity,
> 80 + 20 up along camera, stun/knock/death cuts). Router R15 gate: rigs
> without the R6 "torso" folder now mount dante BEFORE returning (the old
> S17 guard silently skipped mounting). The user's HUD buttons branch
> (elseif v56 == "dante" with createAbility) was LOST from the working
> copy during an intermediate stash — restored with native wiring.
> Locomotion: Server/game/misc/danteAnimator.server.luau (port of
> pursuitAnimate essentials): the nested rig's Humanoid is in Physics
> (the proxy walks), so its Animate never fires — without this driver
> Dante stands in T-pose. 10 Hz sampler, cached tracks, drawer aliases
> walk<->run.
> RigConverter: isNativeR15Character (tag dante OR nested Model with
> Humanoid) + prepareNativeProxy inlined (prepareProxy essentials).
> morphs.server: bridge attach removed; Dante's rig resolved INLINE from
> ServerStorage.characters (container StarterCharacter or bare Model).
> hitReg: pursuitDamageRequested listener block removed (838->839 lines).

### 33.2 The .bat (download/limpiar_pursuitcore.bat)
> Deletes: pursuitBridge.luau + pursuitBridge/ folder, pursuitWorld.luau
> (RS), CharacterMovesets InputControl + Users + Zombies + Terminators,
> danteAnimDebug x2, danteDebug, pursuitMovementGuard,
> pursuitAnimateClient. Backs up EVERYTHING to pursuitcore_backup/ first,
> writes limpieza_pursuitcore.log. KEEPS GameModules (AnimHandler/
> DamageModule/HitboxModule — Dante still uses them), danteAnimator,
> dante abilities. Nil-safe readers of pursuitWorld (healthbars/intro/
> selection shortcuts, dataStorage) degrade gracefully once it is gone.

### 33.3 Verification
> scripts/s38_final_check.py: 30/30 (handlers, server gates, LMS doubled
> stun, cd halved vs enemy, R15 router branch, per-move submodule shape,
> fly pattern, S37b diversion gone, bridge refs cleaned, .bat contents).
> Regression S35 15/15, S36 8/8, S37 19/19. Syntax 10/10 (extended
> desugar: typed for-loops, nested brace types, single-line if += guards).
> Zip S38: 5 new + 8 modified files + docs + GUIA_SESION38.md.

## 34. SESSION 38b (2026-12-27) — "el modelo de Dante no se ve": empty routing table + attach-less rig (SHIPPED)

> User report after applying S38 (commit b2611b6): "el modelo de dante no se
> ve, sera que el rig esta borrando el cuerpo?" Fresh fetch + full diagnosis.
> NOTE: S38 native conversion (danteAnimator, abilities/dante.luau, RigConverter
> prepareNativeProxy, morphs native-rig block) was delivered by a parallel
> session as §33; this session FIXED its two integration gaps.

### 34.1 ROOT CAUSE (two stacked, verified in code)
1. **`PURSUITCORE_NAMES = { }` was EMPTY.** The S38 .bat guide (FASE 3) had
   suggested emptying it for a "pure TD dummy" design, but the ACTUAL S38
   design (§33) kept the rig-inside-avatar morph: its new rig-resolution
   block is gated by `if PURSUITCORE_NAMES[characterName] then`. With the
   table empty that block was DEAD CODE and Dante fell into the TD-native
   DUMMY path, which moves ONLY Folder/Configuration/Model children of the
   cloned dummy into the avatar — an R15 rig's visible parts are BaseParts,
   so NOTHING visible was moved — and then `hidePlayerParts(currentCharacter)`
   (recursive FindFirstChild by R6/R15 part names) hid the real body.
   Result: invisible character. The rig does NOT delete the body; it just
   never replaced the hidden one.
2. **Nobody mounted the rig clone.** Even in the right branch, morphs only
   did `pursuitRigClone.Parent = currentCharacter`. Everything else had been
   `pursuitCharacter.attach` (deleted with the bridge): PivotTo + WeldConstraint
   to the avatar HRP, parts unanchored+massless (S16), rig Humanoid forced to
   Physics + StateChanged re-enforcer (S16/S17), Hurtbox (HitboxModule looks
   for parts named "Hurtbox"), username label, rig-internal Animate disabled.
   Without it the rig floats at template position / two humanoids fight.
3. (Bonus bug) **danteAnimator mounted on a 6-second window after spawn** —
   the Dante morph happens minutes later in the lobby, so the driver NEVER
   attached → T-pose slide even with the rig visible.

### 34.2 What shipped (3 patches + dead-code cleanup, all in 2 files)
- morphs.server.luau:
  * `local PURSUITCORE_NAMES = { dante = true }` — fixed list, no runtime
    fillers anymore.
  * Native attach glue INLINE in the `if pursuitRigClone then` block (faithful
    port of the old attach from git 48011dc: rigYOffset 0, walkSpeed 16,
    JumpPower 60, Hurtbox 2x2x1 CanQuery, Physics + re-enforcer): Parent →
    PivotTo(HRP) → WeldConstraint "NativeRigWeld" (avatar HRP ↔ rig HRP) →
    parts CanCollide=false/CanQuery/CanTouch/Anchored=false/Massless=true →
    rig Humanoid puppet (Physics, WalkSpeed 0, AutoRotate off, DisplayName,
    DisplayDistanceType None) + StateChanged re-enforcer → Hurtbox →
    UsernameLabel billboard → rig-internal Animate.Disabled = true (the
    driver is danteAnimator) → proxy unfreeze (PlatformStand/Sit/WalkSpeed).
  * REMOVED the dead bridge loader block (273→16 lines: bridgeOk/bridgeWhy/
    livePursuitDiagnosis/loader + startup RESUMEN) and the S20 world-B
    registry block (35→6): their files were deleted in S38 and their startup
    warns ("el puente NO cargo", "Dante NO podra elegirse") were misleading.
- danteAnimator.server.luau: mounting via CollectionService
  GetInstanceAddedSignal("dante") + initial GetTagged sweep + CharacterAdded
  backup (attachAnimator stays idempotent via its DanteAnimator marker);
  wait window 6s → 10s with early-out if the character disappears.

### 34.3 Verification (scripts/s38b_*)
- s38b_syntax.py — 7/7 SYNTAX OK (state-machine desugarer → luaparser;
  handles param/return/local type annotations, `::` casts, compound assigns,
  typed for-loop vars with keyword-aware whitespace rollback).
- s38b_guards.py — 39/39 PASS (table fixed & declared before use, native
  resolution block, glue completeness + order Parent→PivotTo→weld→hide,
  AddTag after glue, no live references to deleted modules, animator
  tag-signal mounting, no 6s window).
- s38b_patch_morphs.py — the dead-block removal itself is anchor-asserted
  (it caught and prevented deleting the PURSUITCORE_NAMES declaration that
  lived inside the removed range).
- Honest limitation: no Roblox runtime in the sandbox; first Studio run is
  the final acceptance.

### 34.4 User acceptance
Select Dante → model VISIBLE and follows the player; DevConsole shows
"[MORPHS] PursuitCore retirado..." at startup and "[MORPHS] Rig nativo de
dante montado: pivote, soldadura, titere Physics y Hurtbox listos." on
selection; walk/run/jump animate (danteAnimator); E/Q work (native S38
abilities). If the rig is still invisible, check the rig template exists in
ServerStorage.characters as container+StarterCharacter or Model+Humanoid
(the resolver warns "[MORPHS] No se encontro el rig de dante..." otherwise).

## 35. SESSION 38c (2026-12-27) — "model appears but T-pose again + can't jump" (SHIPPED)

> User report after S38b (commit a7fc299, applied EXACTLY — cmp identical):
> the model appeared (routing+weld OK) but Dante T-poses and cannot jump.
> Both were integration holes of the S38 native conversion, NOT of the S38b
> glue itself: with the morph finally working, two missing pieces of the old
> bridge surfaced at once.

### 35.1 ROOT CAUSE 1 — T-pose: the working driver was CLIENT-side
The old system's final locomotion driver (S33/34) is the rig's INTERNAL
"Animate" LocalScript: it runs on the owning player's client, reads the
PROXY's humanoid states (+ PlayerGui.stats isRunning/canRun), plays the rig
drawer animations from the client — standard Roblox model (client owns its
character's animation; tracks replicate). The parallel S38 session wrote
danteAnimator with SERVER-side Animator:LoadAnimation (repeating the S29-31
v1 mistake), and S38b bet on it by disabling the internal Animate
(`rigAnimate.Disabled = true`) → nothing visually drove the rig → T-pose.
The S34 Animate is nil-safe without the old Stats folder (checks
`stats and stats:FindFirstChild("Sprinting")`) so it works standalone.

### 35.2 ROOT CAUSE 2 — jump: the S21 post-stun hook was deleted with the bridge
- ApplyStun (stunning.luau ~467-472) zeroes `WalkSpeed=0` AND `JumpPower=0`
  on the SERVER.
- removeStunEffectsFromCharacter only restores `AutoRotate`.
- The client restorer (StarterGui/client/animator/movement.luau — a
  PER-DUMMY script grafted with each native character's morph) only reacts
  to CHANGES of stats attributes (walkingSpeed/jumpPower), which never fire
  post-stun; Dante's rig comes from ServerStorage WITHOUT those TD scripts.
- The old pursuitCharacter attach had the S21 hook for EXACTLY this bug
  ("camina pero no salta"): CollectionService removed-"stunned" signal →
  server-side restore of WalkSpeed (16) and JumpPower (official
  PlayerGui.stats jumpPower attribute, 60 / 75 OM, fallback 60),
  respecting legit holds (downed/stunned/dead/knocked/grabbed/ragdolled,
  Health<=0) and intentional server anchoring (Requiem/tortura: anchored
  HRP → untouched), each value restored independently (S21 comment).
  The cleanup deleted it → one stun = no jump forever.

### 35.3 What shipped (2 files)
- morphs.server.luau:
  * Glue [6] now sets `rigAnimate.Disabled = false` (internal S33/34 client
    driver IS the locomotion owner).
  * Glue [8] NEW: S21 post-stun hook ported inline (removed-"stunned"
    signal for this character, 0.25 s replication wait, independent
    WalkSpeed/JumpPower restore from official stats, legitHold + anchored
    HRP respected, disconnects when the character is destroyed).
  * Glue [9] NEW: S17 guardian ported compact (1 Hz per character: release
    stuck PlatformStand/Sit [Sit without SeatPart], unanchor re-anchored rig
    parts — "un rig anclado y soldado TRABA al personaje entero").
  * `CollectionService` imported (the hook needs it).
- danteAnimator.server.luau: DEFERS to the internal Animate — if the rig has
  an "Animate" BaseScript that is not Disabled, the server driver does NOT
  mount (marker destroyed). It stays as FALLBACK for future R15 rigs
  without an internal Animate. Header/print updated accordingly.

### 35.4 Verification (scripts/s38b_syntax.py, s38c_guards.py)
- 7/7 SYNTAX OK. The syntax check EARNED its keep this session: it caught a
  missing `end` introduced by a sloppy Edit (replacing "end + print" without
  re-including the end — the S38c docs_zip anchors now avoid that pattern).
- 28/28 semantic guards (S38c): Animate enabled, hook completeness (signal,
  WalkSpeed 16, stats jumpPower, UseJumpPower, 0.25 s, legitHold, anchored
  HRP, disconnect), guardian completeness, S38b glue intact, danteAnimator
  deferral + tag mounting + idempotence.
- Honest limitation: no Roblox runtime here; Studio run is the acceptance.

### 35.5 User acceptance
Select Dante → model visible AND animated (idle/walk/run from the rig's own
Animate; walk/run adaptive with isRunning). Jump works, INCLUDING after
being stunned (console: "[MORPHS] Post-stun de <player>: JumpPower
restaurado a 60."). Console shows "[DanteAnimator] Driver de locomocion
FALLBACK activo..." at startup but it does NOT mount for Dante (defers).
If walk/run still look wrong while sprinting, check PlayerGui.stats
isRunning/canRun (official TD signals the S34 Animate reads).

### 35.8 ADDENDUM v4 — las pistas del usuario cierran el diagnostico: cuna fisica, no deteccion

Pistas: en los fallos Dante no anima el salto ni sube NI 0.1 cm, pero la
camara si hace su movimiento de salto. Que significan (verificado):

- "Camara de OM.client.luau" tiene CERO logica de salto (no escucha
  JumpRequest ni estados): sigue partes del personaje. Su movimiento en
  el salto = sigue una parte animada del PROXY (cuerpo invisible cuyo
  Animate estandar SI reproduce el salto). El estado Jumping SI se
  dispara → en esos casos NO es el gate FIRMA C (con el gate muerto no
  habria animacion de proxy ni movimiento de camara).
- danteAnimator.server.luau entra en "jump" SOLO si velY > umbral
  (AssemblyLinearVelocity.Y). El rig visible no anima porque el cuerpo
  nunca sube. La ausencia de animacion es SINTOMA de la fisica.
- JumpPower SI se aplica al morph (morphs ~1079: UseJumpPower=true,
  JumpPower 75 OM / 60, JumpHeight 10/8.5). Pero stunning.luau deja
  JumpPower=0 en el servidor al soltar stuns (morphs ~650 lo documenta)
  y el TD pone friccion 2.0 (peso 100) a toda parte con "leg" en el
  nombre (morphs ~1060) — incluyendo las piernas del rig de Dante.
- Escritores de CanCollide=true sobre personajes (auditados): agarres
  del EXE (thiefAbilities ~603 y ~1750: hijos directos, HRP/Torso/Head
  R6; ademas Massless=false), sonic ~448 (hrp/torso/collision/head),
  silver ~111 (hrp/torso/torsos R15), GrabServer (JumpPower 0/50). NINGUNO
  toca los pies R15 del rig directamente — los pies se re-activan por
  los blips de estado del propio humanoid del rig (p.ej. GettingUp al
  reparentar/aterrizar: el motor de Roblox enciende colision de limbs
  en estados ragdoll-ish y Physics NO la limpia). El revert instantaneo
  v3 (GetPropertyChangedSignal("CanCollide") por parte) cierra TODAS las
  vias.

**Fix v4**: guardian restaura JumpPower<=0 si stats.jumpPower>0 sin hold
legitimo (cubre "no tuviera jump power y a la vez si") + sonda velY en
DanteJumpDiag (al pedir el salto y 150ms despues: aplicada-y-comida vs
nunca-aplicada). Con el fix aplicado, la sonda debe dar sube?=true.
