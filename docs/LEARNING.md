# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2026-12-24 (Session 22)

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

### Session 12 (2026-12-23) — Dante selection ghost: structure mismatch
- User reported DANTE "selects but nothing happens". Asked for their Studio
  tree: they built Folder "Dante"{FacialExpressions} + Model "Dante"(rig) as
  SIBLINGS — a reasonable reading of the guide, but NOT the container layout
  the code expected. The case-insensitive resolver picked the Folder (first in
  creation order) -> morph tagged+hid the avatar with NO rig inside -> ghost.
  LESSON: never assume the user's Studio matches the documented layout. Make
  every resolver accept ALL reasonable layouts (resolver function, not a
  lookup), and give VISIBLE feedback on failure (selectionError child).
- Discovered the TD client's NATIVE selectionError recovery: buttons reappear
  if the character gains a child named "selectionError". All server rejection
  paths were silent `return`s (stuck screen). Our pursuit failures now use it.
- Per-character client tables are CRASH VECTORS when adding a character: the
  v67 heights table in selection/init.luau is used UNGUARDED for survivors
  (Vector3.new(0, v67[char], 0) -> error). lilac was missing too (pre-existing
  bug, fixed as a bonus). LESSON: when porting a character, grep EVERY client
  table that contains the newest existing character (sallyspect/lilac) —
  that's the complete checklist of places a new name must appear.
- The selection stage dummy contract: "<tag> dummy" in
  ReplicatedStorage.dummies.selection with HumanoidRootPart + "controller"
  (AnimationController). Server-side si-falta provisioning + 30s retry loop
  (init.server requires modules concurrently BEFORE morphs moves
  workspace.characters -> ServerStorage).
- TOOLING BUG (mine): my patcher's "already applied" skip check requires the
  OLD marker to be gone — but banner-insertions (insert BEFORE a still-present
  comment) leave the marker in place, so re-runs inserted resolveParts THREE
  times. Caught it by counting `^function standard\.` after patching. FIX:
  dedupe script + ALWAYS count function definitions / key markers after
  multi-run patching. Luau would even accept it silently (last definition
  wins) — the structure validator can NOT catch semantic duplication.
- Python patcher style: build strings with an L(*parts) join helper; NEVER
  chain `T + "..."` across physical lines (implicit concat only merges
  adjacent LITERALS) and never mix Lua's `..` into Python expressions.
- GetChildren order = creation order; duplicate names resolve to first
  created. The rig Model was created AFTER the Folder -> always lost. Never
  trust name-only resolution when a user can create same-named siblings.

## PENDING / NEXT POSSIBLE TASKS (updated Session 12)
- [ ] User applies Session-12 zip; verify on next fetch / user feedback that
      selecting DANTE morphs correctly (acceptance tests GUIA_SESION12 §5).
- [ ] If user's Dante rig still not found: check WHERE the Folder+Model live
      (must be inside the characters folder — workspace.characters in Studio
      OR ServerStorage.characters after runtime move) and the exact names.
- [ ] Dante selection dummy is STATIC (animations.dante = 0 placeholders) —
      fill real IDs from the user's PursuitCore copy if they want it animated.
- [ ] Dante LMS "Double all stun times" still unwired (no TD LMS signal).
- [ ] Future pursuit characters: REGISTRY entry + PURSUITCORE_NAMES in
      morphs + characterNames + client tables checklist (see LEARNING S12:
      grep-for-newest-character method) — resolveParts handles the rest.

### Session 13 (2026-12-23) — silent pcall + manual-install fragility
- User's console showed the S12 warning on EVERY Dante attempt. Reading
  console evidence like a stack trace: per-attempt warnings PROVE the remote
  handler connected (script fully initialized) -> the bridge folder and the
  4 required children EXISTED in Studio, but one require threw/returned nil
  inside the S12 pcall, which swallowed the error with zero console output.
  LESSON: a silent pcall around require turns any partial install into an
  invisible failure. Always log the pcall error AND validate the returned
  table's SHAPE (a nil .standard is as fatal as a throw but passes "ok").
- User pushed S11+S12 zips to GitHub (commits 9f2bbb6, e9b5d4b) one minute
  AFTER the failing test — repo files byte-identical to our deliveries.
  LESSON: repo state != Studio state for manual-zip users; you cannot
  diagnose their Studio from the repo. Design for "the install is broken in
  an unknown way" and make the code say WHICH way.
- For manual-Studio-application users, a 7-file module FOLDER is 7 failure
  points (empty paste, Script vs ModuleScript, capitalization, wrong
  parent). LESSON: ship optional SINGLE-FILE editions of multi-module
  systems (IIFE per module + a Registry table replacing sibling lookups;
  merge with a Python script that asserts the surgical replacements hit
  exactly once and forbids script.Parent/WaitForChild in stripped code).
- Dual-path loaders (ModuleScript OR legacy folder) let the install migrate
  without breaking; prefer the new format, print when both exist.
- WaitForChild WITHOUT timeout on USER-created instances is an infinite-yield
  landmine (S12 pursuitHost:448). Now defused by validating before requiring,
  but the rule stands: never WaitForChild something the user was supposed to
  create by hand — FindFirstChild + a precise Spanish warn instead.
