# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2026-12-23 (Session 11)

---

## GOLDEN RULES (from user, 2026-11-30 — NEVER violate)

1. **Always fetch the repo on every query**, no matter what, to keep the
   internal map fresh. Never work from memory of a previous session's clone.
2. **The delivery zip contains ONLY modified/created files** — never intact
   files. (Cache + learning files are ALWAYS included as an exception: they
   are "created" every session.)
3. **Only re-analyze files that were really edited recently** (user side) or,
   in some cases, only the files I previously modified before pulling.
   Do not waste effort re-reading untouched code.
4. **Investigate completely and keep a registry file** of the work done so
   future chats know what each thing does.
5. **Maintain CACHE.md** (repo knowledge cache, in English) at all times —
   it is the security net both for new chats and to never lose context.
   Update it obligatorily every session. Keep it in `docs/`.
5b. **Write everything learned into LEARNING.md** — successes AND errors, as
   a memory/learning mode, always improving.
6. **Verify 100%**: test and test again until fully sure the code works.
   Be extremely careful with files I modified: check they open without errors
   and don't break at runtime. Always self-check modified files.

## SESSION LOG

### Session 1 (2026-11-29) — DiagnosticoEscudo removal
- Removed `StarterGui/client/DiagnosticoEscudo.client.luau` (339 lines,
  self-contained shield wiring diagnostic). Local commit `1ddc836`, patch
  delivered as `download/remover-diagnostico-escudo.patch`.
- **NOT to touch**: HitboxDebugger (different tool), SoulLog (different).
- **Status**: STILL NOT APPLIED by user (verified again in Session 3).

### Session 2 (2026-11-30) — Hitbox audit + golden rules established
- User set the golden rules (fetch always, zip only changed files, cache +
  learning memory, verify 100%).
- Full hitbox audit delivered (7 findings — see CACHE.md §4). Created
  docs/CACHE.md + docs/LEARNING.md, delivered in
  `download/session2-cache-learning.zip`.
- No game code modified.

### Session 3 (2026-11-30) — "Find the Chaos Emeralds section"
- User asked to locate the emeralds system. Fresh fetch confirmed user has
  applied NOTHING yet (DiagnosticoEscudo still on GitHub; my docs not
  uploaded — so CACHE/LEARNING live only in the zips; regenerate each
  session from the latest zip + new findings).
- Deep-dive of `Server/game/mapMechanics/ChaosEmeralds.server.luau` (full
  1261 lines read) + `Server/EmeraldPulseEffect.server.luau`.
- Delivered: system map (spawn → client touch → server validation → orbit
  clone → super form at 7 → emeralds thrown back on end) + 8 findings
  (CACHE.md §7). Headliners: E1 exploit (remote accepts ANY model → destroys
  it + inflates counter), E2 counter not reset between rounds, E3 client
  detection code absent from repo, plus config: system currently DORMANT
  (ENABLE_ROOM_MECHANIC=false → emeralds never spawn).
- No game code modified (analysis only; user decides fixes).

