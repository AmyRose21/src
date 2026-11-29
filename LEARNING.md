# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2026-11-30 (Session 3)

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

- [ ] Verify DiagnosticoEscudo actually removed on GitHub (Session 1 carry).
- [ ] Emerald fixes awaiting user decision: E1 (validate emeraldName +
      activeSpawns in OnServerEvent), E2 (reset _G counter on round start/
      end), E4 (dedupe fiona branch), E5 (add whisper/tangle to Stopped
      fallback), E6 (AssemblyLinearVelocity). E3 requires Studio-side check
      by user (does the emerald asset contain the client detection script?).
- [ ] Ask user whether pooled server-wide emerald counter (E8) is intended.
- [ ] Hitbox fixes from Session 2 still on the table (debugger FireServer,
      LOS check, Server/Main cleanup, Bomb.luau .connect).
- [ ] Keep CACHE.md §5 updated with every applied/unapplied change.