- FindFirstChild/WaitForChild ARE case-sensitive (confirmed DevForum; S11
  note stands). Do explicit `string.lower` GetChildren scans when matching
  user-created names (both S13 loaders do).
- require() is CACHED per ModuleScript by Roblox: morphs and RigConverter
  can both require the single-file bridge; its body (host.init(), dummy
  provisioning task) runs exactly once, first requirer wins.
- Bridge module files (folder edition) are 8-SPACE indented; game files
  (morphs, RigConverter) are TAB indented. Always `cat -A` before writing
  old_str for edits — and never paste cat -A's trailing `$` into Edit.

## PENDING / NEXT POSSIBLE TASKS (updated Session 13)
- [ ] User installs the S13 single-file edition (GUIA_SESION13 §3) — server
      console MUST print BOTH "pursuitBridge cargado (ModuleScript unico,
      Sesion 13)" AND "[RigStabilizer]: Estándar PursuitCore detectado".
      If a [PursuitCore] warn appears instead, it now names the exact defect
      — fix per GUIA_SESION13 §5 table.
- [ ] After Dante works: animate the selection dummy (real animation IDs),
      wire Dante LMS, then next character port (Mikaela/Nyan) per standard.
- [ ] If the user later syncs Studio with Rojo from the repo: repo currently
      has the FOLDER edition; adding pursuitBridge.luau too is fine for Rojo
      (both become siblings; loader prefers the ModuleScript) — but keep only
      ONE edition in the repo to avoid confusion if they ask.

---

## NEW LESSONS (Session 14 — 2026-12-23)

- **Diagnose AT the moment of failure, where the user is looking.** "Check
  the startup logs" is not a diagnosis: startup messages drown among
  hundreds of lines (user: "el error exacto no me sale"). The Session 14
  answer: re-scan + re-require LIVE when the failure happens, and echo the
  captured startup reason there.
- **tostring(table) is a useless error message** ("table: 0x..."). Name the
  missing key / failed branch instead (bridgeWhy).
- **Store load state in variables at startup** (pursuitBridgeReason/Fix) and
  reuse them everywhere (RESUMEN line, live diagnosis, selectionError.Value).
  One source of truth; every consumer stays consistent.
- **Roblox require() re-runs a module that errored** (results are cached only
  on success) — safe to re-require inside a live diagnostic.
- **#ModuleScript.Source on the server**: readable in Studio, blocked in live
  games — always probe inside pcall and phrase a "0 chars" result carefully
  (empty paste vs. published-game restriction).
- **Self-check discipline**: a count assertion must match reality (a phrase
  repeated in header comments broke an "== 1" check); print check reports to
  stderr so failures stay visible through tooling; restore from the repo
  mirror before re-patching (never re-run a patch on a patched file).