### Sessions 4-7 (2026-11-30) — Emerald V4→V6 fix cycle + test harness
- (Recorded previously in docs/LEARNING.md on GitHub, summarized here after
  the fresh clone; full detail lives in the repo's docs/LEARNING.md.)
- V5/V6 emerald fixes WERE applied by user (commits "ewe"/"j"/"ok"): turbo
  spawn, PrimaryPart auto-assign, hardened spawner with pcall+failure cap,
  missing-asset discard, 1-word bug fixed (`emerald` → `emeraldClone`).
- docs/CACHE.md + docs/LEARNING.md now EXIST on GitHub (user uploaded them),
  plus APLICAR_V4/V5/V6 guides. DiagnosticoEscudo removed. Old *.bak
  backups and docs/testing/ deleted by user in later commits.

### Session 8 (2026-12-22) — PursuitCore decompiled dump analysis
- **CRITICAL CONTEXT from user (never forget)**: `nucleo.rar` (and the
  separate `StarterGui.rar`, a subset of the same dump) = **decompiled
  PursuitCore**, ANOTHER game (OC asymmetric TD, "Terminators vs Users"),
  which the user is porting DATA from into their own game. The GitHub repo
  (AmyRose21/src) = the user's OWN game (Sonic.EXE The Disaster / TD). Do
  NOT mix them; they share zero filenames/code.
- Dump facts: extracted with UniversalSynSaveInstance ("Join to Copy
  Games", lua.expert decompiler). 485 .luau + 122 .json, ~75,5k lines.
  31 server scripts are placeholder stubs ("[FilteringEnabled] Server
  Scripts are IMPOSSIBLE to save") — ALL server validation/round/economy
  logic is MISSING from the dump. Analysis is client-side only.
- PursuitCore architecture (very different from our repo): remotes =
  {Controller, MakeHitbox, DealDamage, LocalVisual, LocalHitbox, Hitmarker,
  ActivateLMS, ChangeCam, EscapeOpen, ChooseCharacter, VoiceCommand,
  Hitstop, DisplayAward, OutdatedFlag, DreamerEffectDisplay}; state =
  GameData.State ("Intermission"/"User Select"/"Game"); NO CollectionService
  tags — everything via `Character.Stats.*` values + `GameData.*` values.
- Combat model: client calls `MakeHitbox:InvokeServer(size, offset, range)`
  → gets hitbox → fires `DealDamage:FireServer(hitbox, dmg)`. Client
  authoritative on DAMAGE VALUE (exploitable — server scripts lost so cannot
  verify the validation that existed).
- 13 Users / 7 Terminators / 7 zombie models; special rounds: Normal
  (7v1), The Disaster (7v1 restricted), IWBTU (1v7 inverted), Super
  BLOCKBOY World, Versus (6v2). Objective loop = "fuel generators" (FuelModule
  Carry/Drop, MaxObjectiveCount 7, per-player +1).
- Full character stat table extracted from CharacterDescriptions.luau
  (health/walkspeed/runspeed/moves/cooldowns) — delivered in the report
  (this is the transferable data for the port).
- Research on PursuitCore controversy/complaints delegated to web-search
  subagent this session; results went into the Session 8 report (docx).

## TECHNICAL KNOWLEDGE ACQUIRED

- Repo is a **Rojo-style Luau source** for a Sonic.EXE survival game, but
  `GuardiaSoulHub.project.json` maps only a subset; top-level
  `Server/*.server.luau` effect scripts have no visible mapping — user has
  another sync setup in Studio.
- REAL hitbox system ≠ `Server/Main/Hitbox.luau` (11-line raycast wrapper).
  Real: hitReg.server.luau (melee M1) + per-ability `.Touched` handlers +
  spatial queries + hazard polling.
- State machine = CollectionService tags + displayPlayers folders +
  attributes (EpitaphActive, IsAmyPrime, IsSuperForm, Collected...).
- `[FIX ...]` comment blocks document each patch's intent — keep convention.
- `meta.json` `"Disabled": true` neutralizes debug scripts (HitboxDebugger).
- Emerald system details: EMERALD_NAMES order, SUPER_LMS_MUSIC per char,
  OrbitCenter + Motor6D + Weld orbit rig (radius 4.5, Heartbeat bobbing),
  collect = destroy real + clone visual from ServerStorage assets,
  `_G.globalEmeraldsCollected` pooled server-wide, super freeze → anim
  markers ("No music", "Super") → recolor part-name lists → FX trio
  (SuperGlow/SuperSparkles/SuperLight) → WalkSpeed 36.
- Characters without custom super visuals (music only): amy, fiona, sally*,
  eggman. Whisper/tangle borrow silver visuals (marker path only — E5 bug).

## MISTAKES / ERRORS TO AVOID (accumulated)

- Don't run broad ripgrep over the repo root without excluding binary
  archives (zip/rar) — 120s timeout hang (Session 2).
- Don't confuse the three "diagnostic" systems: DiagnosticoEscudo (shield,
  removal pending), HitboxDebugger (hitboxes, disabled), SoulLog (logging).
- Don't rely on GitHub API from sandbox (rate limit) — clone instead.
- A fresh clone WIPES previous session's docs/ folder in the sandbox —
  always regenerate CACHE.md/LEARNING.md from context + latest zip contents
  before delivering (remembered this in Session 3).
- When reading huge files, Read tool saves them to a persisted-output .txt —
  read that file in chunks with offset/limit instead of re-reading original.
- `emeraldCollected` has NO client-side firer in the repo — don't assume the
  repo is complete; assets in Studio may carry their own scripts (E3).
- Never suggest pushing with credentials; always provide patch or
  GitHub-UI instructions.

## PENDING / NEXT POSSIBLE TASKS

- [x] Verify DiagnosticoEscudo actually removed on GitHub (Session 1 carry)
      — DONE Session 8: file gone from repo (commits "ewe"/"j").
- [ ] Emerald fixes E1-E6: V5/V6 applied by user (see docs/CACHE.md §7
      update); E1 remote validation + E2 counter reset reportedly included
      in the applied versions — do a diff pass next session if user asks.
- [ ] Ask user whether pooled server-wide emerald counter (E8) is intended.
- [ ] Hitbox fixes from Session 2 still on the table (debugger FireServer,
      LOS check, Server/Main cleanup, Bomb.luau .connect).
- [ ] Keep CACHE.md §5 updated with every applied/unapplied change.
- [ ] PursuitCore port (Session 8): user wants to transfer character data
      (stats/moves/cooldowns from CharacterDescriptions.luau) into their
      Sonic.EXE TD. Next possible step: design the conversion table
      PursuitCore→TD (e.g. Dante→survivor kit, Blankstare→EXE killer kit)
      and adapt the fuel-generator objective loop to TD rounds.
- [ ] PursuitCore dump kept at `/home/z/my-project/upload/nucleo.rar` +
      extracted at `/home/z/my-project/work/nucleo/` (sandbox may recycle;
      re-extract from upload/ if missing).


### Session 11 (2026-12-23) — PursuitCore standard + Dante shipped
- User request: (1) an standard so the anti-R15 detector ignores PursuitCore
  characters (Dante first), (2) Dante selectable in the carousel, (3) his
  FacialExpressions system (they provided the 4-face table). Built on top of
  the accepted Session 9/10 bridge design; the 5 Session-10 modules were
  REWRITTEN from scratch (they were never uploaded — no pursuitBridge on
  GitHub; download/ was recycled with only README.md left).
- Architecture locked (see CACHE §10.3): graft-not-replace (client captures
  first character instance everywhere — replacement breaks all closures);
  avatar=invisible physics proxy, nested rig=visible body welded to HRP;
  RigConverter bypass via pursuitStandard.prepareProxy; Dante's moves come
  from the copied InputControl (NO TD ability buttons; abilities/init v58
  hang for pursuit chars is ACCEPTED by design).
- Deep-dive findings now in CACHE §10.4: this session's nucleo.rar is a
  different subset (InputControl+Terminators only); original
  FacialExpressionsModule semantics decoded; "Downs" = REMAINING downs (not
  a used-counter) — critical for face reverts; CharModule.SetChar fully
  mapped; InputControl needs a 1-line patch (PursuitTeam attr) + a
  ServerRemote RemoteEvent created manually.

## NEW MISTAKES / TOOLS LESSONS (Session 11)
- TWO SEPARATE tool quirks, disentangled after a false-alarm corruption scare:
  (1) REAL: the Edit/MultiEdit tool EXPANDS TABS to 8 spaces across the WHOLE
  file when the target is tab-indented (diff showed 1592 lines for a 66-line
  change). FIX: `git checkout --` the file and re-apply edits with a Python
  script using \t strings; `git diff -w` shows the real change instantly.
  (2) FALSE ALARM: the Bash tool's OUTPUT DISPLAY eats `[<letter>` sequences
  (ANSI-escape-like), so `seen[model]` DISPLAYS as `seenodel]` and a second
  rg that prints nothing made me misread which command produced a count.
  The FILE was never corrupted — proved by file-based Python assertions
  (strip_code + `in` checks). RULE: never trust displayed output for
  bracket-sensitive verification; assert from Python reading the file.
- MultiEdit claimed atomic ("none applied") but edits BEFORE the failing
  one WERE applied in practice — after a failed MultiEdit, verify the file
  state per edit before retrying (my retry failed on an already-applied
  old_str).
- FindFirstChild IS case-sensitive (that's why the case-insensitive fallback
  for ServerStorage.characters models exists in morphs).
- cat >> heredoc appends cleanly (hitReg +103 = exactly the appended block,
  no rewrite). Prefer append/Python for tab-sensitive files.
- Scripts CANNOT set .Source at runtime — runtime-created ModuleScripts are
  impossible; ship stubs as real files (Server/ProfileFolder/DataManager).

## PENDING / NEXT POSSIBLE TASKS (updated Session 11)
- [ ] User must upload the zip (or apply manually) — then verify on the next
      fetch that Server/game/misc/pursuitBridge exists on GitHub.
- [ ] Acceptance tests in GUIA_SESION11 §5 (7 tests) — user runs in Studio.
- [ ] If user re-uploads the old full dump (with Users movesets), refine
      Wingbeat/QuickSwing kinematics to 1:1 (current: MakeHitbox(3,6,6 @
      (0,0,-1), range 10) + DealDamage 20 as documented reconstructions).
- [ ] Fill animations.dante with real IDs + dummy for selection screen if
      the user wants the proxy/dummy animated (GUIA §4).
- [ ] Dante LMS "Double all stun times" NOT yet wired to an LMS hook (no TD
      LMS trigger found; movesets own their stun visuals) — implement when
      the user asks or when a TD LMS signal is identified.
- [ ] Future characters: one entry in pursuitStandard.REGISTRY + morphs
      characterNames + dataStorage (names/survivors/characters/abilityIcons/
      characterInfo) + ServerStorage model — that is the whole standard.

## SESSION 35 (2026-12-27) — Dante's two attacks adapted + the cooldown ticker lesson

- **THE BIG FIND: values without decay = dead abilities.** S19 provisioned
  Stats.Cooldowns/IFrames as values, but the original game's 1 Hz server
  drain loop was lost with the dump and nobody re-built it. Any future port
  of a moveset that writes a stat EXPECTING it to decay must ship the decay
  loop in the same session, or the ability silently works exactly once.
  Symptom signature: "the ability fires, the cooldown number appears and
  never counts down".
- **Adaptation discipline (worked well): keep the moveset's control flow,
  values, timings and even upvalue names 1:1; replace ONLY data paths that
  physically cannot exist in TD** (Teams.Users player count -> survivor-tag
  count; workspace.Players.Zombies parent check -> exe/minion tag check).
  Both replaced checks carry the ORIGINAL semantics (solo => doubled stun;
  enemy-side victim => halved cooldown) — fidelity is in behavior, not in API.
- **Testing Luau outside Roblox**: luaparser (pip) chokes on Luau types with
  a useless "syntax errors: None" message; lupa's Lua 5.5 `load()` + a
  desugar pass (strip `: T` params/returns incl. `Instance?`/tuples/tables,
  `:: casts`, `+=/-=/=/=` on any lvalue, `continue`, `--!` directives) gives
  REAL syntax validation of the exact shipped bytes. Persisted as
  scripts/s35_syntax.py.
- **Runtime sim discipline**: mocks must model the EXACT call convention
  (dot vs colon: `damagemodule.Stun(...)` is a DOT call — no self), signal
  objects must be tables with `.Connect` (not methods), Vector3 mocks need
  `__add` (Position + Velocity in Wingbeat), and any tight loop driven by a
  no-op task.wait must be bounded (counter that flips the exit condition) or
  the sim hangs forever (one 120 s timeout taught this).
- **Mock bugs ≠ code bugs**: 3 of 4 'failures' during the sim were mock
  artifacts (missing .Parent on Character, missing shriek field, missing
  GetPlayerFromCharacter). Before diagnosing a moveset, prove the mock with
  an untouched control file (The Kit Pistol ran through the same harness).
- Repo hygiene note: root CACHE.md is the LIVE cache (through S31b); docs/
  CACHE.md is a stale S25 duplicate the user once uploaded — keep appending
  to root, ship docs/ in zips as convention demands.

## SESSION 36 (2026-12-27) — dead-on-frame-1 scripts and the listener nobody wrote

- **A LocalScript cloned into the Backpack during the morph races the
  replication of everything it reads.** Direct indexes (`PlayerGui.GameGUI`,
  `Character.Stats`) die with "not a valid member"/nil-index on frame 1 and
  kill the WHOLE script silently — the user just sees "no buttons". Any
  copied-from-elsewhere client script needs WaitForChild on every
  server-provisioned dependency it touches in its first lines, and the
  `task.wait(1)` must come BEFORE the reads, not after.
- **The InputControl contract is TWO-SIDED.** We had bridged what it READS
  (GameGUI/LobbyGUI/Stats) for 20 sessions but never what it EMITS: the
  ServerRemote FireServer(v1) that carries the moveset to the server. A
  bridge is not done until every remote the copied system fires has a
  listener that does the original's server-side half.
- **RemoteEvent payloads are COPIES.** moveset tables arrive serialized —
  never `require` them; resolve the original instance (by Stats.Name) and
  require that. And never trust the payload's shape: re-validate owner,
  adapter, alive, folder existence before running Function(player).
- **Rescue systems tuned for a BROKEN baseline become interference when the
  baseline heals.** The S23 jump rescue was calibrated when native jump was
  dead (FIRMA C); after S25/S26 healed it, the rescue firing on the same
  frame as input became a double-impulse stutter. Fix pattern: give the
  NATIVE path a grace window (0.25 s) before any synthetic intervention —
  rescues must be conditional on the native path having FAILED, not on the
  user having asked.
- **Mock discipline again**: 3 of 8 sim "failures" were mock artifacts
  (handler fallthrough, stub IsA, non-owner player2 lacking mock fields).
  The one real bug the sim caught was the fallthrough — worth it.

## SESSION 37 (2026-12-27) — folder-shaped modules and gates tuned for one character

- **Movesets come in two shapes**: plain ModuleScripts ("Quick Swing") and
  FOLDERS with init.luau inside ("Wingbeat" — the game's own Dante/init.luau
  requires children). Any resolver that checks `IsA("ModuleScript")` alone
  silently drops every folder-shaped moveset. Resolve: Folder → find `init`
  inside → require that; and WARN on the leftover path instead of returning
  in silence — a silent return reads to the user as "not wired".
- **A grace period tuned for a healthy native path is a pure delay for a
  FIRMA C character** whose native path never fires. 0.25 s was imperceptible
  in theory and very perceptible in practice. 6 frames (0.10 s) still covers
  healthy liftoff (1-2 frames) — tune grace to the SHORTEST time that still
  lets the healthy path prove itself.
- **Gates must exempt the systems that don't depend on them.** The
  Jumping-state gate protects TD natives (their jump needs the state); the
  rescue doesn't need the state at all (velY write + Freefall). Exempting
  pursuit+live-attempt keeps the gate's purpose (block TD cooldown bypass)
  while unblocking the rescue. Scope every exemption to its exact condition
  (pursuit AND attempt), never a blanket tag bypass.

## SESSION 37b (2026-12-27) — when the host game's own hooks meet the graft

- **A graft's abilities get re-routed by whatever global hooks the host
  exposes.** The TD's HUD calls `_G.CastCustomLoadoutSpell(spellName)` for
  ANY button the user adds — including buttons for OUR movesets. The user
  wired Dante buttons into the host HUD (a natural thing to do), and the
  host's spell router dutifully tried to cast "quickSwing" as a thief spell.
  Fix at the ROUTER (intercept pursuit move names, run the moveset + echo
  via ServerRemote), not at the buttons — the user's HUD edit was correct.
- **A preview clone must be sanitized for its purpose.** Cloning a full rig
  for a display-only dummy inherits LocalScripts (they START under
  ReplicatedStorage on every client), Sounds, and RemoteEvents — all running
  in the lobby forever. Strip to the visual layer (BaseParts/Decals/
  textures), anchor only the HRP so tweens can pose it. Keep BOTH bridge
  editions in sync: we once fixed script-stripping in only the single-file
  edition and the folder edition (the one in actual use) shipped the bug.
- **When the user reports FPS drops, separate OUR per-frame cost from the
  asset's render weight.** Audit loops first (we found none of ours per
  frame), then sanitize the clones we create, and only then point at the
  rig's own meshes/textures — which live in Studio, outside git.

## SESSION 38 (2026-12-27) — retiring the bridge: port to the host's own engine

- **The user's breaking point was legitimate.** After 37 sessions the bridge
  still produced new failure classes (HUD routing, dummy lag, spellThief
  confusion). When the host has a perfectly good native engine, porting the
  CHARACTER beats maintaining the ORGAN — the debug surface shrinks from
  "every assumption between two games" to "one character in one engine".
- **Port by READING the host's reference implementation first.** knuckles
  (server abilities/init + abilities/knuckles.luau + abilityBasics/knuckles/
  punch.luau) taught the whole shape in one pass: server module with
  cooldown/stunning/soundEffects, abilityHandlers entry, per-move client
  submodule exposing v0.<move>, cooldowns via checkForCooldowns +
  secureLocalCooldowns. Copy the shape, swap the semantics.
- **The host engine demands its OWN file layout**: the input dispatcher does
  `require(abilityBasics[class][moveName])` — a move that is not its own
  ModuleScript child is invisible to the engine. One file per move, not one
  file per character.
- **An R15 character inside an R6 host needs THREE exceptions**: the torso-R6
  gate (mount before returning), the RigConverter (never stabilize the R15;
  prepare the proxy instead), and a locomotion driver (nested rig Humanoid is
  Physics — its Animate never fires; without a sampler-driven animator the
  character glides in T-pose).
- **A stash mid-turn can silently drop a working edit.** The user's HUD
  buttons branch vanished from the working copy between fetches; the final
  check caught it because the test asserts the actual file content, not my
  memory of writing it. Always re-run the full suite after git operations.

## SESSION 38b (2026-12-27) — when your own advice kills a parallel design

- **Advice must match the design that ships.** My S38 FASE-3 suggestion
  (`PURSUITCORE_NAMES = { }`) assumed Dante would become a pure TD dummy,
  but the parallel S38 session kept the rig-inside-avatar morph and gated its
  NEW resolution block on that same table — the empty table made their block
  dead code and Dante entered the dummy path: real body hidden, BaseParts
  never moved, invisible model. Before advising a config change, check which
  code path consumes it in the commit being built. (Symptom was misread as
  "the rig deletes the body" — actually hidePlayerParts hid it and the rig
  just never replaced it.)
- **"Parented" is not "mounted".** Deleting a system that did pivot+weld+
  puppet-state (pursuitCharacter.attach) leaves callers that parent a raw
  clone. A rig without PivotTo+weld floats at template position while the
  proxy hides the real body. Port the attach's essential glue or the morph
  looks broken even when routed correctly.
- **Mount on signals, not post-spawn windows.** A driver that polls for 6
  seconds after CharacterAdded misses lobby-time morphs (selection happens
  minutes later). CollectionService:GetInstanceAddedSignal(tag) fires when
  the morph actually happens; keep an initial GetTagged sweep and idempotent
  attach.
- **Stale startup warnings are user-facing bugs.** After deleting a system,
  remove its "X NO podrá elegirse" boot-time warns or the user panics every
  session even though everything works.
- **Test tooling that asserts structure catches surgical-patch mistakes**:
  the anchor-asserted removal script refused to write when the replacement
  range accidentally included PURSUITCORE_NAMES — the assertion turned a
  silent breakage into a loud no-op.

## SESSION 38c (2026-12-27) — the old system's safety nets WERE the feature

- **Animation ownership follows the client.** A player character's rig must
  be animated from the OWNING client (LocalScript inside the character);
  server-loaded tracks don't govern that rig's screen. The S29-31 v1
  server-driver mistake was re-made by S38's danteAnimator, and S38b
  amplified it by disabling the working S33/34 client Animate. When
  reviving an architecture, find the LAST working driver (git history of
  the deleted files), not the first design.
- **Deleted safety nets resurface as "new" bugs.** ApplyStun zeroes
  WalkSpeed+JumpPower server-side; removeStunEffects restores neither; the
  client restorer only reacts to attribute CHANGES that never fire; the old
  S21 hook existed precisely for "camina pero no salta". When deleting a
  system, port its compensations (S21 restore, S17 guardian) or inventory
  WHY each line exists before dropping it.
- **Per-character client scripts ride the dummy.** Native TD characters
  graft their dummy's scripts (animator/movement.luau) into the character;
  a rig from ServerStorage carries none. Anything the game does "for every
  character" may actually be "for every dummy" — rigs outside that path
  lose it silently.
- **The Edit tool has no block awareness.** Replacing "end + print" with
  new code silently removed a closing `end`; only the syntax check caught
  it. Always run the parser after structural edits, and prefer anchors
  that include complete statements (end included in both old AND new).

## SESSION 38c v4 — leer los sintomas como un arbol de evidencia

- **Separar niveles de evidencia:** input (JumpRequest) / estado
  (StateChanged, Animate del proxy) / fisica (velY real). La camara
  siguiendo una parte ANIMADA del cuerpo invisible prueba que el estado
  disparo, no que el cuerpo subio. Cada nivel elimina sospechosos
  distintos — en este caso descarto de un tajo la deteccion y dejo solo
  la fisica.
- **Una animacion que no ocurre puede ser sintoma de fisica, no de
  animacion:** danteAnimator dispara "jump" por velY, no por estado.
  Verificar QUE senal alimenta cada animador antes de culpar a la
  animacion.
- **"Como si no tuviera X y a la vez si" = una propiedad mostrada y otra
  usada** (o un escritor que la piso despues): JumpPower en stats vs
  JumpPower real del humanoid tras un stun. El guardian ahora re-asegura
  las dos.
