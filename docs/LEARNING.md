# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2026-11-30 (Session 4b — V4 hotfix after "game won't start" report)

---

## GOLDEN RULES (from user, 2026-11-30 — NEVER violate)

1. **Always fetch the repo on every query**, no matter what, to keep the
   internal map fresh. Never work from memory of a previous session's clone.
2. **The delivery zip contains ONLY modified/created files** — never intact
   files. (Cache + learning files are ALWAYS included: they are "created"
   every session.)
3. **Only re-analyze files that were really edited recently** (user side) or,
   in some cases, only the files I previously modified before pulling.
4. **Investigate completely and keep a registry file** of the work done.
5. **Maintain CACHE.md** (in English) at all times — update obligatorily
   every session. Keep it in `docs/`.
5b. **Write everything learned into LEARNING.md** — successes AND errors.
6. **Verify 100%**: test until fully sure the code works; self-check every
   modified file for syntax/logic errors (a broken file that errors on use
   is worse than no change).

## SESSION LOG

### Session 1 (2026-11-29) — DiagnosticoEscudo removal
- Removed `StarterGui/client/DiagnosticoEscudo.client.luau` (self-contained
  shield diagnostic). Patch delivered. **APPLIED BY USER** (commit "bn").

### Session 2 (2026-11-30) — Hitbox audit + golden rules
- 7 findings (debugger double-hitReg, desyncMargin/LOS, Server/Main leftover,
  .connect deprecated, Touched tunneling...). Created docs. **docs UPLOADED
  BY USER** (commit "ewe", also deleted root zip/rar binaries).

### Session 3 (2026-11-30) — Chaos Emeralds deep-dive (analysis only)
- Full read of ChaosEmeralds.server.luau (1261 lines): found E1 exploit
  (remote accepted ANY instance → destroyed it + counter inflation),
  E2 counter leak across rounds, E3 NO client-side collector in repo,
  E4 dup fiona, E5 whisper/tangle missing in Stopped fallback, E6 deprecated
  Velocity, E7 pulse polling, E8 pooled-counter design question, dormant
  config (ENABLE_ROOM_MECHANIC=false).

### Session 4 (2026-11-30) — Emeralds V3 RING-SLOT implementation
- User confirmed: the client collector never existed (7 months of absence,
  they forgot). Asked for: working system + ring-slot replacement mechanic
  (emerald takes a ring slot; ring removed; no ring while emerald lives;
  ring returns after a delay) + no same-spot repetition (except Test Zone)
  + fix the old "net hitbox stuck where the emerald was" bug (that's why
  they had disabled the system).
- Implemented in `ChaosEmeralds.server.luau` (V3): server-side Touched
  collection (fixes E3), hardened remote (E1), counter resets (E2),
  fiona dedup (E4), whisper/tangle/fiona in Stopped fallback (E5),
  AssemblyLinearVelocity (E6), REAL throw-back via fresh clones (E9),
  whisper/tangle in canTransform (E10), ring-slot mechanic (occupiedSlots/
  emeraldSlotOf/SLOT_TAG + releaseSlot with delayed "red ring" respawn),
  anti-repeat pickSlot (SLOT_MEMORY_SIZE=3, Test Zone exempt),
  hardenWorldEmerald (CanQuery=false everywhere = the net-hitbox fix;
  CanTouch only primary+aura; anchored on spawn; collide only when thrown),
  scatter when 7th taker can't transform, spawner retry/sleep logic.
- `rounds.luau`: ring spawner skips `EmeraldSlotOccupied` slots (2 edits).
- CONFIG ACTIVATED: ENABLE_ROOM_MECHANIC=true, SPAWN_CHANCE=1, TEST_MODE=false.
- Verified: custom Luau block-balance checker (see below) OK on both files;
  grep checks (no p.Velocity, fiona dedup confirmed at lines 1049/1092 in
  DIFFERENT handlers, tryCollect×7, spawnThrownEmeralds×3, tag×2 in rounds).

