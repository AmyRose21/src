# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub)

> PURPOSE: Security cache so any future chat/session instantly knows where
> everything lives and what it does. MUST be updated on every work session
> (Golden Rule 5). ALWAYS include this file in the delivery zip.
> Last updated: 2026-12-22 (Session 8 — PursuitCore dump analysis + new §9)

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