- **Console archaeology works**: match the user's screenshot text to exact
  code lines to identify which build is running ("no se selecciono ... Mira
  el mensaje" only exists in the S13 morphs => S13 was applied in Studio).

---

## NEW LESSONS (Session 15 — 2026-12-23) — THE BIG ONE

- **THE ROOT CAUSE OF THE WHOLE DANTE SAGA WAS A SYNTAX ERROR IN MY OWN
  CODE.** "Ambiguous syntax" statements (a statement starting with '(' right
  after one ending in a variable) — illegal in Luau since forever, yet they
  passed: (a) my state-machine "validator" cannot see grammar errors, only
  bracket balance; (b) Roblox pcall-wrapped require hides the detail behind
  "Requested module experienced an error while loading". Result: three
  sessions of "install state" theories while the file simply never compiled.
  Rule from now on, NO EXCEPTIONS: every .luau delivery is compile-checked
  with the official compiler at tools/luau/luau-compile (network path to
  fetch it: github.com/luau-lang/luau/releases/latest redirect gives tag;
  asset = releases/download/<tag>/luau-ubuntu.zip). luau_validator.py stays
  as a smoke test only.
- **A real runtime test is possible outside Roblox**: luau CLI + a stub
  environment (metatable objects whose any index/call return stubs) +
  the module body concatenated into one chunk (CLI `require` isolates
  globals per module — same as Roblox — so prepend stubs in the SAME chunk
  instead). This catches load-time runtime errors AND verifies the returned
  API shape. Kept at scripts/rt15/.
- **Sweep the WHOLE repo with the compiler, not just the file in question**
  — 2 pre-existing syntax errors were sitting in the user's repo
  (movementGuard 'ñ' identifier; springHandler extra 'end'), silently
  killing those scripts in Roblox too. Report them; fix only on request.
- **"It worked in the folder edition" was never true** — the same 2 errors
  existed in the S10 folder modules (pursuitCharacter 169, pursuitHost 402).
  Every "bridge not installed" diagnosis since Session 10 was a false
  negative caused by the generic require error. When a loader reports
  "missing", first make sure it is not "present but broken".

---

## NEW LESSONS (Session 16 — 2026-12-23)

- **Two Humanoids welded together fight for control of the assembly.** A
  nested visual rig must be a PUPPET: Physics state + WalkSpeed 0 +
  AutoRotate false + Anchored=false + Massless on its parts. One active
  Humanoid per assembly (the physics proxy); the visible rig just follows.
- **Know how the host game RESETS players before disabling any death state.**
  TD resets by KILLING (rounds.luau:223/:502 set Health=0 and rely on
  Died -> auto-respawn); it does not LoadCharacter there. Disabling Dead on
  the proxy + mirror-restoring Health = "player can never reset" (S16 #3).
  When bridging games, map the host's reset/death paths BEFORE hardening.
- **A foreign write to <= 0 is KILL INTENT, not damage.** Re-injecting it as
  a damage request or restoring the mirror cancels the host's kill. Rule:
  newHealth <= 0 -> zero the source-of-truth value, stop mirroring, return.
- **`return` must be the LAST statement of its block in Luau** — a patch
  generator bug put statements after a mid-block `return` and the compiler
  error pointed elsewhere ("Expected identifier, got 'local'"). When a
  generated block fails to compile, PRINT THE PATCHED REGION and check the
  end/nesting order by eye before blaming the anchors.
- **Generated-code end-count discipline**: for every inserted if-block,
  count opens vs closes IN THE LIST (3 ifs = 3 ends, closes in reverse
  order, actions INSIDE before the closing end). One extra/missing `end`
  produces errors dozens of lines away from the real spot.
- **Answer "why" questions with the full chain, not a guess**: P4 turned out
  to be the game's own Game Over rule (kill test zeroes display health ->
  downed marks exe dead -> match loop "not hasExe -> endRound" resets all).
  No humanoid is ever killed by the kill test. Explain; offer the design
  change; don't silently change game rules.

## NEW LESSONS (Session 17 — 2026-12-23)

- **One synchronous infinite WaitForChild in a callback chain kills everything
  downstream silently.** playerSounds L28 (leg1) hung the morphed-callback
  thread, so `movement.setMovementAttributes` (THE WalkSpeed/canMove
  controller, animator/init L174) never ran for Dante — he got a one-time
  WalkSpeed at L65 and zero management/protection afterwards. Lesson: when a
  character family has a different rig shape, EVERY WaitForChild on the old
  shape inside shared callbacks is a silent subsystem killer — enumerate them
  by grepping the exact part names, not by waiting for user console reports.
- **Determine WHO can read which freeze signal before placing a guard.** The
  intro freezes via `stats:SetAttribute("canMove", false)` written CLIENT-side:
  the server CANNOT see it (client writes never replicate back). So the
  WalkSpeed floor lives in the client (animator) where canMove is readable,
  and the server guard only handles PlatformStand/Sit/anchors, which the game
  never sets through the intro. Wrong placement = guard fights the intro.
- **Respect the host game's intentional freezes in guards**: TD intentionally
  anchors the proxy HRP (tortura others.luau:1060-1118, RequiemSystem:107,
  KingCrimson:246) and uses tags downed/stunned/knocked/grabbed/ragdolled for
  holds. The movement guard skips all of them (skips everything when HRP is
  Anchored — "the server is controlling this character on purpose").
- **State re-assertion beats one-shot state setting**: S16 set the rig
  humanoid to Physics once; landings/copied scripts can revert it. The
  StateChanged re-forcer keeps the puppet pinned forever at zero cost.
- **Stuck-state cleanup at morph boundaries**: a pursuitcore tag surviving a
  force-select re-morph would make RigConverter prepareProxy a TD rig. Cleanup
  belongs in the morph handler where the NEW identity is known.
- **Test tooling in this sandbox**: `lupa` (2.7) is installed — REAL Lua
  compile via `LuaRuntime.eval('load')(src, name, 't')` works for pure-Lua
  decompiled files; behavior tests with 1:1 transcribed logic + Roblox mocks
  (FindFirstChild/WaitForChild/HasTag/GetDescendants/IsA with class
  hierarchy) catch mock-vs-code bugs. Luau-syntax files (type annotations,
  +=) still need the Python block-balance checker, validated FIRST against
  known-good originals (baseline) to trust it.
- **git diff alignment noise**: an added `end` line in a diff hunk can be
  pure alignment illusion. Verify the real file with line-by-line repr dumps
  before "fixing" a non-bug (S11 lesson, confirmed again).
- **Decompiled code hides critical ordering**: the importance of call order
  (setPlayerSounds at L161 BEFORE movement wiring at L174) was invisible
  until the hang was traced; single-letter vars do not reveal that L174 is
  the movement controller. Document dependency chains in CACHE, not just
  file purposes.

## PENDING / NEXT POSSIBLE TASKS (updated Session 17)
- [ ] User must apply the S17 zip (14 files — both bridge editions included)
      and run the GUIA_SESION17 §4 acceptance test. Verify next fetch that
      the client fixes (playerSounds guards etc.) reached GitHub.
- [ ] If Dante STILL cannot move after S17: collect the console line
      "[PursuitCore] Diagnóstico de movimiento de Dante: ..." + any
      "Guardián de movimiento" / "Piso de velocidad" warns — they pinpoint
      the remaining writer state. LAST UNSEEN SUSPECT: the user's
      ReplicatedStorage.CharacterMovesets.InputControl copy (never present
      in any dump) — ask them to paste init.client.luau if the freeze
      survives; a ControlModule:Disable() in it would explain everything.
- [ ] Root CACHE.md / LEARNING.md (repo root) are STALE Session-11 duplicates
      of docs/ — docs/ is canonical since S12. Suggest deleting the root
      copies (or ignore; they confuse nothing server-side).
- [ ] Dante animations still all-0 placeholders (proxy/dummy unanimated by
      TD side; the visible rig is animated by its copied CharScripts).
- [ ] Carry-over from S11-S16 pending lists: real Dante animation IDs,
      LMS stun-doubling hook, future pursuit characters = one REGISTRY entry
      + morphs list + dataStorage + ServerStorage model.

### Session 18 (2026-12-23) — post-stun WalkSpeed=0 leftover ("keys don't move Dante")
- User's push-evidence (clone's hits push him) was the key that DISPROVED
  the anchored-family causes and pointed to WalkSpeed=0 + the movement.luau
  velocity-forcer pinning him (forcer yields to LinearVelocity pushes =
  knockback still works). LESSON: read symptom physics carefully — "pushable
  but keys dead" = speed 0 or controls off, NEVER "anchored".