### Session 4b (2026-11-30) — HOTFIX V4: "the game won't start"
- User applied V3 → game wouldn't start; suspected rounds, then emeralds.
- **Full audit result**: BOTH V3 files parse clean with the OFFICIAL Luau
  compiler (`luau-compile` exit 0). rounds diff vs repo = 2 nil-safe tag
  checks inside the 30s ring spawner (+ tab→space noise). ChaosEmeralds
  diff = audited line by line: header/requires identical to original,
  nothing executes at server boot except the 3 event connects; definition
  order of every new local verified; no non-yielding loops anywhere.
- **False-corruption scare**: bash/IM output pipeline strips `[m` as an ANSI
  escape, so `children[math.random(1, #children)]` DISPLAYS as
  `childrenath.random(...)]`. Confirmed via Read tool + luau-compile on both
  files. (Already logged in S4, re-confirmed under pressure.)
- Could NOT reproduce the breakage statically → concluded most likely a
  Studio-side application issue (swapped paste / wrong class / place-file
  structure difference). Instead of a blind fix, built V4 = observability:
  - Hardened boot: `waitFor(parent, name, timeout)` helper; missing
    signals/modules/remote now produce explicit `[ChaosEmeralds] ARRANQUE:
    falta 'X'` warns and the script goes DORMANT (legal top-level
    `if ... then return end`) instead of nil-crashing.
  - pcall shield on ALL 5 connection points (roundStarted, roundEnded,
    actionsRemote.OnServerEvent, emerald Touched, orbit Heartbeat) and on
    the spawner thread + ring-respawn task.delay bodies.
  - Boot prints: `[ChaosEmeralds] V4 listo — handlers conectados...` and
    `[rounds] módulo cargado OK — arrancando intermission loop` (one print
    added to rounds.luau right before its self-start task.spawn).
- Delivered `docs/APLICAR_V4.md` (Spanish): class/location checklist
  (rounds MUST be ModuleScript under game folder; ChaosEmeralds MUST be
  Script under mapMechanics), paste-swap warning, boot-print verification
  steps, ENABLE_ROOM_MECHANIC kill-switch, and a request for the exact
  first red Output error if it still fails.

## TECHNICAL KNOWLEDGE ACQUIRED

- Luau block balance formula: **ends = count(function) + count(if) +
  count(do)** — every `do` (including the one after for/while) opens the
  block; for/while keywords themselves open nothing; repeat closes with
  until. My first formula (subtracting for/while) was WRONG — calibrate any
  checker against KNOWN-GOOD files before trusting it (Lesson of S4!).
- Checker script saved at `/home/z/my-project/scripts/luau_check.py`
  (strips long comments/strings, checks ends/then/repeat-until/brackets).
- **The edit toolchain expands TABS to 8 SPACES** when writing files. Recovery
  that worked: `unexpand -t 8 --first-only file` restores original tab style
  and shrinks the diff (2387 → 542 changed lines). ALWAYS run this after
  editing tab-indented files, then re-verify.
- **MultiEdit applies edits SEQUENTIALLY and STOPS at first failure —
  previous edits REMAIN APPLIED** (not atomic!). After any MultiEdit error:
  `git diff --stat` to see what actually applied, re-read the file, and
  re-apply only the missing edits against the CURRENT state.
- Before editing a file, ALWAYS check its whitespace style with
  `sed -n 'Xp' file | cat -A` (tabs = ^I). This repo is MIXED: most files
  tabs, rounds.luau spaces, ChaosEmeralds had a 4/8-space remote section.
  The Read tool renders tabs as 8 spaces — do not trust it for whitespace.
