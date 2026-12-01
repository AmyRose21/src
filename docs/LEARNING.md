# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2026-11-30 (Session 7 — user committed V5 ("ewe"+"j") and
> reported "only 1 emerald appears"; root cause = nonexistent global
> 'emerald' in spawnEmerald killed the spawner thread after spawn #1 when
> assets have no PrimaryPart. V6 fix built, harness repro 1/7 → 7/7, suite
> ×5 ALL PASS; V6 zip delivered)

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
4. **Investigate completely and keep a registry file** of the work done.
5. **Maintain CACHE.md** (in English) at all times — update obligatorily
   every session. Keep it in `docs/`.
5b. **Write everything learned into LEARNING.md** — successes AND errors.
6. **Verify 100%**: test and test again until fully sure the code works.
   Be extremely careful with files I modified: check they open without
   errors and don't break at runtime. Always self-check modified files.

## SESSION LOG

### Session 1 (2026-11-29) — DiagnosticoEscudo removal
- Removed `StarterGui/client/DiagnosticoEscudo.client.luau`. **APPLIED BY
  USER** (commit "bn").

### Session 2 (2026-11-30) — Hitbox audit + golden rules
- 7 findings (see CACHE.md §4). Created docs. **Uploaded by user**
  (commit "ewe", also deleted root zip/rar binaries).

### Session 3 (2026-11-30) — Chaos Emeralds deep-dive (analysis only)
- Found E1 exploit, E2 counter leak, E3 no client collector, E4-E8,
  dormant config (ENABLE_ROOM_MECHANIC=false).

### Session 4/4b (2026-11-30) — Emeralds V3/V4 (ring-slot + hardening)
- Delivered V3 then V4 (hardened boot, pcall shields, boot prints) as zips.
- User applied V4 in Studio; "game won't start" report from V3 never
  reproduced statically. Docs uploaded by user (commit ".").

### Session 5 (2026-11-30) — Emeralds V5 + full integration suite
- Fresh fetch: repo still on commit 5d8cc54; V4 game code never committed.
- User report #1 (start of session): "no emeralds spam, not even in the
  Test Zone". Root cause found in code semantics: **SPAWN_CHANCE is a
  PERCENT (roll 1-100 <= chance); V3/V4 shipped SPAWN_CHANCE=1 believing it
  meant "always" → 1% of rounds → user saw ~nothing.** User actually found
  this themselves mid-session ("debía ponerla en 100%") and confirmed it.
- User report #2: **"after grabbing ~3 emeralds, no more can be grabbed"**.
  V4 source unavailable (never committed) so exact cause unprovable, but
  V5 makes collection immune to every plausible cause:
  1. pickSlot anti-repeat pool can empty → `math.random(1, #pool)` with
     #pool==0 = "interval is empty" ERROR → spawner dies silently after N
     spawns (N ≈ slot count!). **"3" matches SLOT_MEMORY_SIZE=3 / small
     slot counts. V5: `if #pool == 0 then pool = slots end` fallback.**
  2. Touched only armed on primary+aura → touching a decorative part did
     nothing. V5: Touched armed on ALL parts, CanTouch=true everywhere.
  3. Any physics/Touched edge case. V5: **PROXIMITY COLLECTOR** (0.3s loop,
     collects within 6 studs) as an independent second route.
  4. All failures now SURFACE as `[ChaosEmeralds] ERROR en ...` warns or
     per-spawn prints — nothing silent anymore.
- Built **V5** from the repo original (1261 lines → 1792): hardened boot,
  server-side Touched on all parts, ring-slot replacement with ring
  respawn (+10s, secured +1/randomized +5 offsets), Test-Zone TURBO (all 7
  alive, 2s apart, placeholders for missing assets), zero-slot scatter
  fallback, E1 registry validation, E2 double reset, E4 fiona dedup,
  E5 whisper/tangle/fiona in Stopped fallback, E6 AssemblyLinearVelocity,
  E9 fresh thrown emeralds, E10 whisper/tangle canTransform, SPAWN_CHANCE=100,
  `typeof` for remote instance check, pcall shields on every connection
  point, boot + per-event diagnostics. rounds.luau V5: EmeraldSlotOccupied
  skip (secured+randomized) + `[rounds] módulo cargado OK` print.