- TD's stun restore is CLIENT-side by design (stunning.luau
  removeStunEffects restores only AutoRotate; movement.luau listens to
  stats.isStunned). Any character whose client chain is fragile (pursuit
  grafts!) needs a server-side fallback: tag-removal hook = instant +
  intro-safe (intro uses client-only canMove, never the tag).
- stats (PlayerGui "stats" folder) attributes are CLIENT-readable but only
  server-writable via gui.changePlayerStats; canMove/isStunned mirrors are
  client-local (intro / shortcuts). A server guard CANNOT see canMove —
  that's why the intro-aware floor MUST be client-side and the tag-based
  restore can be server-side.
- TEST HARNESS traps (cost ~4 debug rounds, all fixed):
  1) fake os.clock starting at 0 silently eats every warn (throttle needs
     now-lastWarn>5): start the fake clock >5 s AND advance enough per call
     for time-based graces (1.5 s controls grace) to trigger;
  2) LocalPlayer mock needs the PlayerScripts→PlayerModule chain for
     getControls() to find anything;
  3) every scenario step must reset ALL mutable state — a leaked "downed"
     tag from step 5 faked a legit-hold exit for ALL later steps (the guard
     was CORRECT; the test was wrong);
  4) overriding print in a harness silences your own results — always keep
     realprint and dump arrays at the end;
  5) loadstring chunks DO share globals set by the main script in the luau
     CLI (verified) — stub-then-loadstring is a viable way to run real
     Roblox scripts in the sandbox.
- luau binaries are NOT persistent (sandbox recycle) — re-download from
  GitHub releases latest (luau-ubuntu.zip, works from sandbox), keep at
  repo/tools/luau/ and copy into the NEXT clone if needed.
- The S17 delivery zip (download/sesion17-*.zip) was still in download/ —
  used it to byte-verify the S17 files before deciding NOT to re-ship them
  (only bridge files + new script changed).


### Session 19 (2026-12-24) — adapted GameModules + the local-shadow trap
- USER'S CLARITY LOCK (recurring, honor it): PursuitCore = minimalist version
  of this game's lineage. Port = ADAPT THE TD EQUIVALENT, never reinvent; and
  R6-sized limits (clamps, fixed studs) do not apply to the bigger pursuit
  rigs. The movesets themselves are NEVER edited — user copies them as-is.
- The movesets' true runtime deps (from the REAL dump files, not guesses):
  HitboxModule.createHitbox (returns a PART whose .Parent is the victim model
  — moveset does damagemodule.Stun(v4.Parent,...)), DamageModule.Stun,
  AnimHandler.LoadAnimation (prefers same-named Animation inside the rig!),
  StatusEffectIndicators.Add/Remove, GameData.UserStacks.<Char>.Value (stack
  scaling: 1.5 - 0.1*(stacks-1)), Stats.Variables/<declared per-move>, and the
  copied InputControl needs PlayerGui.GameGUI (line 7!) with AbilityFrame.
  Ability template + JumpCooldown.LocalScript.Event + ExtraControls.Drop —
  a GUI the TD client never had: provisioned si-falta (respect user's copy).
- ONE damage path discipline: adapted DamageModule fires the SAME
  "pursuitDamageRequested" signal the bridge's DealDamage uses (hitReg
  listener = official TD chain); stun goes through the SAME official
  ApplyStun. Zero parallel systems -> no double-damage/double-stun bugs.