- Ring system: spawner parents "red ring" models INTO spawn-point Parts;
  client re-wires any re-parented ring via DescendantAdded → safe to
  destroy + respawn rings from the `ServerStorage.assets["red ring"]` asset
  (that's how releaseSlot restores them).
- Touched works on CanQuery=false + CanCollide=false parts (CanQuery only
  affects raycasts/spatial queries) — that's how emeralds stay touchable
  while never interfering with other systems' queries.
- Nested-model player resolution pattern (hazardWatchdog-style): walk
  `FindFirstAncestorOfClass("Model")` chain up to a GetPlayerFromCharacter
  hit — needed because morphs nest parts inside characters.
- **OFFICIAL Luau toolchain now persisted at `scripts/bin/`** (luau,
  luau-compile, luau-analyze, luau-ast) from
  `https://github.com/luau-lang/luau/releases/latest/download/luau-ubuntu.zip`.
  Golden Rule 6 upgraded: verification = luau-compile exit 0 (the REAL
  parser) + block checker + line-audit. The python checker alone once
  passed a syntactically-broken line by lucky global bracket balance.
- Luau forward declarations for circular locals: `local tryCollect: ((
  player: Player, emerald: Instance) -> boolean)? = nil` early, assign
  `tryCollect = function(...)` after the mutually-dependent function.
- `--!strict` type errors NEVER block Roblox execution (squiggles only);
  luau-compile validates SYNTAX, not runtime. `if cond then return end` IS
  legal mid-file at top level in Lua/Luau (return must only be the LAST
  statement of ITS block — being last inside the then-block satisfies it).
- Game-start chain in this repo: any first `require(rounds)` → module body
  runs → `task.spawn(rounds.startIntermissionLoop)` → intermission → rounds.
  rounds.luau is a ModuleScript; init.server.luau pcall-requires ModuleScript
  DESCENDANTS of itself only. GuardiaSoulHub.project.json maps just 5-6
  files (HammerGuard+SoulLog+GUIHub); the game folder is synced manually.

## MISTAKES / ERRORS TO AVOID (accumulated)

- Don't run broad ripgrep over repo root without excluding binaries (S2
  timeout) — binaries now deleted by user anyway.
- Don't confuse the three "diagnostic" systems (shield [removed], hitbox
  [disabled], SoulLog [logging]).
- Don't rely on GitHub API (rate limit) — clone instead.
- Fresh clone WIPES sandbox docs — regenerate CACHE/LEARNING from context
  + latest zip before delivering (remembered in S3/S4 ✓).
- Huge Read outputs go to persisted .txt — read in chunks with offset.
- Don't trust the Read tool for whitespace (tab/space ambiguity) — cat -A.
- **The sandbox terminal EATS `[m` when DISPLAYING output** (e.g. a line
  containing `children[math.random...]` renders as `childrenath.random`).
  This is a DISPLAY artifact, NOT file corruption. Verify suspected
  corruption with Python substring checks (`'x' in src`), never by looking
  at terminal output. (S4 scare — file was perfect.)
- Don't assume MultiEdit is atomic (see S4 lesson above).
- Calibrate syntax checkers against known-good files BEFORE panicking.
- Never suggest pushing with credentials; provide zip + GitHub-UI steps.

## PENDING / NEXT POSSIBLE TASKS

- [ ] User uploads Session 4 files: `ChaosEmeralds.server.luau`,
      `rounds.luau`, `docs/CACHE.md`, `docs/LEARNING.md` (zip delivered).
- [ ] User should TEST in Studio: emerald spawns on a ring slot, ring
      disappears, collecting works by walking into it (no client script
      needed), ring returns ~10s later, super form triggers at 7, emeralds
      scatter back after super ends. Report any runtime errors verbatim.
- [ ] Open design questions (§5 of CACHE.md): pooled counter + scatter on
      ineligible 7th; amy/sally/fiona/vanilla still non-transformable.
- [ ] Hitbox findings from Session 2 still open (debugger FireServer, LOS
      check, Server/Main cleanup, Bomb.luau .connect).
- [ ] EmeraldPulseEffect: verify in Studio that spawned emeralds' assets
      actually contain `PulsingAura` + `ChaosEmerald` children (pulse + the
      generous touch radius depend on it).