- **Built a full headless Roblox-API MOCK HARNESS** (docs/testing/) and ran
  the REAL V5 script through 11 test groups with the official luau CLI —
  ALL PASS, including "collect 7 consecutively" (the user's exact bug).
  This is the strongest verification possible without Studio (Rule 6).
- Delivered zip: 2 game files + docs (CACHE, LEARNING, APLICAR_V5) +
  docs/testing/ harness. Awaiting user's Studio test.

### Session 6 (2026-11-30) — Fetch + re-verify V5 vs committed V4
- Fresh fetch: repo advanced 5d8cc54 → **91ab0ba "ok"** = user committed the
  V4 game files (ChaosEmeralds 1679 lines, maps with only "test zone"
  enabled, rounds). That V4 still has **SPAWN_CHANCE=1 (1% of rounds)** —
  the "peso menor" the user cannot accept. V5 (100 + TURBO) is the fix.
- Re-verified V5 against the CURRENT repo base (not just the original):
  `luau-compile` exit 0 on both files, full 11-group integration suite
  re-run ALL PASS, and a cross-module API audit (maps.get/getName,
  rounds.inProgress, replication.handleReplication exist in the real
  modules; soundEffects required but only used for the boot check).
- v5/rounds.luau vs committed rounds: diff = only whitespace + `HasTag`
  instance-method API + 2 comments → FUNCTIONALLY IDENTICAL, no regression
  either way. (V5 zip keeps including it: continuity for the user's paste
  workflow.)
- **The `[m` display artifact struck AGAIN (S6)**: sed/python-repr/rg/git-diff
  all showed `slots[math.random(` as `slotsath.random(` → I nearly
  "repaired" a healthy file. Saved by COMPUTED checks (`data.find()` = -1
  vs the "corrupted" line) and by the compile result (exit 0). RULE: when
  output shows impossible bytes, verify with `data.find/ count` and the
  compiler — never trust a DISPLAYED line for byte-level decisions, and
  never copy-paste displayed code into a test file (it bakes the artifact
  in and false-confirms it).
- Persisted Luau toolchain at `/home/z/my-project/tools/` so future
  sessions don't re-download.
- Rebuilt the delivery zip from the re-verified files + refreshed docs.

### Session 7 (2026-11-30) — V6: the "only 1 emerald" root cause
- Fresh fetch: repo advanced 91ab0ba → **df3fd31 "ewe" + fb68d18 "j"** = user
  committed the full V5 (ChaosEmeralds 1792 lines + rounds V5 + docs +
  testing/). V5 is LIVE in their game — and the report changed: emeralds now
  START spawning (die rolls fine, turbo fires) but **exactly 1 appears, then
  nothing**.
- ROOT CAUSE (single word): in `spawnEmerald()` the primary lookup said
  `emeraldClone.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")`
  where **`emerald` does not exist in that scope** (it is only a PARAMETER
  name in other functions: hardenWorldEmerald/armEmeraldTouch/tryCollect/
  collectEmerald). The sound-loop line runs AFTER the clone is already
  parented to workspace, so:
  - assets WITH PrimaryPart → `or` short-circuits, `emerald` never indexed,
    everything looks fine (why the harness and Test Zone placeholders passed);
  - assets WITHOUT PrimaryPart (the user's REAL ServerStorage emeralds) →
    "attempt to index nil with 'FindFirstChildWhichIsA'" → the spawner
    thread's outer pcall eats the error → thread DEAD → the 1st emerald
    stays visible forever, the other 6 never spawn. Matches the report 1:1.
- **WHY THE ENTIRE V5 SUITE MISSED IT**: harness_mocks set `PrimaryPart` on
  every mock asset, so the buggy line never executed its second operand.
  Lesson baked into the suite: **V6 driver strips PrimaryPart from all mock
  assets BEFORE any test ("realistic mode")** — the mock should mimic the
  user's REAL data (assets usually lack PrimaryPart), not ideal data.
- **DETECTION LESSON**: `tools/luau-analyze` had flagged `Unknown global
  'emerald'` + `LocalShadow` all along, but it drowns in ~60 expected
  Roblox-global warnings (game/warn/Color3...). RULE: after luau-analyze,
  ALWAYS grep the report for non-Roblox unknown-globals and LocalShadow lines
  before calling a file clean. The python block-checker alone is NOT enough.
- **V6 = V5 + 37 lines**: (a) root-cause line uses `emeraldClone`;
  (b) auto-PrimaryPart on clones at spawn AND at super-form throw-back;
  (c) spawner loop armored — each spawnEmerald() in its own pcall with a
  10-consecutive-failure circuit breaker (per-emerald, turbo keeps going);
  (d) missing-asset names are REMOVED from the spawn queue on normal maps
  (was: infinite retry starved the other 6);
  (e) boot print "V6 listo" so the user can see which version is live.
- Verification: repro harness reproduced the bug EXACTLY (1/7 emeralds +
  the captured warn text), post-fix 7/7; luau-analyze 0 unknown-globals
  (was 1); full V6 12-group suite ×5 consecutive runs ALL PASS.
- Session cut off mid-delivery ("se corte"); this session finished the zip.

## TECHNICAL KNOWLEDGE ACQUIRED

- **SPAWN_CHANCE semantics**: `roll = math.random(1,100); roll <= CHANCE` →
  CHANCE is a percent. 1 ≠ 100%. Always read the roll math before assuming
  "chance = 1 means always".
- **Original triggerSuperForm structure**: unfreeze (WalkSpeed 36), the
  death watcher, absorb-clone destroy and orbitCenter:Destroy() all live
  INSIDE `track.Stopped:Connect` (they run when the transform ANIMATION
  ENDS, not synchronously). The "Super" MARKER sets the Super tag/visuals.
  → when testing, simulate markers + Stopped; when editing, respect the
  indentation levels (original 919 `end)` closes the Stopped connect).
- **Roblox Instance API details verified via harness**: GetChildren returns
  a snapshot (safe to Destroy while iterating — a LIVE table makes ipairs
  skip every other element); Clone() must re-point PrimaryPart to the copy;
  `instance.Parent = nil` needs internal tracking or the old parent link is
  lost; CollectionService methods are called BOTH colon-style (service, with
  self) and Instance-method style — mocks must support both.
- **Luau CLI specifics**: `_G` is READONLY (replace it: `_G = {}` works);
  `print`/`warn`/`tick`/`task`/`game`/`Instance` etc. must be defined;
  `typeof` is Roblox-only (define it in mocks); official binaries from
  luau-lang releases run server scripts headless if the whole API is mocked.
- **Lua self-reference gotcha**: a table constructor cannot reference the
  local it is being assigned to (captures the GLOBAL = nil). Declare
  `local X` first, then `X = { ... X.field ... }`.
- **`x or y:f()` traps**: if `y` is a typo/nil, the bug only fires when `x`
  is falsy — tests must cover BOTH branches (asset WITH and WITHOUT
  PrimaryPart). One more reason to always run luau-analyze and read its
  non-Roblox lines (see Session 7).
- Emerald system details: see CACHE.md §7 (V6). EMERALD_NAMES order,
  SUPER_LMS_MUSIC per char, orbit rig (OrbitCenter + Motor6D + Weld,
  radius 4.5, Heartbeat bobbing), pooled `_G.globalEmeraldsCollected`.
- `docs/testing/` harness run pattern:
  `cat harness_mocks.luau <script> driver_v5.luau | luau` — success signal
  is the deliberate `error("SUITE COMPLETA: TODO OK")`.

## MISTAKES / ERRORS TO AVOID (accumulated)

- Don't run broad ripgrep over the repo root without excluding binary
  archives (zip/rar) — 120s timeout hang (Session 2). (Binaries were
  deleted from the repo by the user in commit "ewe".)
- Don't confuse the three diagnostic systems: DiagnosticoEscudo (removed),
  HitboxDebugger (disabled), SoulLog.
- Don't rely on GitHub API from sandbox (rate limit) — clone instead.
- A fresh clone WIPES previous session's docs/ — regenerate CACHE/LEARNING
  from context + the latest zip before delivering (remembered S3, S5).
- When reading huge files, use persisted-output reads with offset/limit.
- Never suggest pushing with credentials; always provide files/zip +
  GitHub-UI instructions.
- The Read tool renders tabs as 8 spaces and CANNOT be trusted for
  whitespace — use `sed -n 'Np' | cat -A` for ground truth before
  string-anchored edits (S4/S5 lesson, hit again in S5: two patch batches
  failed on anchors and silently wrote NOTHING — always check the tool
  exit + re-verify after every patch batch).
- The bash/IM pipeline eats `[m` as an ANSI escape: `children[math.random(`
  DISPLAYS as `childrenath.random(`. It's a display artifact, not
  corruption (confirmed S4b, again in S5). **S6 near-miss: verify with
  `find()`/`count()` (computed values can't be mangled) and `luau-compile`
  BEFORE treating displayed "corruption" as real; NEVER test-compile text
  copied from a displayed line.**
- Python patch scripts must be saved to scripts/ and asserted (count==1)
  per anchor; on AssertionError NOTHING is written — re-apply missing
  replacements against the CURRENT file.
- In the harness, keep the test character's HRP FAR (>6 studs) except in
  the instant of a deliberate touch: the V5 proximity collector otherwise
  auto-collects everything (it once made T8's pacing assertions fail).
- A test character with humanoid.Health=0 makes the super-form watcher
  exit instantly → E9 throws 7 emeralds mid-test. Reset Health=100 at the
  start of every section that collects emeralds.

## PENDING / NEXT POSSIBLE TASKS

- [ ] User applies V6 in Studio (1 file: ChaosEmeralds, replaces the V5
      paste in place — same class/Script, same location) and confirms 7/7
      emeralds in Test Zone. Their GitHub already carries V5 ("ewe"+"j");
      after V6 works they can commit it (suggested message: "V6 fix 1 esmeralda").
- [ ] If Output shows any `[ChaosEmeralds] ERROR ...` line: copy it verbatim —
      with the V6 armor every failure is now loud and pinpointed.
- [ ] If anything still fails: the Output now tells exactly which piece
      (ARRANQUE / slots / assets / ERROR warns) — ask for that line.
- [ ] E8 design question still open: emerald counter is SERVER-WIDE pooled
      (whoever grabs the 7th transforms). Confirm intended.
- [ ] Hitbox fixes from Session 2 still on the table (debugger FireServer,
      LOS check, Server/Main cleanup, Bomb.luau .connect).
- [ ] Production pass: once emeralds behave, set DEBUG_SPAWNS=false.
- [ ] Keep CACHE.md §5 updated with every applied/unapplied change.