- HARNESS TRAP #1 (cost several debug rounds): in the luau CLI, `local game =
  {...}` followed by `game = game` assigns the LOCAL (shadowing), so
  loadstring chunks never see the global -> "attempt to index nil". Same trap
  with `workspace`. FIX: name mocks differently (mockGame, mockWorkspace) and
  assign the GLOBAL from the differently-named local. Probe with a tiny
  loadstring("return game ~= nil") before blaming the module.
- HARNESS TRAP #2: luau CLI has NO io library and require() isolates module
  env (mock globals invisible inside required files) — but loadstring chunks
  DO share globals. So: inline module sources as string literals (generated
  harness), execute via loadstring. typeof() must be overridden to honor mock
  markers (_robloxType) for CFrame/Vector3 checks; mock IsA needs a BasePart
  alias table (Part/MeshPart are BasePart in Roblox but not string-equal);
  Players and characters must be PARENTED (module checks player.Parent and
  victimModel.Parent); Humanoid mock needs Health + TakeDamage.
- luau binaries re-downloaded (sandbox recycle confirmed again): keep at
  work/td/tools/luau/, download from luau-lang releases (luau-ubuntu.zip).


### Session 21 (2026-12-24) — "Dante can't jump" root cause & fix
- LESSON (state restoration): a restorer that only reacts to ATTRIBUTE
  CHANGES (GetAttributeChangedSignal) will never fire for values that were
  changed on a DIFFERENT property (Humanoid.JumpPower set to 0 by the server
  without touching stats.canJump/jumpPower). When a system has multiple
  writers (server stun watcher, client attr listeners, guards), ALWAYS have
  one unconditional floor-restore path per property, independent of the
  others. The S18 bug: WalkSpeed and JumpPower restores were logically
  paired but raced against the client guard — one property got healed, the
  other didn't. Independence beats coupling for recovery code.
- LESSON (symptom reading): "walks fine but can't jump; spamming near a
  ledge works" was the signature of JumpPower=0 + state-machine windows:
  the TD jump cooldown re-checks canJump at landing+1.8s, and edge-fall
  transitions (Freefall) bypass the Jumping state — that's why spam at a
  ledge occasionally produced a jump. Always map the FULL jump pipeline
  (JumpPower value, UseJumpPower, Jumping STATE enabled, canJump attr)
  before fixing; a jump can be blocked at any of those 4 layers.
- LESSON (thread autopsy): task.delay threads are independent — an error in
  the dummy-parade thread (task.delay 3s) would NOT have killed the
  introFrame closer (task.delay 13s). I initially mis-blamed the missing
  "dante dummy"; the REAL killer was that provisionSelectionDummies (S12)
  usually DOES create it in time (selection screen worked). Verify which
  thread each line lives in before claiming a root cause. The nil-safe
  patch stays as prevention (races are real), but the shipped root-cause
  fix is the independent post-stun JumpPower restore.
- LESSON (tooling): luau-compile CLI modes are POSITIONAL (`luau-compile
  --binary file` works; `--compile=null` / `null file` do NOT). Compile
  check = `--binary` with stderr empty + rc 0.
- Process kept: fixes in 3 independent layers (server root fix, client
  guard net, prevention), harness before delivery (8 tests), both bridge
  editions patched identically, [FIX SESION 21] comment convention.


### Session 21b (2026-12-24) — the fix that never ran: bridge crash
- BIGGEST LESSON OF THE PROJECT: I shipped S21's fix WITHOUT verifying the
  execution path reached it. The post-stun JumpPower restore lived in
  characterBridge.attach AFTER statsProvider.attach — which CRASHED on an
  invalid API call (`character:GetInstanceAddedSignal` — not a Model method,
  it's CollectionService's). The user's screenshots (console errors) proved
  the fix never executed. RULE: when a user reports "your fix did nothing",
  FIRST ask for/hunt console errors — a runtime crash upstream silently
  disables everything downstream. Verify the fix's own code path runs, not
  just that it compiles.
- API fact engraved: `GetInstanceAddedSignal`/`GetInstanceRemovedSignal`
  exist ONLY on CollectionService (global tag signals, callback receives the
  tagged instance). Models/Instances have no per-instance tag signals. The
  correct per-instance filter is inside the callback: `if inst ~= character
  then return end`.
- DEFENSE IN DEPTH against cross-module crashes: integration points between
  big systems (morphs ↔ pursuit bridge) must be pcall-wrapped in the CALLER
  — a bug in one subsystem should degrade to a warning, never kill the
  other's main flow. This is the 2nd time a bridge bug broke core TD morphs
  (S15 was syntax, this was API). Both editions (folder + single-file) MUST
  always be patched together — kept in sync this time.
- Console-noise triage: `ContentId: rbxassetid://0 failed` looked like a bug
  but the id-0 tracks are load-bearing (playerSounds binds IsPlaying on them
  — that's the jump SOUND). "Fixing" it with nil returns would break the
  animator. Check consumers before removing seemingly-broken behavior.
- The jump-sound-but-no-jump symptom signature = state/animations pipeline
  alive (client) + physics/bridge pipeline dead (server crash). Split
  diagnosis along that line.


### Session 21c (2026-12-24) — read the enemy's code (the game's own downed flow)
- THE debugging pattern that cracked it: when a symptom survives a fix, MAP
  THE FULL EXECUTION CHAIN in the OTHER system's code (the TD's own
  downed/death/jump systems), not just mine. The bug was never in "my" jump
  code: it was TD's downed write order (health=0 THEN blood=300) hitting my
  mirror's read timing.
- Same-frame write order matters: `health.Value = 0; blood.Value = 300`
  sequentially means any Changed listener sees a window where both are 0.
  When bridging two systems, a mirror must understand the SOURCE's state
  machine (downed = blood IS the life), not just mirror fields blindly.
  "health=0" meant dead in my model, but "downed, waiting for blood" in TD's.
- The user's symptom report ("el humanoid se resetea con isDead") was the
  key datapoint — a literal description of the proxy dying to the mirror.
  User-observed behavior > my model of what should happen. Ask for and USE
  what players actually see.
- Jump-sound-but-no-jump (round 2, different root cause than round 1):
  sound = humanoid.Jumping signal fires (gesture layer); no liftoff =
  state engine (SetStateEnabled(Jumping,false)) or physics (JumpPower 0 /
  UseJumpPower=false). Enumerate ALL gates before trusting a single fix.
- Blind spots in a "guardian" script are found by listing what the ACTUAL
  jump pipeline reads: JumpPower, UseJumpPower, JumpHeight,
  SetStateEnabled(Jumping), stats.canJump, stats.isDead/isDowned/isStunned,
  knockback children. The guardian must watch every gate the engine checks.


### Session 21d (2026-12-24) — the golden rule was already coded in the original
- User-stated invariants are SPECIFICATIONS, not opinions: "el personaje solo
  se reinicia si el jugador lo pide o el servidor lo ordena" cracked the case
  in one message. When the user says "ESTO JAMÁS PASABA / ESTÁ PROHIBIDO",
  diff the behavior against the ORIGINAL codebase before theorizing.
- The original devs had coded the exact same rule: DamageModule clamps
  lethal blows to Health-1 so nothing ever writes a humanoid to 0. A bridge
  must inherit the host's invariants, not just its data flow. My mirror
  wrote 0 on death because I modeled TD death as "Died + Roblox respawn" —
  a flow that DOESN'T EXIST in the original (no LoadCharacter, no
  CharacterAutoLoads; death is anchored-body + spectate with a LIVING
  humanoid).
- "Applies to every player" multiplies blast radius: S21c attached the
  healthBridge to every morph. A bug in a per-player bridge stops being a
  Dante bug and becomes a game-wide regression. Same fix rule: verify the
  invariant for the WORST-CASE scope (all characters), not the reported one.
- Simplest guard wins: the 21c same-frame window patch (defer + re-read)
  was replaced by one line — never write <=0. When a new invariant subsumes
  an older special case, delete the special case (the S16 comment block
  claiming "respawn automático de Roblox" was the original wrong model).


### Session 21e (2026-12-24) — after 4 different culprits, ship observability
- When the SAME symptom survives multiple root-cause-verified fixes, stop
  shipping fix #5 blind. The jump failed through S21 (orphan canJump), S21b
  (post-stun JumpPower=0), S21c (stuck isDead + UseJumpPower blind spot) —
  each fix was correct for ITS bug and the jump still fails. The next move
  is an instrument that names the failing gate IN THE LIVE GAME, because the
  user can test and we cannot.
- The debug layer must be strictly READ-ONLY and optional: after sessions of
  writing to the character, the observer cannot perturb the observed. No
  writes to Humanoid/stats, pcall-wrapped loop, delete-to-rollback, nothing
  may depend on it. An instrument that can heal can also break.
- Mirror the game's REAL decision chain, not our model of it: the 13 gates
  are read in the exact order default.luau (SetJumpCooldown), movement
  chains and the S18 guard evaluate them. Same LEGIT_TAGS set as the guard —
  never invent state names in a diagnostic tool.
- UX of a diagnostic for a non-programmer: big verdict first (SALTO OK /
  SALTO BLOQUEADO), then ONE named culprit line (">>> CULPABLE: ..."), plain
  Spanish, a copy-paste report (F8) they can hand back, and auto-report on
  the exact failure signature (jump signal + gates OK + no liftoff). The
  report must arrive without the user needing to know it exists.

### Session 22 (2026-12-24) — FIRMA C: the jump died in the same frame it was born
- The S21e debug investment PAID OFF: user pasted the 18-frame trace +
  FIRMA C line, which named the mechanism (state entered, impulse cancelled,
  Running pins velY=0 — same as the trampoline). LESSON: after N failed
  guesses, ship instrumentation; the data ended the guessing.
- ROOT CAUSE CHAIN (verified in code): default.luau SetJumpCooldown's
  Jumping-signal handler disables the Jumping state IN THE SIGNAL FRAME for
  chars outside keepJumpActive. Dante was outside. State machine reverts to
  Running; grounded Running humanoid pins velocity Y to 0 -> "suena el salto
  pero no despega". The TRAMPOLINE had the identical signature and its fix
  (write AssemblyLinearVelocity outside the state machine, springHandler
  L71) was the blueprint for the executor layer.
- Fix layer 1 (root): pursuitcore into keepJumpActive — 1 line. Fix layer 2
  (guarantee): client-side jump EXECUTOR in pursuitMovementGuard (signal ->
  next Heartbeat -> no liftoff + gates green -> impulse + ChangeState(Freefall)).
- TOOLCHAIN REBUILT: luau-compile built from luau-lang/luau master (make
  config=release luau-compile; ~5 min). NOTE: new CLI's `luau` binary RUNS
  scripts (do not use on Roblox globals); `luau-compile --binary file` is the
  syntax gate (exit 1 on error). tools/luau persists in the repo sandbox.
- HARNESS LESSONS (new):
  * Lua colon-call in mocks: `obj:GetService(name)` passes obj as FIRST arg —
    mock service getters must accept (self, name). Two hours lost to this
    twice (game:GetService and cs:HasTag). WRITE IT DOWN.
  * lupa os.clock() starts near 0 and barely advances between Python calls:
    any cooldown logic under test needs a FAKE controllable clock exported
    from the mock (FAKE_NOW + _g_advance(dt)).
  * Guard-file locals are invisible to later lua.execute calls — export
    accessor functions (_g_setJumpSignalAt etc.) appended INSIDE the same
    chunk, after the source under test.
  * The harness found a real latent bug: lastJumpRescue=0 init vs 0.4 s
    cooldown blocked the first rescue while os.clock()<0.4. Fixed to
    -math.huge. ALWAYS run the behavioral harness, compile is not enough.
- Type-annotation stripper for lupa (plain Lua): parameter lists, `local x: T
  =`, and return annotations `): T` — three targeted regexes; NEVER a global
  `(\w+):(\w+)` regex (it eats method calls like obj:Method()).
- Mock mkinstance needs children wired explicitly (character._children =
  {HumanoidRootPart=..., Humanoid=...}); declaring them as separate locals is
  not enough — FindFirstChildOfClass iterates the children table.

## 20. Sesión 23 — cuando no puedes leer al asesino, gánale con física

1. **Una teoría puede ser "confirmada por el código" y aun así insuficiente.**
   El S22 leyó SetJumpCooldown y el barrido de tags y concluyó "same-frame
   state kill". Era real pero NO letal: los TD nativos con keepJumpActive=false
   saltan igual (impulso nativo = al ENTRAR al estado, antes del disable).
   LECCIÓN: antes de culpar a un mecanismo, verifícalo contra los personajes
   que SÍ funcionan con ese mismo mecanismo activo. El control negativo
   (knuckles/amy saltan) valía más que cualquier lectura de código.

2. **Los escritores que no están en el repo también matan.** InputControl
   copiado, scripts embebidos del rig: viven en Studio. Cuando el sospechoso
   es ilegible, la estrategia correcta no es adivinar su código sino elegir
   un fix que GANE contra cualquier escritor posible: un constraint de física
   persistente (LinearVelocity + MaxAxesForce) re-aplica la fuerza cada frame
   y le gana a cualquier escritura puntual de velocidad. Es exactamente la
   receta del trampolín que ya funcionaba en este juego.

3. **Una escritura de un frame pierde contra un escritor de todos los frames.**
   El S22 escribió el impulso UNA vez; cualquier fantasma lo borra al frame
   siguiente. Si el oponente escribe cada frame, tu fix también debe sostener
   cada frame (constraint vivo, no write-and-forget).

4. **El harness de estrés adversarial paga por sí solo.** Destapó el crash
   por velocidad ilegible (blindaje agregado) y un bug del propio mock
   (f-string de llaves dobles generó tablas Lua anidadas sin .Y — un
   "vel.Y = nil" que simulaba un fantasma que ni existía). Cuando el test
   falla, PRIMERO prueba al test (chunk exacto, paso a paso, dump de tablas)
   antes de culpar al código bajo prueba.

5. **Barrido completo = inventario de escritores + control negativo + precedente
   dentro del propio juego.** El orden que funcionó: (a) inventariar TODOS los
   escritores de velY/estado/anclaje, (b) descartar los que tienen gates que
   los eximen, (c) comparar contra los personajes sanos que comparten cada
   mecanismo, (d) buscar en el MISMO juego un sistema que ya resolvió el bug
   (trampolín) y copiar su receta completa, no la mitad.

## Sesión 24 — "¿por qué hay 2 botones de salto?"

1. **La observación del usuario es dato de primera clase.** "Hay 2 botones
   de salto" no era una confusión: era el mapa del crimen. El InputControl
   copiado de PursuitCore no es "un script más" — es el sistema de controles
   COMPLETO del juego original (CharModule lo clona al Backpack de cada
   jugador), con SU PROPIA UI de salto (GameGUI). Dos sistemas de salto
   simultáneos = dos rutas de ejecución = el fix que escucha una sola ruta
   es ciego a la otra.

2. **Un rescate perfecto con un disparador ciego es un rescate inútil.**
   El S23 ganaba cualquier pulso de física... pero solo se activaba si la
   señal `humanoid.Jumping` del proxy llegaba. Cuando el intento muere en el
   SISTEMA AJENO (ni toca tu Humanoid), tu escucha nunca se dispara. Lección
   de disparadores: registra la intención del USUARIO (input crudo), no solo
   el efecto en tu objeto. El input crudo (Espacio/ButtonA/botón nativo) es
   la fuente que ningún writer intermedio puede matar.

3. **Los gates del rescate deben viajar con el disparador.** Input crudo =
   más superficie de abuso potencial. Las mismas 6 compuertas que filtraban
   la señal (estados legítimos, anclado, knockback, intro, vida, JumpPower)
   se aplican idénticas al intento crudo: el disparador cambia, la política
   no.

4. **El cooldown anti-spam puede ser un regalo para el enemigo.** El
   cooldown de 0.4 s entre rescates existía para frenar el martilleo del
   usuario; contra un ghost que DESTRUYE el boost, ese mismo cooldown
   bloqueaba la re-creación legítima dentro del mismo intento. Distinguir
   "primer rescate del intento" (cooldown completo) de "re-creación dentro
   del intento vivo" (solo throttle corto) — las defensas anti-abuso deben
   modelar QUIÉN dispara, no solo cuán seguido.

5. **El modo rápido de un watcher se diseña contra el ritmo del atacante.**
   Primera versión del ocultador: modo rápido que se apagaba tras UN barrido
   limpio. Un ghost que re-muestra cada 3 frames nos veía volver a reposo
   entre golpes (botón visible hasta 27 frames). Fix: mantener el modo
   rápido 1 s tras el ÚLTIMO hallazgo. La persistencia de un estado
   defensivo debe superar el intervalo del atacante, no el intervalo promedio.

6. **Luau-only syntax rompe harnesses Lua 5.x.** `continue` y `+=` compilan
   en Roblox pero revientan lupa/Lua 5.5: escribir el código entregable en
   el subconjunto portable (if anidado en vez de continue, `x = x + 1`)
   ahorra una capa de transpilación frágil. Y el stripper de tipos debe
   cubrir opcionales (`boolean?`), no solo tipos cerrados.

7. **El leak de estado entre escenarios del harness produce falsos
   negativos en cascada.** Un tag `downed` que sobrevive al reset() tumbó
   6 tests seguidos (R7, G1, G2, G3...) que individualmente funcionaban. La
   lección S18 se repite en el nivel del PROPIO harness: el reset debe
   limpiar TODO el estado mutable (tags, boosts huérfanos en la física del
   mock, clock, variables del guard), o los tests posteriores testean
   fantasmas.

## Sesión 25 — El dump del juego original: de la deducción a la evidencia

1. **El código fuente del enemigo vale más que mil hipótesis.** Ocho
   sesiones de deducción (S17-S24) construyeron un modelo del asesino por
   síntomas; el dump lo confirmó, lo corrigió y lo completó en una hora de
   lectura. Detalle que SOLO el código mostró: el disable del InputControl
   ocurre DESPUÉS de aterrizar (repeat until FloorMaterial ~= Air), no al
   presionar — por eso el bloqueo sobrevive a un salto que nunca despegó.

2. **Un cooldown implementado con SetStateEnabled es un arma de doble
   filo.** El juego pursuit deshabilita el estado Jumping 1.5 s tras cada
   salto (su cooldown). El diseño asume que todo salto que entra al estado
   despega; cuando FIRMA C rompe ese supuesto, el cooldown castiga 1.5 s
   un salto que no existió. Regla: todo mecanismo que "apaga" algo tras un
   evento debe preguntarse si el evento REALMENTE sucedió (despegue) o solo
   se intentó.

3. **El botón nativo lee el mismo estado que el asesino apaga.**
   TouchJump.luau L87: el botón se auto-deshabilita con JumpPower<=0 o
   estado Jumping off. Un "botón gris que no responde" NO es siempre un bug
   del botón: es un SEMÁFORO del estado del sistema. Cuando el usuario dice
   "el botón no hace nada", chequear qué apaga el botón, no solo qué
   escucha el botón.

4. **Distinguir writers legítimos de asesinos ANTES de escribir el fix.**
   El dump lista 9+ abilities que ponen JumpPower=0 a propósito (Leap de
   Dante incluida). El gate JumpPower>0 (que ya existía desde S22) resultó
   ser la línea entre respetar el juego y romperlo. Sin ese inventario, un
   fix agresivo ("siempre JumpPower=60") habría roto la mitad de las
   abilities del juego.

5. **El mock de un sistema debe replicar su CAMINO de disparo, no solo su
   efecto.** El ghost InputControl inicial se enganchaba a
   ChangeState(Jumping) y nunca disparaba: en el engine real, StateChanged
   lo emite la máquina de estados del Humanoid (que el mock no tiene) al
   entrar al estado; en el mock, la señal humanoid.Jumping ES esa
   transición. Un mock fiel necesita saber QUÉ dispara al sistema en el
   engine real, no solo qué hace el sistema.

6. **El reloj del harness es estado.** G1 falló tras el D-series porque el
   reset() limpiaba tags y boosts pero no el TIEMPO: el cooldown 0.4 s del
   último rescate del D6 seguía vivo y bloqueaba el primer rescate de G1
   (cuyo timeline de 4 frames = 0.066 s no alcanzaba a expirarlo). Tercera
   aparición de la misma lección (S18 tags, S24 boosts huérfanos, S25
   clock): el reset de un harness debe enumerar TODO el estado mutable,
   incluido el tiempo simulado.
