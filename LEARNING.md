# LEARNING.md — Assistant Learning Memory

> PURPOSE: Persistent memory of lessons, mistakes, wins and repo knowledge so
> every future session starts smarter (Golden Rule 5b). ALWAYS include this
> file in the delivery zip. Written in English (user request).
> Last updated: 2027-01-01 (Session 77 — S77: The Kit: the death always explodes and the real body waits
> hidden for a 10 s continue (corpse kept), the pistol on left click too, impact area +50 %, Save & Load reworked
> (1 s cast, 5 s to move, for ever until death, 3 loads in LMS then the X like Sally's shield share), revive with
> 2.5 s i-frames + 30 % speed on the real speed ledger, anti-camp (4 s untrackable + stun / knockback of the campers),
> the PursuitCore stun ragdoll, Kolossos blocking the charged shot and Dante's moves (never the pistol) and grabbing
> the proxy characters (Kit limp), the decoy ignoring The Kit. Lessons: extend a window past an existing timer and
> own its effect; replace a revival bonus instead of fighting it; a guard that is right for the first call and wrong
> for the second; never hook a ragdoll into a path without an end; five small harness traps. 676 checks. See the
> SESSION 77 section at the end.
> Previous (2027-01-01, Session 76 — S76: The Kit: client bullets with server validation and damage,
> free aim, real shiftlock while firing, retro animations + retro turn, a fall that never drops, the beta
> Save & Load on top of the real TD death flow, a death explosion with network ownership, the anti-ragdoll
> rewritten. Lessons: network ownership of parts near a player; validate-don't-trust protocols and their three
> traps; the TD death flow's only revive door and its two traps; Luau `and` / `or` evaluation order; re-wiring
> hazards; seven mock gaps. 484 checks. See the SESSION 76 section at the end.
> Previous (2026-12-31, Session 73 — six owner tasks: lighter afterimages, debug monitors off
> behind a constant, stun sound, blade glow, portrait lowered, Cream's new per-client effect tied to the
> strong-phase tag. 457-check bench. Lessons: clone less instead of optimising writes; a switch is better
> than a delete; tie a visual to the state that already replicates; the mock must copy Roblox semantics
> (Destroy clears Parent, Clone re-points PrimaryPart) or the test lies. Previous (Session 72 — eleven owner tasks: a speed ledger where boosts are
> multipliers with expiry and the raw speed is never written (Sally's permanent speed came from
> hand-written restores crossing an additive hit slow); Dante's slope camera shake was a snap
> threshold in a height filter; the iframe glow is outline only; GER wiped its history after each
> rewind. 14 files, 424-check bench. Lessons: separate the boost from the base instead of restoring;
> a dead band plus a snap threshold is a sawtooth under constant motion; three Explore agents in
> parallel located camera / glow / GER in one pass. Previous (Session 71 — four owner tasks: the EXE's hits now wear SHIELD -> EVASION ->
> temporal -> health (nine copies of the chain reordered); Amy Prime's counter lost its impact message
> to the 0.03 s remote throttle whenever the EXE was already inside the radius ("a veces sí, a veces
> no"); the Stand panel is owner-only (Studio bypass and mobile button closed); Dante's asset ids
> extracted from the PursuitCore dump. 7 code files, 252-check bench, red on the old tree. Lessons: an
> intermittent failure is a gate between two messages; find every copy of a chain by its data member;
> key a whitelist on the argument it really filters. Previous (Session 70 — Sally Specter: the ability
> router never remapped `sallyspect`,
> so Sally's kit was never wired ("Nativa sin cablear" on F/E/Q); tactical slots read Sally's loadout keys;
> the server called a `playShieldSound` that never existed. 3 files, 172-check mock bench, red on the old
> tree. Lessons: comments are claims not facts; enumerate slots by mechanism; read the data behind a broken
> lookup before fixing it. Previous (Session 69 — six owner tasks on clean code: options hub lock, Final
> Escape zone jump, Kolossos laugh, selection wrap, 7 performance/leak fixes; 480 checks green;
> two repo scripts found not compiling. Earlier (Session 65) (Session 64 — S64: GER — the EXE's spindash
> was invisible to GER (the `spindash` tag was listed by every detector but
> set by nobody; `spindashBoost` is a CLIENT instance) and GER's immunity
> were two shared tags that ~15 systems strip, with a damage engine that only
> protected EXEs → Amy damaged "with GER active". Fix: server `spindash`
> tag + the counter ends the server-side spindash; a dedicated `GERShield`
> attribute with a tag guardian (`StandPowers.applyGerShield/clearGerShield`)
> enforced centrally in `stunning` (+ hitReg + the 4 direct gates of
> others.luau); GER lifecycle (round reset, respawn, protected target,
> never against the owner, anti-loop cooldown, fixed `game.abilities.others`
> path). New lessons: a protection made of SHARED tags is stripped by every
> other system's cleanup — give it its own marker and enforce it in the
> central engine; for every tag/object a detector lists, grep the WRITER and
> remember client-created instances never reach the server; per-character
> state must be re-applied on respawn or reset per round; never let a
> protection system act on its own owner; build the bench so it FAILS on the
> old tree (37 failures) before trusting its green (121/121). Also the
> honest answer on recoding the decompiled client (125 files / 21,575 lines,
> incrementally). Previous (Session 63 — S63: the round ended at the
> illusion's 0: the round-end check (health ≤ 0 AND blood ≤ 0 → dead tag +
> round over) forgot that a fresh survivor's blood STARTS at 0, so the fake
> bar ended the round and really killed Amy (her respawn). One condition now
> honours the KCPhantom illusion mark. New lesson: check the INITIAL value of
> every value a safety argument depends on — "blood stays > 0" was false from
> the first second of the round. 203 checks. Previous (Session 62 — S62: the
> fake bar downs Amy on her
> OWN screen — the client-side downed system listens to her scoreboard health
> and downs her locally; the phantom now marks the scoreboard folder and both
> client listeners honour it; three server entry points guarded; flag cleared
> before the bar restore). New lesson: enumerate the readers of a shared
> value on BOTH sides of the network before trusting a guard — the killer was
> in the client tree. 196 checks. Previous (Session 61 — S61: stand fixes after the owner
> tested S60: believable phantom (the TD's own blood FX + the rig's hurt
> sound + a 4 s hit-iframe + a death cue at fake 0, Amy never really dies),
> the laggy clone replaced by a server-driven 30 Hz delta mirror, and the GER
> rewind that hung forever because the cooldown module was looked up on an
> invented path (the real one is ServerScriptService.modules — the test tree
> had "fixed" the wrong path, hiding the bug). New lessons: check how the repo
> itself requires a module and build the test world with the REAL layout; a
> mock that patches a wrong path hides the bug; guard every entry point that
> can kill and tell the owner which file is life-critical; count replication
> writes before rewriting architecture; illusions must reuse the game's own FX
> language. 182 checks. Previous (Session 60 — S60: stand system rework. New
> shared engine `StandPowers.luau` for the shared stands and Amy Prime's
> powers: owner-only control, panel with options, total The World (frozen
> attacker lands nothing, stuns held, timer and cooldowns paused, sounds and
> particles, music exempt), King Crimson "nota falsa" (phantom hook in the
> engine, shown bar, fallen ghost, downed guard), GER counter (reflect,
> pierces anti-stun / i-frames) and full rewind (positions, bars, cooldowns,
> stuns, objects), Sticky Chaos v2. New lessons: ask when a spec has several
> readings (after investigating); one engine for copy-pasted paths; delayed
> "ends" need a generation; Luau functions are not tables; grep every listener
> before writing an illusion into a shared value; a rewind must not undo what
> is applied after it; `H.frames` for Heartbeat code. 478 checks. Previous
> (Session 59 — S59: EXE iframe V3 + EXE stun cry.
> One code file (`Server/game/stunning.luau`): the EXE 'stunned' cry played
> only without knockback (almost every ability pushes → silent EXE) → now on
> every new EXE stun; the iframe split in two layers — REAL iframes = tags
> `iframes`/`invincibility` (nothing enters, RED Highlight, priority, API
> `GrantExeIframes`) and ANTI-STUN = the kneeling window + 4 s standing
> (damage in, stun out, GOLD Highlight); one self-updating Highlight per
> EXE driven by attribute/tag/death signals. New lessons: a feedback cue
> gated on one call shape goes silent when the common shape differs; split a
> "blocks everything" gate into layers and place each one before/after the
> damage block on purpose; check the test WORLD (mode rules, alive count,
> timeline) before "fixing" code for a failing integration test; rewrite the
> old vocabulary of a system when its semantics change; decide explicitly
> whether documented owner carve-outs (admins always pass) extend to a new
> layer. 304 checks on the real sources, proven against the old code.
> Previous (Session 58 — S58: Dante buff — animation
> TAGS on the rig (preparar / lanzar / hit held while the tag exists), the
> Wingbeat bounce predicted on the client (the server round trip could not
> fit a 0.27 s flight), the wall push cut so Dante falls, damage 13..35 /
> 21..47 (LMS 40 / 40..85) through ApplyStun, the +5 % / +10 % speed passive
> on the TD speedBoost system with a per-character cap, isRunning no longer
> written, camera impulse, cooldown cuts + 25 % refund, aim +3 s. New
> lessons: measure the time budget of every round trip; a constant-velocity
> constraint needs an escape hatch for blocked axes; never fight the system
> that owns a state (same-value SetAttribute fires nothing); read what a
> whitelist switches off before joining it; `and nil or`; my output can
> still degenerate at the end of a long Write; a lost cache section. 215
> checks on the real sources, proven against the old code. Previous (Session
> 57, steps): S57: Dante "stuck on small
> steps / moves weird" finally traced: the ENGINE forces CanCollide=true
> every frame on every Humanoid's torso/head/root (the S49 Stepped sweep
> could never win) → collision group for the rig body; and the proxy HRP's
> base sat at 1.68 while the visible legs are 2.68 → the invisible root is
> shortened to the rig root's height so HipHeight = the real hip (2.2), same
> mass. New lessons: a test DESIGN can expose a logic bug before any code
> runs (my step scanner detected walls, not steps); verify every CACHE claim
> against the repo (the S55 harness was never committed); never leave a
> half-written test file unreviewed. Previous: Session 56 — S56: Dante arms (a SHARED animation
> track inherited the highest priority of its states: idle ran at Action and
> tied with the ability layer — rule: shared track = lowest priority, layers
> strictly above every base state), still-camera height stabiliser, Trophy
> V2.5 (carried trophies had mass and collision; the Roblox backpack is
> hidden so saved cards were invisible; statues were in no list; 2 mini
> slots), lobby no-collide for every rig. New lessons: verify a "regression"
> against the LAST unchanged file before theorising; a mock's own caches can
> manufacture failures; machine-check line numbers (caught 12 wrong ones).
> Previous: Session 55 — S55: Dante FIX 5 (1-frame poses
> play as a layer over the base: the three previous fixes all gated on
> `track.Length`, which is 0 for a one-keyframe animation; the parallel
> chat's FIX 6 idea of an engine-side loop on exclusive sustained tracks is
> kept), the LMS buff (Quick Swing 2.5 s / Wingbeat 4.5 s), and Trophy
> Control + GUIHub + the six skin selectors rebuilt on one design system.
> New lessons: the kit bugs the strict mock caught in my own code, the hub ↔
> Trophy reopen bug that only an integration test could see, a
> `WaitForChild` hang that froze a GUI, mock fixes, a parallel chat on the
> same files. The test harness now lives in the repo
> (`tools/s55_harness/run_all.sh` = 1 147 checks). Previous: Session 54 —
> DANTE PART 2 shipped (5th round FIX 5 + FIX 6 notes by the parallel
> chat): both
> PursuitCore skills ported onto TD systems + Hurtbox → TD `collision`;
> 321-check behaviour bench on the real sources; new lessons on mocks,
> idempotent validators and engine fallbacks. FIX 1 the same day: the first
> zip shipped a DEAD wiring (found by the owner's screenshot) — lessons below.
> FIX 2 + FIX 3 after her second report (idle → pose T; Wingbeat dead in
> 0.07 s) — more lessons below. FIX 4 after her third report (prepare played
> as idle; hit never played / never held) — more lessons below. FIX 5 =
> ARMA-HITBOX (her 4th request: the quick attack's hitbox now also uses her
> weapon) — notes below. FIX 6 after her 5th report + rig card (1-frame looped
> poses: Length-0 tracks are valid; hold them engine-side) — notes below.
> Previous: Session 45 — 3rd
> jump report was a FALSE ALARM: screenshots ran v4/S43, the S44 zip was
> never installed; S45 = same fix + visible builds + cross install
> validation).

---

## GOLDEN RULES (from user, 2026-11-30, reconfirmed 2026-12-27 — NEVER violate)

1. **Always fetch the repo on every query**, no matter what, to keep the
   internal map fresh. Never work from memory of a previous session's clone.
2. **The delivery zip contains ONLY modified/created files** — never intact
   files. (Cache + learning files are ALWAYS included: they are "created"
   every session.)
3. **Only re-analyze files that were really edited recently** (user side) or,
   in some cases, only the files I previously modified before pulling.
   Do not waste effort re-reading untouched code.
4. **Investigate completely and keep a registry file** of the work done so
   future chats know what each thing does.
5. **Maintain CACHE.md** (repo knowledge cache, in English) at all times —
   the security net both for new chats and to never lose context. Update it
   obligatorily every session.
5b. **Write everything learned into LEARNING.md** — successes AND errors, as
    a memory/learning mode, always improving.
6. **Verify 100%**: test and test again until fully sure the code works.
   Be extremely careful with files I modified: check they open without errors
   and don't break at runtime. Always self-check modified files.

## SESSION LOG

### History sessions 1-38 (RECOVERED from git after the user's rollback — commit `cd2a5d9` deleted all docs; recover with `git show cd2a5d9^:LEARNING.md`, `git show cd2a5d9^:GUIA_SESION*.md`, `git show cd2a5d9^:CACHE.md`)

- **S1**: DiagnosticoEscudo removal (later re-appeared due to rollback).
- **S2**: Golden rules established; hitbox audit (7 findings); docs created.
- **S3**: Chaos Emeralds deep-dive (system DORMANT — ENABLE_ROOM_MECHANIC
  =false; E1 remote-validation exploit, E2 counter not reset, E3 no client
  firer in repo).
- **S4-7**: Emerald V4→V6 fix cycle; user applied V5/V6.
- **S8**: PursuitCore dump analysis (`upload/nucleo.rar`, 485 .luau, 31
  server stubs). KEY: PursuitCore = OTHER game ("Terminators vs Users"),
  porting DATA from it. Architecture contrast: remotes {Controller,
  MakeHitbox, DealDamage, LocalVisual...}, state via `Character.Stats.*`
  values (NO CollectionService tags). Client-authoritative damage in dump.
- **S9-11**: PursuitCore bridge design + first Dante build (proxy
  architecture: avatar = invisible physics proxy, nested rig = visible body
  welded; RigConverter bypass via `pursuitStandard.prepareProxy`; Dante
  moves from copied InputControl).
- **S12-19**: Iterations ("Dante no se selecciona" fix, bulletproof install,
  live diagnosis...). User's Studio data was reset at S20 ("lugar perdió
  todo lo pegado") → GUIA_REINSTALACION.md rebuilt everything.
- **S20-36**: "Mundo B" architecture (pursuitBridge.luau, pursuitWorld
  registry), guards R6/R15, movement guard, fixes S17 (headRotation,
  mechanics, playerSounds).
- **S37-38 (DANTE NATIVO TD)**: native attempt — abilityBasics/dante/
  {init, quickSwing, wingbeat}, Server/game/abilities/dante.luau,
  danteAnimator.server.luau, DanteJumpDiag. **Ended debugging the
  jump-wedge-on-slopes bug** (HipHeight 2.1875 regression + runtime
  collision re-enables + TD friction 2.0 on "leg" parts + JumpPower zeroed
  by stuns). S38c v4 shipped morphs v4 (HipHeight 1.75 pinned, collision
  revert, JumpPower guardian) + default.luau FIRMA-C fix. **User then
  rolled back EVERYTHING (commit `cd2a5d9` "ok", 2026-12-27)** including
  all docs/caches → clean restart.

### Session 39 (2026-12-27) — THIS SESSION: full sweep + cache rebuild

- User request: Part 1 of "include Dante as a selectable character in TD" =
  full sweep/recognition of ALL files + list of what each one represents +
  rebuild the cache/learning files (in English) after the rollback.
- Fresh clone done (rule 1). 458 files mapped via 6 parallel explore agents
  (ReplicatedStorage, StarterGui core, StarterGui abilities, Server core,
  Server misc, Workspace+Client) + personal verification of critical facts.
- **Discoveries**: (a) Dante NOT integrated at HEAD (0 code matches;
  characters/dante/Animate = 2-line stub); (b) the ENTIRE previous Dante
  work is recoverable in git history (see CACHE.md §9 for exact commands);
  (c) the rollback also deleted the old CACHE.md/LEARNING.md — this session
  regenerates both from the sweep + recovered history; (d) repo counts:
  Client 14, ReplicatedStorage 41, Server 175, StarterGui 200, Workspace 28.
- Deliverables: rebuilt CACHE.md (complete 458-file map + systems + Dante
  section + bugs) + this LEARNING.md, both zipped (only created files).

## TECHNICAL KNOWLEDGE ACQUIRED (cumulative)

- Repo = Rojo-style Luau source ("GuardiaSoulHub", Sonic.EXE TD survival).
  Services mapped by top folder NAME; no default.project.json at HEAD.
  Only scripts versioned — rigs/GUIs/ServerStorage assets live Studio-side.
- Character pipeline: selection UI → `remotes.morphs:FireServer(name)` →
  morphs.server.luau clones `ServerStorage.characters.<name>` (Workspace/
  characters moved there at boot) → tags + displayPlayers + hitboxes →
  RigConverter (R15) → rounds teleports. Full checklist in CACHE.md §8.
- TD has NO per-rig Stats folder (that is PursuitCore). TD state =
  CollectionService tags + PlayerGui.stats attributes + displayPlayers
  cooldown NumberValues. Dante's PursuitCore Stats (WalkSpeed/RunSpeed/
  Sprinting/StunTime/IFrames/Cooldowns.Wingbeat) must be ADAPTED, not pasted.
- Hitbox naming in TD: `hitbox`, `collision`, `blockHitbox`,
  `<ability>Hitbox` — never "hurtbox". Damage chain evasion→shield→
  temporal→health via stunning.ApplyStun.
- Wing flight: TD tag `flying` (used by tailsdoll fly + others.luau);
  DoomWings engine (Client/LocalScript.client.luau) animates wings
  automatically from tags `flying`/`gliding` or attr `IsSuperForm`.
- Speed system: server dataStorage.speedsBoosts {speed, tag} + client
  copy; applied through gui.changePlayerStats; anticheat caps (movement.luau
  client, gui.luau + movementGuard server); grace tags acTpGrace/acPhysGrace.
- Cooldowns: `modules/cooldowns.createCooldown(player, "<char><Ability>
  Cooldown", seconds)` → NumberValue in displayPlayers.<player>.cooldowns
  (auto-replicates for HUD); global kill-switch attr `workspace.NoCd`.
- Per-EXE speed caps: sonicexe 45, tailsdoll 43, kolossos 41, sallytrue 41,
  generic exe 39; base walk 16 / run 30.
- Ability UI: ContextActionService priority 2001 for ability buttons,
  2002-2005 sub-binds, 3000 selection; mobile buttons cloned from
  abilityTemplate via mobileButtons.createMobileButton.
- Owner gating convention: `player.Name ~= "AmyRose_Dm0" and not IsStudio
  → script:Destroy()`. Owner UserId 9052988857. Keep it when touching
  owner GUIs.
- morphs.server.luau has a case-insensitive fallback for character models,
  but keep all keys lowercase ("dante") everywhere.

## MISTAKES / ERRORS TO AVOID (accumulated)

- Don't run broad ripgrep over the repo root without excluding binary
  archives (zip/rar) — 120s timeout hang (S2, hit again in S39 — the
  awk-pipe over `rg --files` also timed out; write file lists to /tmp first).
- Don't confuse the diagnostics: DiagnosticoEscudo (shield, temp),
  HitboxDebugger (hitboxes, disabled), SoulLog (logging, temp).
- Don't rely on GitHub API from sandbox (rate limit) — clone instead.
- A fresh clone WIPES previous session's docs/ in the sandbox — regenerate
  CACHE/LEARNING each session (or recover from git history: the user now
  commits... actually the user DELETED the docs; assume they may or may not
  be on GitHub — always check `ls` + `git log` first).
- The Edit/MultiEdit tool EXPANDS TABS to 8 spaces across the WHOLE file
  when the target is tab-indented (S11). FIX: apply edits with a Python
  script using \t strings; `git diff -w` to see the real change. TD files
  are mostly space-indented but morphs.server.luau history had tabs.
- MultiEdit "atomic" is not fully trustworthy — after a failed MultiEdit,
  verify per-edit state before retrying (S11).
- Bash output DISPLAY eats `[<letter>` sequences (ANSI-like) — never trust
  displayed output for bracket-sensitive verification; assert from Python
  reading the file (S11).
- FindFirstChild case sensitivity caused a real bug hunt in the past —
  prefer exact lowercase names.
- Scripts CANNOT set .Source at runtime — ship stubs as real files (S11).
- cat >> heredoc appends cleanly; prefer append/Python for tab-sensitive
  files (S11).
- Never suggest pushing with credentials; always deliver patch/zip or
  GitHub-UI instructions.
- **Dante-specific (from S37-38, do not repeat)**: do not let the morph
  apply ×1.25 ScaleTo to Dante (TD does it on OM maps); do not leave TD
  friction/collision on rig "leg" parts; HipHeight 1.75 was the working
  value; stuns zero JumpPower server-side (needs guardian/restore).
  The proxy approach accumulated unfixable slope-jump physics — consider
  native morph; ASK THE USER which architecture they want before building.

## PENDING / NEXT POSSIBLE TASKS

- [x] **Dante Part 1 — DONE (Session 40)**: character selectable, R15 rig
  proxy-welded + anti-R15 bypass + movement debug (client HUD + server
  mirror). Architecture + HipHeight math + studio TODOs in CACHE §12.
- [ ] **Part 2 — Dante abilities**: Quick Swing + Wingbeat (recovered
  blueprints in git history `git show cd2a5d9^:...`, see CACHE §9/§12.6),
  characterInfo icons, ability icons/anims, wingbeat monitors in the debug.
- [ ] Verify next session: did the user apply the S40 zip? Did Dante morph
  correctly in Studio (check [MORPHS][DANTE] print + [DANTE-DEBUG] logs)?
  Was the "dante dummy" preview created? Any defase alerts to triage?
- [ ] Ask user: recover the old GUIA_SESION docs into repo or keep history-
  only? (Rolled back with everything else.)
- [ ] Bugs worth flagging to user (CACHE §10): StandShareSystem syntax
  errors, duplicate expressions handler, incomplete character tag lists in
  rounds/actions (matters for ANY new character incl. Dante), texts/init
  HorrorLMS corruption, modPanelOLD Firebase secret exposure.
- [ ] Verify next session: whether user applied this zip (CACHE/LEARNING on
  GitHub or not — check after fetch).

### Session 40 (2026-12-28) — DANTE PART 1: character + anti-R15 bypass + debug

- User request: add Dante "1 el personaje como tal" (the character itself,
  ONLY the character — abilities are Part 2), R15 body must survive the
  anti-rig-15 patch, plus a special debug for ALL his movement types to
  monitor desyncs ("defases") and where errors generate.
- **Architecture decision (critical for future sessions)**: character swap
  is IMPOSSIBLE in this codebase — `animator/init.luau` (and the whole TD
  client) binds to `player.Character` captured at join; swapping the
  character orphans the client systems. Dante = proxy-welded rig: child
  model "DanteRig" welded HRP-to-HRP inside the avatar, rig Humanoid forced
  to Physics (puppet), proxy keeps physics. NOT the S37-38 proxy: HipHeight
  is computed per proxy rig type (feetOffset = rigHip.HipHeight +
  rigRoot.Size.Y/2; R6 −3.0, R15 −root half), never scaled on OM maps, no
  friction 2.0 on rig legs, collision auto-revert guards.
- **Anti-R15 patch = RigConverter.server.luau** (destroys R15 parts
  recursively). Bypass = tag "dante" OR attribute DanteRigAttached OR child
  "DanteRig"; excludes the rig subtree from both destroy loops + the
  Heartbeat transparency enforcer, and preserves morphs' HipHeight.
- **Animate strategy**: new script "DanteAnimate" (name-marked, NOT
  attribute-marked — Rojo cannot set instance attributes on synced scripts
  without meta.json tricks) cloned into the rig by the morph; the dump's
  original Animate is preserved renamed "Animate_Drawers" as the ID source
  (4 drawer formats supported); DEFAULT_IDS are the 9 spec anims so it
  works even with zero drawers. Publishes rig.DanteAnimState for the debug.
- Debug system delivered: client DanteMovementDebug (HUD panel F8,
  stuck/wedge + JUMP_BLOCKED + weld-offset + anim-vs-movement defase +
  anti-R15 strike signatures SIZE SHRINK/RIGBUFFER ABDUCTION) + server
  DanteDebug mirror (reverts+logs CanCollide re-enables with full path).
  Kill-switch: workspace:SetAttribute("DanteDebug", false).
- Tag ordering bug caught in self-review: never AddTag before rig
  validation — an early return would leave the player tagged-morphed with
  no body ("dante fantasma"). Tags go after validation; safe because the
  morph handler is synchronous and RigConverter only wakes 0.3s later.
- Found + fixed latent bugs along the way: selection v67 height table was
  missing "lilac" (Vector3.new(0, nil, 0) crash on lilac preview — also
  guarded now for ANY missing dummy via FindFirstChild+skip instead of
  hanging WaitForChild); rounds CHARACTER_NAMES had "amylegacy" twice.
- Placeholders to replace later: characterIcons.dante + 3 iconStats tables
  reuse Amy values; land/grabbed/stunned/hallucinating anims use game
  generics (spec has no Dante art for those states).
- Studio TODO told to user: rig must live in Workspace.characters (Model
  "Dante"/"dante" with Humanoid, or container with StarterCharacter);
  "dante dummy" in ReplicatedStorage.dummies.selection recommended for the
  preview (now non-fatal if missing).

### Session 41 (2026-12-28) — "dice 1.7!! y el cuerpo de Dante es 2.2"

- User showed debug screenshots: panel HipHeight 1.700 (body spec 2.2),
  "Rig offset: SIN RIG", "Anim: -", JUMP_BLOCKED velY=-0.0 and
  ATASCADO/WEDGE on a 75.7° Pavement slope. Dante was in-game and
  selectable (S40 selection fix works — user played him).
- **Root causes**: (1) the panel showed only the PROXY's HipHeight (correct
  at 1.7: rig Hip 2.2 + rig HRP 1.0/2 = pies 2.7 → R15 proxy 2.7−1.0=1.7)
  with no rig column → looked like the body was wrong; (2) REAL BUG: the
  "dante" tag is added BEFORE the rig is parented, tag signals fire
  synchronously → v1 monitor bound with rig=nil → "SIN RIG"/"Anim: -"
  forever + wrong baseline (pre-morph avatar Hip); (3) 75.7° is a wall —
  engine blocks walk/jump there, NOT a Dante bug.
- Fixes: client debug v2 (async rig binding, baseline via attribute, panel
  rows Cuerpo/Hip proxy/Pies, slope classification >=60 PARED / <45 BUG,
  CUERPO ALTERADO + DEFASE GROUNDING alerts, FORMULA log), server debug v2
  (same formula + Hip watchers), morphs R6 branch feetOffset−1.0 (was −3.0,
  latent 2-stud sink), new attribute DanteRigHipSpec.
- **LESSONS**: (a) when two HipHeights exist (proxy vs rig), a debug panel
  must show BOTH + the formula linking them — a single unexplained number
  reads as a bug report; (b) CollectionService tag signals fire
  synchronously inside AddTag — never bind child instances at tag time if
  they are added later in the same handler (bind async with a poll/wait);
  (c) R6 HipHeight = ground→Torso BOTTOM (HRP center = Hip+1.0), R15 =
  ground→HRP BOTTOM (center = Hip+root/2) — do not reuse R6 constants;
  (d) slope-stuck alerts need classification: >=60° walls are engine
  behavior, real cradle bugs are <45°; (e) Edit tool tab-expansion hit
  AGAIN after a Write (S11) — fixed with the 8-spaces→tab script
  (scripts/fix_tabs_debug.py), keep using Python for tab files.
- The Edit/MultiEdit tool EXPANDS TABS note stays current; also new: the
  Write tool preserves tabs fine, but any subsequent Edit on that file
  re-expands EVERYTHING — convert back immediately (each tab = 8 spaces).

### Session 42 (2026-12-28) — "no entra en estado de correr; camina lento"

- User report: Dante never enters run on Shift/button, walk AND run both
  slow with no difference, jump fine. Panel: "Velocidad: 1.2 / Objetivo:
  1.3 (walk)". He also confirmed the RIG_STATE_HIJACK "salió de psi"
  warnings were just jumping (normal).
- **Root cause (code-verified)**: the game's morphed wiring
  (animator/init.luau) hangs FOREVER at playerSounds.setPlayerSounds ->
  character:WaitForChild("leg1")/("leg2") — parts only TD dummy morphs
  have. Everything after line 161 never ran for Dante: sprint binding
  (setRunningMechanic), movement-attribute listeners, speed attributes,
  run FOV, shortcuts. The 1.3 walk speed was a STALE PlayerGui stats
  leftover (survives respawns; slow chains + partial math.lerp heals
  produce decimals) applied by animator line 65 BEFORE the hang point;
  other characters get corrected in seconds by the wired listeners +
  server sanitizer, Dante never did because the handler was hung.
- **Fixes (S42)**: morphs creates leg1/leg2 sentinel Parts (invisible,
  welded to proxy HRP, with the legN.shoe.effectN.fire/.sparks TD
  structure) + normalizes PlayerGui stats BEFORE AddTag (walk 16 / run
  30 / canRun/canMove/canJump) + forces proxy WalkSpeed 16 at spawn;
  client debug v3 adds an always-on stats guardian (walk<10 heals to 16
  after 2s, mirrors the game's own policy), a fallback sprint (binds
  LeftShift/L2 with the TD's hold/toggle logic ONLY if the game's own
  wiring is absent — detector: hud "run" button frame), the
  isRunning->proxy mirror, a jump-aware RIG_STATE whitelist (jump states
  are silent now), a robust rig-root search (direct/recursive/
  PrimaryPart + retry) and two new panel rows (Flujo TD, Stats); server
  debug v3 mirrors the whitelist and adds the stats/WalkSpeed guardian
  every 2s + a missing-legs alert.
- **LESSONS**: (a) a character that does not use the game's dummy rig
  must still provide EVERY part that shared client flows WaitForChild —
  one missing part silently disables whole subsystems (sprint, ladders,
  FOV) with NO error in the console: a hang looks like "the button does
  nothing"; (b) PlayerGui stats SURVIVE respawns — normalize per-spec at
  morph time, BEFORE the tags (tag replication is the client's starting
  gun — animator/init reads stats on the very first line); (c) when
  replicating game logic as a fallback, mirror the guards (canRun/
  canMove/isDowned/isDead/isStunned/Climbing) and keep writes idempotent
  so double-wiring with the real system is harmless; (d) "estado raro"
  alerts need a whitelist of legitimate transitions (jumping!) or users
  drown in false positives and stop trusting the tool; (e) lupa
  (Python-Lua bridge) + Roblox mocks lets me RUN extracted functions
  from the repo (createDanteCompatLeg executed with mock Instance/
  CFrame/WeldConstraint) — 49-check test suite in scripts/test_s42.py;
  (f) cross-bridge identity comparisons (Python table vs Lua table) fail
  with == — compare inside Lua with a same(a,b) helper.
- Files touched this session: Server/game/morphs.server.luau,
  StarterGui/client/DanteMovementDebug.client.luau (v3),
  Server/game/misc/DanteDebug.server.luau (v3). Shared TD files
  (playerSounds, animator, movement) NOT touched on purpose — the fix
  makes Dante structurally compatible instead of patching shared code.

### Session 43 (2026-12-28) — "vuelve otra vez el error de no poder saltar (jump_blocked)"

- User report: S42 mobility fix works ("Perfecto ya la movilidad se arreglo")
  but jump broke again — debug shows JUMP_BLOCKED velY=-0.0 with state
  Running→Jumping, floor Wood, slope 75.7°.
- **Root cause (code-verified, 3 parts)**:
  (1) TD's jump restore is CLIENT-ONLY and attribute-driven: stunning.luau
  (server) zeroes humanoid.JumpPower on stun + removeStunEffects restores
  NOTHING (only AutoRotate); the ONLY restorer is animator/movement.luau:177
  `JumpPower = stats.jumpPower` (NO `or 63` fallback on that line) fired by
  the stats.isStunned=false mirror (animator/shortcuts.luau) — a chain that
  only binds AFTER the playerSounds hang point, i.e. only for Dante AFTER
  S42's compat legs. Pre-S42 the chain never bound (accidental protection);
  post-S42 it binds, but ANY break/miss (nil jumpPower attr from an older
  morph version, stale isStunned=true, a red error between animator lines
  162-190) leaves JumpPower=0 FOREVER = "camina pero no salta" (velY=-0.0
  while the Jumping state DOES transition).
  (2) My debug's slope raycast had NO RaycastParams — it hit Dante's own rig
  tail/body → constant ~75.7° on EVERY map (Pavement S41, Wood S43) → the
  "PARED casi vertical, NO es bug de Dante" S41 diagnosis was an ARTIFACT;
  the real cause (JumpPower 0) was hidden inside the same alert.
  (3) morphs' stats normalization set walk/run/canRun/canMove/canJump but NOT
  stats.jumpPower, and never cleared stale isStunned/isDowned/isDead (PlayerGui
  stats survive respawns — a stale true freezes the client heal heartbeat).
- **Fixes (S43)**: morphs now sets stats.jumpPower=60 when missing/<=0 (60/75
  on OM maps comes from the game's own morph tail, which runs for Dante too),
  clears stale isStunned/isDowned/isDead→false before AddTag, and pins proxy
  UseJumpPower/JumpPower=60 at attach (step [9]); DanteDebug.server v4 adds
  the JUMP-GUARDIAN to the 2s loop (heals JumpPower→stats.jumpPower when <=0
  unless stunned/downed/dead/grabbed/trophyGrabbed/SuperForm/canJump=false;
  also normalizes stats.jumpPower); DanteMovementDebug.client v4 fixes BOTH
  slope raycasts with FilterDescendantsInstances={character} (Exclude), adds
  client-side jump auto-heal (at jump request + 10Hz guardian, same guards),
  reports JumpPower+stats.jumpPower inside JUMP_BLOCKED, adds the panel row
  "Salto" (14 rows, height 305) and trophyGrabbed to all isFrozen copies.
- **Respected legit zeroers**: stunning.luau (tag+BoolValue "stunned"),
  GrabServer (tag trophyGrabbed, self-restores via Grab_OrigJumpPower),
  ChaosEmeralds super cutscene (IsSuperForm attr / "Super" tag, restores 75
  itself), downed/dead/ragdolled tags, stats.canJump=false.
- **LESSONS**: (a) a game where the SERVER can zero a stat but only the
  CLIENT restores it is a trap for ANY custom-rig character — the custom
  rig is the most likely to break the client chain, so ship a SERVER-side
  guardian for every stat the game zero-checks; (b) a diagnostic raycast
  MUST exclude the subject's own body (RaycastParams FilterDescendants) or
  the number it prints is fiction — the SAME 75.7° on different materials
  was the tell; (c) when an alert bundles several signals (velY + slope),
  print the primary suspected stat too (JumpPower) or the alert MISLEADS
  (S41 misdiagnosis: "wall" instead of "JumpPower 0"); (d) lupa: locals
  defined in one execute() do NOT persist to the next chunk — make mock
  helpers global, and iterate returned Lua tables by 1-based index (list()
  yields keys); (e) the S42 test suite's panel-geometry assertion had to be
  versioned (286→305) — assert on BEHAVIOR + a range, not one literal, when
  the doc evolves by design.
- Files touched this session: Server/game/morphs.server.luau,
  Server/game/misc/DanteDebug.server.luau (v4),
  StarterGui/client/DanteMovementDebug.client.luau (v4). Shared TD files
  NOT touched on purpose (structural Dante-side fix, same policy as S42).
  Tests: scripts/test_s43.py (42 checks) + scripts/test_s42.py updated
  (49 checks green, no regressions).

### Session 44 (2026-12-28) — "vez lo sabía": S43 theory disproved by user screenshot → the RIG Humanoid pin

- User (post-S43, debug v4 live): jump STILL blocked; screenshot shows
  the Running→Jumping transition + "JUMP_BLOCKED velY=-0.0 (JumpPower
  60.0, stats.jumpPower 60, estado Jumping, suelo Grass, pendiente
  0.0)" — JumpPower was ALIVE, so the S43 root cause was only a
  secondary hole.
- **Real root cause**: DanteRig's own Humanoid is welded into the
  player's avatar assembly; the assembly is CLIENT-simulated, so the
  server's ChangeState(Physics)+guard (morphs [4]) does NOT stick —
  client-side the rig Humanoid runs its own machine (Running while
  grounded) and its stand force pins the shared assembly's Y: walk/run
  fine, jump impulse cancelled, velY ~-0.0 with state=Jumping. The
  classic "second humanoid: can walk, can't jump".
- **The confession was in my own S42 code**: S41's debug alerted
  RIG_STATE_HIJACK when the rig Humanoid left Physics (the user's "sali
  de psi" was that alert, firing on jumps); S42's rewrite WHITELISTED
  those states as "normal puppet states" to silence alerts instead of
  investigating — the pin went unwatched for two sessions.
- **Fix S44 (Dante-only, 3 files)**: (1) CLIENT-side neutralization of
  the rig Humanoid in bindRig (disable the stand/jump states +
  ChangeState(Physics) + guard — on the CLIENT, where the simulation
  actually lives); (2) morphs: the same disables server-side +
  JumpHeight 8.5 at attach; (3) a physical JUMP RESCUE in the client
  monitor (velY<15 at 0.15s with no legit freeze → apply the impulse
  manually; "RESCATE INSUFICIENTE" follow-up with UseJumpPower/
  JumpHeight/rig state if a force still pins); UseJumpPower hijack
  guards client+server; panel "Salto" shows UJP/JH/rig state; the
  server monitor logs the jump config at start.
- **LESSONS**: (a) ChangeState/SetStateEnabled from the SERVER do not
  stick on client-simulated characters — control the state machine from
  the machine that owns the physics (the client); (b) NEVER whitelist
  an anomaly alert away — an annoying alert is the bug TALKING (the S42
  whitelist hid the killer for two sessions); (c) a second Humanoid
  inside a welded assembly is a physics tenant: its stand force acts
  on the WHOLE assembly, and "walks but can't jump" is its signature;
  (d) velY EXACTLY ~0 with state=Jumping means NO impulse (or instant
  cancellation), not a weak jump; (e) layer the fix: kill the cause,
  mirror it across the network boundary, rescue the symptom, and LOG
  THE MISSING VARIABLES (UseJumpPower/JumpHeight were never logged
  before S44 — that blind spot cost one full session of misdiagnosis).
- Files touched: Server/game/morphs.server.luau,
  Server/game/misc/DanteDebug.server.luau (v5),
  StarterGui/client/DanteMovementDebug.client.luau (v5). Shared TD
  files NOT touched (same policy as S42/S43). Tests:
  scripts/apply_s44.py (10 marker asserts) + check_luau.py OK x3.

### Session 45 (2026-12-28) — "vez lo sabía" (3rd jump report): the fix was NEVER installed

- User sent NEW console+panel screenshots (22:24-25, Plastic floor, slope 0.0,
  w=13 stats line): JUMP_BLOCKED velY=0.0 with JumpPower 60.0 / stats 60,
  Running→Jumping→Freefall — same symptom as S44's report.
- **Diagnosis (format forensics, code-verified)**: the alert text matches v4
  EXACTLY ("salto pedido pero... JumpPower %.1f al pedirlo, stats.jumpPower
  %s", NO UseJumpPower/JumpHeight/rigHum fields — v5 prints them) and the
  panel "Salto" row shows "60 (spec 60)" (v5 = "60 (spec 60, UJP ok, JH 8.5,
  rig Physics)"). The delivered S44 zip was re-verified byte-identical to
  repo v5 (diff of all 3 files). CONCLUSION: Studio still ran S43/v4 — the
  S44 delivery was never installed; the jump fix never executed once.
- Audited the game's own jump systems while verifying (catalogued, NOT bugs):
  (a) default.luau SetJumpCooldown (wired by init.client.luau:254 at join,
  proxy humanoid): v164 runs on EVERY Jumping event; non-whitelisted rigs
  (dante is NOT in rouge/eggman/cream/tails/shadow/sonic/sally*/vanilla/
  fiona) get the Jumping state disabled at their FIRST jump; EVERY
  character gets a 1.8s no-jump window after each landing (re-enables only
  if stats.canJump). Knockback parts set stats.canJump=false while alive.
  This was NOT the blocker (the Jumping transition DID fire in the
  screenshots) but explains any "can't jump right after landing" report.
  (b) Anti-Ragdoll.client: BodyGyro MaxTorque (9e9, 0, 9e9) on the proxy
  root — Y torque 0 → cannot pin vertical movement; only touches the FIRST
  Humanoid (proxy). Not a culprit.
- **Fix S45 (jump logic UNTOUCHED — install-verification layer)**:
  (1) `SCRIPT_BUILD = "S45"` in all 3 Dante files; (2) panel header
  "DANTE · DEBUG MOVIMIENTO (F8) · S45"; (3) client banner at monitor start
  "BUILD S45 ACTIVO (cliente)..." + cross-check of workspace attributes
  DanteMorphsBuild / DanteDebugSvBuild → alert "INSTALACION INCOMPLETA:
  cliente S45, morphs <nil/viejo>, debug-servidor <nil/viejo>" (nil = that
  file was never replaced); (4) morphs publishes DanteMorphsBuild at boot;
  (5) DanteDebug publishes DanteDebugSvBuild at boot + alerts server-side
  if morphs is stale; (6) jump-rescue message prints the live build
  ("RESCATADO (S45)") instead of a hardcoded session.
- **LESSONS**: (a) BEFORE diagnosing any regression, verify WHICH build the
  user is actually running — output formats ARE version fingerprints (not
  knowing this cost two sessions and a wrong root-cause theory); (b) every
  shipped script MUST stamp its version in user-visible output AND
  cross-validate across the network boundary so mixed installs announce
  themselves; (c) when a user says "se rompió OTRA VEZ", the base rate of
  "the new file never ran" is higher than "the fix was wrong" — test the
  cheap hypothesis first; (d) catalogue the game's own jump systems
  (cooldowns, canJump zeroers) before blaming a custom rig; (e) Python edit
  script + marker asserts (19 green, incl. 7 S44 no-regression) +
  check_luau.py balance = the S44 verification recipe, reused clean.
- Files touched: Server/game/morphs.server.luau (build attr + [S45] attach
  log), Server/game/misc/DanteDebug.server.luau (v6: attr + crosscheck +
  banner), StarterGui/client/DanteMovementDebug.client.luau (v6: SCRIPT_BUILD
  + header + banner + crosscheck + rescue build). S44 jump-fix code paths
  verified intact by marker asserts. Shared TD files still untouched.

## Session 46 — S46: Dante animations (T-pose)

- **BUG**: "Les coloque las animaciones a su datastorage y aun sigue en
  pose T" — the user's FIRST own code edit (commit 53ef24c) put their
  re-uploaded animation ids into `dataTable.animations.dante` of
  StarterGui/client/dataStorage.luau, correctly. Dante still T-posed.
- **ROOT CAUSE**: animation ASSET OWNERSHIP. Roblox only plays animations
  owned by the game's owner; the PursuitCore originals (dump drawers +
  S40 DEFAULT_IDS) belong to ANOTHER owner → LoadAnimation returns a
  track stuck at Length 0 → the rig never animates → T-pose since S40.
  The user's dataStorage edit was right, but DanteAnimate v1 never read
  that table (and the game's animator plays on the invisible proxy).
- **FIX**: DanteAnimate v2 (S46) reads `animations.dante` from the client
  dataStorage module (pcall + 15 s retry + rebuild), priority
  dataStorage > drawers > defaults; per-state candidate lists;
  async Length-0 validation at 2.5 s/6 s with hot-swap to the next live
  candidate; sibling-state fallback chain (never T-pose); new stunned/
  grabbed states; optional `sprintJump = { ID }` key. Defaults replaced
  with the user's own ids. Panel row "Anim" shows the animator build and
  alerts on missing/old (S40) DanteAnimate.
- **LESSONS**: (a) animation ids are OWNER-LOCKED — any ported character
  set will T-pose unless every id is re-uploaded by the game owner;
  (b) `LoadAnimation` on a foreign id does NOT error synchronously — it
  returns a Length-0 track, so "loaded" ≠ "will play": always validate
  `track.Length > 0` after a delay; (c) when the user edits code/data
  themselves (their commit!), FETCH FIRST — origin/main is their live
  game and may contain their intent + my past deliveries (this session:
  adopted their dataStorage and the S41–S45 pushes as the base); (d) the
  S45 tolerant cross-check (files valid from S45 up) keeps stale-file
  detection while allowing per-feature version skew; (e) one-line shared
  guards that copy a file's OWN existing convention (SUPER_IDS `~= 0 and
  X or Y`) are the safest way to protect user data edits (`land = 0`)
  without touching shared behavior.
- **KNOWN LEFTOVERS (by design)**: downed 140045885855455 / crawl
  71615767369070 are still PursuitCore-owned → will be reported MUERTA by
  the validator and replaced by sibling animations until the user
  re-uploads them (documented in GUIA_S46 + console warns). Jump/mobility
  systems untouched and verified byte-identical to origin/main.
- Files touched: Workspace/characters/Dante/DanteAnimate.client.luau
  (full rewrite v2 · S46), StarterGui/client/animator/animationTables.luau
  (land=0 guard ×2), StarterGui/client/dataStorage.luau (user's base +
  note fix), StarterGui/client/DanteMovementDebug.client.luau (v7 · S46).
  Verification: scripts/test_s46.py — 61/61 green (balance + content +
  no-regression vs origin/main).

## Session 47 — S47: pose T DEFINITIVE fix (external animator)

- **BUG**: user reports Dante STILL in T-pose despite "el animate tiene
  info y esta revivido y el datastorage tiene animacion" — panel keeps
  printing "SIN ANIMADOR" every 10 s. So the S46 fix never ran: the user
  "revived" the rig's old dump "Animate" stub and pasted the info THERE.
- **ROOT CAUSE (install fragility, not data)**: (a) morphs.server.luau
  block [2] renames any rig child named "Animate" to "Animate_Drawers"
  and sets Enabled=false — the user's paste was auto-disabled at every
  selection; (b) the panel requires a child named EXACTLY "DanteAnimate"
  (direct child, BaseScript); (c) the S46 guide told the user to paste in
  "ServerStorage.characters.Dante", which does not exist in Studio EDIT
  mode — morphs moves Workspace.characters to ServerStorage only at
  RUNTIME. dataStorage was never the problem.
- **FIX (S47)**: NEW LocalScript `StarterGui/client/DanteAnimator.client.
  luau` — the animator lives OUTSIDE the rig and finds it itself:
  (a) own character via CharacterAdded + CollectionService tag "dante" →
  polls for the child "DanteRig" (morph's clone name, 45 s margin, no
  infinite WaitForChild); (b) selection preview via Workspace.
  DescendantAdded "dante dummy" (LocalScripts do NOT run inside Workspace,
  so the S46 optional dummy-paste advice never worked — now covered).
  Same engine as S46 (dataStorage > drawers > defaults; Length-0 async
  validation with hot swap; sibling fallback; full state machine reading
  ONLY the proxy Humanoid/tags/stats — zero physics writes). Multi-
  session: sessions[rig] driven by ONE global Heartbeat (10 Hz each);
  session.ready gate so half-initialized sessions never tick; broken
  early-exits stop the session (no leaks).
- **COEXISTENCE RULE**: if the rig's internal "DanteAnimate" is a
  LocalScript AND publishes rig.DanteAnimateBuild (S46+ does in its first
  frame) → external STANDS DOWN (never two animators). If it exists
  without a build (S40/broken) or is a server Script → external disables
  it locally and takes over (server-Script animations never replicate to
  the owning client, so they don't count as "working").
- **LESSONS**: (a) NEVER deliver a fix that depends on the user pasting a
  script inside a rig/model in ServerStorage/Workspace — the ONE reliable
  install path for this user is StarterGui > client (proven across S41-S47);
  (b) when a game auto-disables/rename scripts (Animate → Animate_Drawers),
  any user paste INTO that script is destroyed silently — guide text must
  name the EXACT instance type, name, and parent; (c) Roblox: server
  scripts CANNOT create/inject LocalScripts with code at runtime (.Source
  is plugin-only) — the only robust "no-rig-edit" animation path is an
  external client script; (d) always re-check runtime-vs-edit DataModel
  locations in guides (folders moved at boot differ between Studio modes);
  (e) /tmp in the sandbox is wiped between user messages in the same
  session — re-clone before any diff/regression check.
- Files touched: StarterGui/client/DanteAnimator.client.luau (NEW),
  StarterGui/client/DanteMovementDebug.client.luau (v6 · S47: Anim row for
  external animator, 6 s grace, new alert texts — NO "pegar dentro del
  rig"), GUIA_INSTALACION_S47.md, CACHE.md §17, this file.
  Verification: scripts/test_s47.py — 67/67 green (balance + content +
  byte-identical regression of S42-S46 files vs origin/main).
- **User install check**: console "[DANTE-ANIMATOR] S47 externo activo
  (jugador ...). idle:dataStorage, ..." + panel "Anim: idle · S47-ext".

## Session 48 — S48: "where is Dante's animation handled" (explanation only)

- **REQUEST**: user asked for an explanation of WHERE, among all files,
  Dante's animation is handled (pure explanation; no code change).
- **PROCESS (Golden Rules 1,3)**: fresh clone → HEAD `771eec9` == the S47
  commit == origin/main (nothing newer) → so the CACHE from S47 was still
  current; per Rule 3 I only RE-READ the Dante animation files instead of
  re-scanning the whole repo, and verified every line number before quoting
  it (never quote a line range from memory).
- **THE ANSWER (3 files)**: WHO animates =
  `StarterGui/client/DanteAnimator.client.luau` (S47 external, 852 lines);
  WHICH ids = `StarterGui/client/dataStorage.luau` `animations.dante`
  (lines 1426-1442); HOW the body gets into the player =
  `Server/game/morphs.server.luau` ATTACH block (454-725, block [2] lines
  524-548 renames the old Animate → Animate_Drawers + disabled). Backup
  in-rig engine = `Workspace/characters/Dante/DanteAnimate.client.luau`
  (S46). Full verified index in CACHE.md §18.
- **KEY FACTS re-confirmed in code**: dataStorage.animations.dante has TWO
  readers — the game animator (animator/init.luau line 69, for the
  INVISIBLE proxy; needs the land=0 guard in animationTables.luau) and
  DanteAnimator (harvestDataStorage line 211-248, for the VISIBLE rig;
  uses only [1] of each key, downed[2] = crawl, optional sprintJump). The
  rig itself (MeshParts/Humanoid/Motor6Ds) and the uploaded animations are
  NOT in the repo — Studio + Roblox only.
- **ACCURACY LESSON**: when a claim cannot be verified from the sandbox
  (e.g. "ids X/Y are dead because of foreign ownership") attribute it to
  its source (script comment / previous session record) instead of stating
  it as freshly verified. I corrected the explanation doc twice for this.
- **CACHE HYGIENE**: fixed the stale file count (458 → 472 at HEAD, per
  service recount) while appending §18 — old sections are kept, only the
  header "Last updated" and the count fact were edited.
- Files touched: EXPLICACION_ANIMACION_DANTE.md (NEW, Spanish), CACHE.md
  (header, §3 count, §18), LEARNING.md (this entry). No .luau file changed.
- Verification: all cited line ranges read directly from HEAD files; HEAD
  == origin/main; zip contains only the 3 doc files. `scripts/test_s48.py`
  (76 anchors: file + line + expected substring) = 76/76 green. It CAUGHT
  a real error in my first draft (I wrote the dante table ends at 1441; it
  ends at 1442 — I had counted from a partial printout). Lesson: ALWAYS
  machine-check every quoted line number before delivering a document
  that cites them.

## Session 49 — S49: jump animation (normal vs sprint) + body collision on the client

- **REPORT**: (a) normal jump sometimes shows the sprint-jump animation and
  the jump animation "doesn't play"; sprint jumps should use `fall`.
  (b) "hip still not enough": sideways nudge every walking step, tilts +
  slow sliding on stairs; normal TD characters don't do it.
- **ROOT CAUSES (read in code, not guessed)**: (1) TD's `isRunning` is a KEY
  state (set on Shift press / toggle, `animator/movement.luau` 97-125), so
  the S47 animator treated a standing jump with Shift held as a sprint jump;
  (2) `sprintJump` had no id of its own (fell back to the jump id);
  (3) jump was detected by 10 Hz polling + 0.15 s fade while TD's animator
  uses the `humanoid.Jumping` EVENT + `jump:Play(0.05)`; (4) rig-part
  collision was only reverted on the SERVER — the client (physics owner)
  merely alerted, and the server cannot see engine flips made client-side.
- **FIX**: DanteAnimator S49 — sprintJump state removed; Jumping → "fall"
  only if `isReallyRunning` (isRunning AND speed > walk+4) else "jump";
  jump via StateChanged event + 0.05 s fade + 0.3 s minimum; DanteMovement
  Debug S49 — CanCollide=false enforced on the client (listener + Stepped
  sweep, throttled alert that doubles as proof for the user).
- **NEW TOOL (big win)**: the official Luau compiler runs in this sandbox
  (`curl` the `luau-ubuntu.zip` asset from github.com/luau-lang/luau
  releases into /tmp/luau; `luau-compile --binary <file>` = real syntax
  check, `luau-analyze --mode=nonstrict` = lint). Use it for EVERY .luau
  edit from now on instead of hand-written balance counters. Note: /tmp is
  wiped between sessions — re-download. GitHub API is rate-limited; download
  the asset URL directly.
- **DECISIONS**: no collision groups for the rig (RaycastParams/
  OverlapParams group filtering could make attacks miss Dante — cannot
  verify); no HipHeight knob (proxy Hip 1.7 ≈ normal TD 1.75, so it is not
  the difference; the rig is); did not ship dataStorage (owner edits it);
  did not touch morphs (R6 formula suspicion recorded in CACHE §19.7).
- **MISTAKES CAUGHT BY MY OWN TESTS THIS SESSION**: (a) my test expected 2
  `forcePuppetPhysics()` occurrences — there are 3 (def + 2 calls): count
  before asserting; (b) a comment mentioning the removed state tripped the
  "no sprintJump" marker → markers must ignore comment lines when a name is
  removed from code but explained in comments.
- **HONESTY**: both runtime effects are unverified here (no Roblox). The
  guide lists exactly what the user must observe; the collision alert is
  the built-in proof. Say this plainly in the reply.
- Files touched: StarterGui/client/DanteAnimator.client.luau (S49),
  StarterGui/client/DanteMovementDebug.client.luau (S49),
  GUIA_INSTALACION_S49.md (NEW), EXPLICACION_ANIMACION_DANTE.md (updated
  to S49 lines + §9), CACHE.md (header, §18 note, §19), LEARNING.md.
- Verification: scripts/test_s49.py 119/119 (81 anchors, 24 markers, line
  count, stub, 10 byte-identical regressions, 2 real compiles).

## Session 50 — S50: the owner's Studio dump of the real Dante model

- **INPUT**: full inspector dump of `Workspace.characters.dante` (model,
  humanoid values, joints, part sizes, Stats folder, AnimSaves list, weapon,
  sounds). First time the rig is visible to the repo work.
- **CONFIRMED**: rig = Model "dante" with its own Humanoid (resolveDanteRig
  case B); health 165, walk 16 / run 30 spec; Hurtbox 3x6x3; anchored HRP
  in edit mode (morph line 560 un-anchors; Hurtbox collision off at 639).
- **NEW FACTS**: (1) the rig's Animate is an EMPTY stub → the drawers id
  source is always empty for this rig; (2) the ORIGINAL animations live in
  `ServerStorage.RBX_ANIMSAVES.dante` as KeyframeSequences → the owner can
  publish `dante_downidle` to replace the dead PursuitCore `downed` ids;
  wingbeat*/swing* sequences exist for Part 2; (3) joint names are custom
  (RootJoint, UpperTorso, no ankles) — animations must come from THIS rig;
  (4) HRP is 1.34x0.96x0.85 → proxy Hip = 1.68 (not 1.7).
- **JUDGEMENT CALL**: leg meshes (1.49 + 2.34 tall) vs HipHeight 2.2 could
  mean the hip is short — but angled legs give the same boxes. Did NOT
  change any number; shipped a Studio measurement command (compiled with
  luau-compile) and the rule "set it on the model; morphs follows".
- **LESSON**: when the user hands over a data dump, cross-check EVERY
  assumption in the cache against it (the S41 "HRP Size.Y 1.0 → 1.7" example
  was off; the drawers source was moot). Record owner-provided facts in a
  dedicated cache section, labeled as owner data vs inference.
- Files touched: EXPLICACION_ANIMACION_DANTE.md, CACHE.md (header, §20),
  LEARNING.md. No .luau changed; test_s49.py still 119/119.

## Session 51 — S50: all jumps use "jump" (the owner's video settled it)

- **REPORT**: 32 s video + explicit clarification: still/walking jumps show
  the JUMP animation (fine); RUNNING jumps show FALL from takeoff — "es el
  unico problema". I.e. the S49 design ("sprint jump → fall") was the wrong
  reading of her original ambiguous message ("en los spring deberia usar
  fall" — "spring" likely meant launch pads/springs, not sprint).
- **FIX (S50)**: DanteAnimator — Jumping → ALWAYS "jump" (event + poll
  paths); Freefall → "jump" for the first JUMP_MIN_TIME of the jump, then
  "fall"; springs/ledges (no Jumping event) → "fall" immediately. Deleted
  isReallyRunning (only the jump sites used it). DanteMovementDebug bumped
  to S50 (cosmetic texts only; collision fix untouched).
- **LESSON (big one)**: when a request is ambiguous in movement terms, ASK
  for the behaviour mapping or ship the TD-reference behaviour and flag it —
  I shipped the wrong mapping and the owner had to record a video to correct
  me. Video > text: ask for a video when "it looks wrong" is the complaint.
- **OPS**: local mp4 → vision API fails (400) even re-encoded; WORKAROUND:
  ffmpeg contact sheet (fps=2 + tile + drawtext timestamps) → analyze the
  single JPG. ffmpeg exists in the sandbox; re-download luau tools each
  session (/tmp wiped).
- **TEST HYGIENE**: my own test caught 2 expectation errors before delivery
  (bindProxyState count 3 = def + 2 calls; earlier forcePuppetPhysics 3).
  Always count BEFORE asserting an expectation.
- Files: DanteAnimator (S50), DanteMovementDebug (S50),
  GUIA_INSTALACION_S50.md, EXPLICACION_ANIMACION_DANTE.md, CACHE.md §21,
  LEARNING.md. Verification: scripts/test_s50.py 113/113.

## Session 52 — S51: still OM camera for PursuitCore characters

- **REPORT**: on OM maps the OM camera follows the character's head; with
  Dante it jitters up/down (motion sickness). Owner's decision: Dante (and
  every future PursuitCore character) gets a STILL camera — no head-follow.
- **ROOT CAUSE (code)**: `Client/Camara de OM.client.luau` line ~538 —
  cameraOrigin = head.Position; Dante has no "head" folder so getActualHead
  falls back to `char.Head` = the INVISIBLE PROXY's head, which the TD game
  animator animates with the dante ids (animator/init morphed handler) →
  the camera inherits the head bob. TD characters orbit from their cosmetic
  "head" part (fine for them).
- **FIX**: STILL_CAMERA_TAGS {dante} + PCStillCamera attribute; those
  characters return nil from getActualHead → orbit = root + (0,1.8,0) fixed.
  CRITICAL SUBTLETY: the still-check must NOT use the per-character head
  cache — the morph swaps tags on the SAME instance; a cached head would
  resurrect the previous character's head after a re-morph. Check runs
  before the cache every call (HasTag is cheap).
- **KUDOS TO THE USER's DESIGN**: her rule "Dante + future PursuitCore = still
  camera" is now a first-class mechanism (tag list + attribute) so future PC
  characters get it with zero extra camera edits — document this in every
  future PC integration.
- **DELIVERY NOTE**: this file installs in StarterPlayer >
  StarterPlayerScripts, NOT StarterGui > client — the guide flags it loudly
  (the user's proven install path is StarterGui > client; this is the
  exception she already knows from prior v2-v4 camera deliveries).
- **OPS**: /tmp (and the luau tools in it) is wiped between turns —
  re-download luau-ubuntu.zip (0.680 asset URL) before compile checks.
- Files: Client/Camara de OM.client.luau (v5 · S51), GUIA_INSTALACION_S51.md,
  CACHE.md (header + §22), LEARNING.md. Verification: scripts/test_s51.py
  30/30 (anchors, markers, +39/-0 diff shape, real compiles) and
  scripts/test_s50.py 113/113 (S50 untouched).

## Session 53 — Part 2 architecture: loadout pool vs native abilities

- **QUESTION**: use the personalization/loadout system for Dante's
  abilities ("as native", skipping the local-file work)?
- **KEY FACT (killed the premise, politely)**: even the pure loadout
  characters (fiona/maria/whisper/tangle) have their SLOT BLOCKS inside the
  shared abilities/init.luau (682-706) — the loadout system fills slots, it
  does not create them. You cannot skip that local edit in ANY design.
- **RECOMMENDATION GIVEN (and why it satisfies her instinct)**: native
  slots registered with `setupAbilitySlot("dante", ...)` = native default +
  personalization on top FOR FREE (players can equip pool spells into
  Dante's slots; icons auto-placed). Logic in NEW files
  (abilityBasics/dante + Server/game/abilities/dante.luau + 2 handler
  lines). Dante's own skills stay OUT of the thief pool: pool entry would
  edit 4 big shared files (thiefAbilities 2754 / SpellThiefGUI 2549 /
  CharacterLoadoutGUI 1198 / spellThief maps), leak Dante's kit to every
  survivor, and cannot host rig-specific logic (wings/axe/flight).
- **LESSON**: when the user proposes an architectural shortcut, verify its
  central premise in code BEFORE agreeing or refusing — here the "skip the
  local" premise was false (slots are always local), and the honest answer
  ("no, but here's the pattern that gives you what you actually want")
  was better than either blind agreement or a flat no. Also: credit the
  valid part of her instinct (S47 lesson: external/new files > shared
  surgery) — setupAbilitySlot native slots IS that philosophy.
- Recorded the full verified line map of the personalization system
  (CACHE §23.1) so future sessions don't re-derive it; §23.3 = the Part 2
  recipe for Dante AND future PursuitCore characters.
- No code changed this session. Files: CACHE.md (header + §23), LEARNING.md.

## Session 54 — S54: Dante Part 2 (skills + valid hitbox) shipped

- **RESULT**: Quick Swing [E] + Wingbeat [Q] ported 1:1 from the dump onto
  TD systems in NEW files (`Server/game/abilities/dante.luau`,
  `StarterGui/client/abilities/abilityBasics/dante/{init,quickSwing,
  wingbeat}`), minimal shared edits (dispatcher, slots, router, healthbars,
  loadout defaults, dataStorage, morphs, debug, DanteAnimator). The rig's
  `Hurtbox` is renamed to TD's `collision` at morph time → every TD hit
  detector accepts Dante. Details: CACHE §24. Guide: GUIA_INSTALACION_S54.md.
- **WIN — a behaviour bench that runs the REAL files**: the official Luau
  interpreter has no `io`, so the sources cannot be read from Lua. Solution:
  a Python runner bundles harness + repo sources (as `[===[ ]===]` strings) +
  the tests into ONE script under /tmp and runs `luau` on it; mocks are built
  from the REAL TD APIs read in the same session. 321 checks caught 4 real
  defects (below) that compile checks and read-throughs had missed.
- **ERROR (real, caught by the bench)**: `validatePursuitCoreHurtbox` was not
  idempotent — a second call looked for "Hurtbox" after it had renamed it
  → nil. Lesson: any function that RENAMES/creates state must recognise its
  own earlier output (marker attribute) before failing.
- **ERROR (real, caught while designing a test)**: the one-shot swing
  overlay kept playing over the death animation → `setCurrentState` now cuts
  the layer on die/downed/crawl/stunned/grabbed. Lesson: when adding a new
  "layer" concept to a state machine, enumerate the states that must
  preempt it BEFORE writing the tests, not after.
- **ERROR (near miss, self-inflicted)**: while "cleaning unused locals"
  flagged by luau-analyze I removed an `hrp` that WAS used in a neighbouring
  function (the warning pointed at another line). Lesson: cosmetic edits are
  edits — re-run the grep of every use AND the full bench after them.
- **ENGINE FALLBACK TRAP**: `stunning.ApplyStun` gives 0 damage for an
  unregistered key on PLAYERS but `floor(duration)` on DECOYS. For a pure-stun
  port register `DAMAGE_VALUES[key] = 0` from your own module (no shared-file
  edit). Lesson: read BOTH branches of an engine function you call.
- **ENGINE FACTS (verified)**: `alive` is added only to non-EXE morphs;
  with `knockbackInfo` the engine does not play the EXE 'stunned' sound;
  `secureLocalCooldowns` creates a local guard that self-destructs after 1 s;
  the DoomWings engine only registers instances named "DoomWings"/"Doom"
  (Dante's wings are Motor6D joints moved by his own animations — the old
  CACHE note was wrong, corrected in §5.5/§9/§12.6).
- **PURSUITCORE SEMANTICS (misreadable)**: `WingbeatReady` is TRUE between
  the Q press and the Jump/Cancel message (blocks Quick Swing only while
  aiming), not "wingbeat in progress"; the swing counter toggles BEFORE
  playing (first press = Swing2); `MightAswellJump:FireClient` goes to the
  ATTACKER with the victim model; Wingbeat stun origin = HRP.Position +
  Velocity. Lesson: re-read the dump's variable transitions (where set, where
  reset) before translating a state flag.
- **MOCK LESSONS (each one produced a false failure/false pass)**:
  `task.spawn` runs synchronously to the first yield in Roblox (a deferred
  mock hides ordering); `GetAttribute` must return `false`, not nil; stubs
  must copy the REAL call form — `ApplyStun(target, …)` dot call vs
  `Players:GetPlayerFromCharacter(model)` method call; `Vector3 * Vector3`
  is component-wise in Roblox; `CFrame * CFrame.new(0,0,-2)` is 2 studs IN
  FRONT (z axis = -Look); a virtual-time runner overshoots by one wake →
  never assert exactly on a tick boundary; `Player.PlayerGui` is a property
  that must be linked to the child in mocks.
- **LUAU CLI FACTS**: no `io`, no `task` (build a virtual scheduler), `os`
  readonly (override the global in the env), `typeof` overridable,
  `loadstring` + `setfenv` work, extra CLI args are extra scripts, `until`
  is a reserved word (a table field named `until` is a syntax error),
  `luau-analyze` catches missing constants before runtime (run it on every
  new module); /tmp and its tools are wiped between turns — re-download
  `luau-ubuntu.zip` 0.680.
- **PATCH-SCRIPT LESSON (from this task's first half, kept)**: an
  exact-match edit script must be idempotent per edit KIND — insert-style
  edits (anchor stays after the insert) got applied twice by a
  "skip if new and old" guard; the only safe guard is "skip if new present",
  and ALWAYS restore the files (`git checkout`) before re-applying.
- **ERROR (SHIPPED — the worst kind: I reported it as verified)**: the first
  S54 zip carried a dead wiring. `dante/init.luau` resolved `require(...)` of
  its children from its 10th argument; the router passes ITS OWN `script`
  (`abilityBasics`) there → `require(nil)` at morph time → the activation
  functions were never registered → `[Abilities] Nativa sin cablear` on every
  press and NO ability answered. The owner's screenshot exposed it. I had
  even "verified the router argument mapping" that same session and still
  misread what `script` referred to inside the router.
- **WHY THE BENCH MISSED IT (the real lesson)**: groups A–F ran the LEAF
  modules with arguments I wrote myself; group G only grepped strings. The
  WIRING module (`<char>/init.luau`) was never executed. Rule from now on:
  **every layer boundary needs one test that executes the REAL caller** —
  router → wiring module → leaf → dispatcher press. Group H now loads the real
  `abilityBasics/init.luau`, the real `shortcuts.luau` (setShortcuts /
  setAbilityCooldowns), the real `dante/init.luau` and leaves, presses the
  way `abilities/init.luau` does, and cancels the way the framework does.
  30 checks; it fails on the old code and passes on the fix (also with the
  old router argument).
- **CONVENTION (now verified in code, not assumed)**: each character module
  uses its OWN `script` for its children (knuckles: `require(script.punch)`,
  `setAbilityCooldowns(..., script, nil)` — the framework calls
  `require(script[button])["cancel"..Name]()`). Never resolve children from
  a value another layer hands you unless you have executed that call.
- **SYMPTOM TABLE**: `[Abilities] Nativa sin cablear: <name>` = the native
  module loads but `module[name]` is not a function = the wiring never ran
  (look for a red error at morph time just above); key presses that do
  nothing at all + this line = check the character's init module first.
- **ERROR (SHIPPED, 2nd report): the Wingbeat flight died in ~0.07 s.** The dump
  waits `task.wait(0.1)` between `MightAswellJump:FireServer(true)` and the
  flight loop; I ported the loop without the wait → the first `-15` cut
  (20 → 5) happened on the ground, the body never rose, the ground ray ended
  the flight at once. Lesson: **port EVERY wait of a timing chain** (a loop
  preceded by a wait is not "the same loop"), and **give mocks a physical
  world**: my mock `Raycast` returned nil (no ground), so the flight never
  "landed" and the bug was invisible — D1 now integrates the logged
  velocities (apex / air time) and would fail without the hold.
- **ERROR (SHIPPED, 2nd report): pose T once the idle cycle ended.** S50's
  animator never touched `Looped` (idle loops by itself). S54 added three
  `Looped` writes that could land on a SHARED track: when an ability state has
  no live id, `validateTracks` lends a sibling (idle/jump) and the override
  release / swing overlay then wrote `Looped=false` on the IDLE track → plays
  once, T-pose forever. Lesson: **never mutate properties of objects that can
  be shared by aliasing** (track cache, sibling fallback); gate every mutation
  on exclusivity (`refreshAbilityTracks`), and add a regression per mutation.
- **THE OWNER COMMITS MY ZIPS INTO THE REPO**: `origin/main` moved to my first
  zip verbatim (+ her published animation ids in dataStorage). Lesson: after
  every fetch, byte-compare each file of the new commit against my tree before
  integrating (`git reset --mixed origin/main`, then `git checkout -- <her
  file>`), keep HER edits, and never ship that file again.
- **PROVE NEW TESTS AGAINST THE OLD CODE**: `S54_REPO=<tree>` runs the bench on
  another tree — it crashed at the dead wiring on `origin/main` and failed 8
  checks at the exact sites with the old wingbeat/animator. A regression test
  you have not seen fail proves nothing.
- **ERROR (SHIPPED, 3rd report): a fallback can go PERMANENT.** My animator
  lent ability states a sibling track when `Length == 0` at ticks 25/60 — but
  Length is ASYNC (0 until the content downloads), so a slow asset meant the
  borrow lasted FOREVER even after the own track went live: wingbeatPrepare
  rendered as plain idle, wingbeatHit never showed, while swing/leap (loaded
  in time) worked — the owner saw "3 states, only one animates". The original
  has no such code path: it loads each ability animation AT USE TIME. Lesson:
  a fallback computed from a NOT-YET-SETTLED input must be re-evaluated on
  every use (or the input re-checked), never cached; and a silent fallback is
  invisible — make every fallback announce itself (once) in Output.
- **ERROR (SHIPPED, 3rd report): I overrode the source of truth.** I forced
  `track.Looped` on ability tracks; the hit track got `false` → one pass +
  frozen pose, while the original's hit asset LOOPS by itself (AnimHandler of
  the dump only calls LoadAnimation — the ASSET carries the loop, and the
  original's `v4:Stop()` sits in the ground-ray branch: "se mantiene hasta
  tocar el suelo"). Lesson: when the ported engine relies on a property the
  ASSET owns (Looped, Priority-by-asset), do not write it "to be safe" —
  port the code, let the asset speak; add a safety net (heartbeat re-play)
  that only fires when the asset does not provide the behaviour.
- **CONFIRMED PATTERN — the owner commits my zips VERBATIM every time**:
  first zip → 28c8a9a, v3 → 9818f77 + ccfd53e, v4 → b5bb63d (she played the
  animation fix and reported no further animation issues). After every fetch,
  `git diff origin/main --stat` tells me exactly what is new in her tree — and
  what my NEXT zip must contain: only the files that still differ.
- **FEATURE PORT (ARMA-HITBOX)**: she asked for the Quick Swing hitbox to ALSO
  use her weapon. Design that kept both worlds faithful: (a) the dump's box
  scan runs FIRST (unchanged — the original has no weapon hitbox, so this is
  purely additive); (b) the weapon scan uses `workspace:GetPartsInPart` on
  every BasePart of `DanteRig.Weapon` — the TD's own convention (thief/blaze
  abilities) — so the axe connects where it physically passes mid-swing;
  (c) the report carries a `"weapon"` marker so the server can exempt it
  from the BODY cone while KEEPING the HRP range as the anticheat bound.
  Lesson: when extending a validated client→server hit report with a new
  source, pass the source as an extra remote argument and relax ONLY the
  check that the new source makes invalid — never widen the generic bounds.
- **ERROR (5th report): a 1-keyframe animation has `Length == 0`.** Her
  prepare/hit assets are 1-frame looped POSES — single keyframe → Length 0 →
  my "live track" check (`Length > 0`) classified them as DEAD and lent the
  idle sibling, so the pose never showed (grounded aim). And when it did
  resolve, I relied on the ASSET's loop flag — which publishing a
  KeyframeSequence can drop — so the pose played 1 frame and faded (my 0.1 s
  re-play net cannot hold a 0.03 s pose). Lessons: **Length 0 ≠ dead** (it is
  a perfectly valid held-pose animation); **a re-play net is not a loop** —
  to HOLD a pose set `track.Looped = true` on the exclusive track; and read
  the owner's asset card BEFORE designing the fallback ("dura 1 frame y esta
  en loop" was in her message: the asset IS the loop).
- **VERIFICATION**: 401/401 bench (incl. real wiring + FIX 2/3 + FIX 4 +
  FIX 5 + FIX 6 regressions), proven against her current b5bb63d (20
  failures: 4 weapon + 16 pose, all at the exact sites of her reports; all
  earlier fixes pass there),
- **RIG CARD (re-sent by the owner)**: `Weapon` is a thin Part
  (0.23×3.8×0.23) whose REAL shape is the MeshParts inside (axe2..axe11,
  guitar, blade). A weapon hitbox that only scanned the named part would
  cover the HANDLE; scanning all descendant BaseParts makes the axe's real
  shape the hitbox. Also: a 0-depth part (Blade) is degenerate for spatial
  queries — never rely on a single flat part for a geometry-based hitbox.
  luau-compile on the 13 shipped files,
  luau-analyze clean (Roblox-type noise only), `git diff -w` shows only the
  intentional re-indent, tabs preserved, `origin/main` = HEAD `6d45371`.

## Session 55 — S55: Dante FIX 5 (1-frame poses), LMS buff, "Void Glass" GUIs

- **RESULT**: (1) DanteAnimator S55 — ability animations are a LAYER over the
  locomotion; `Length` no longer decides anything for abilities; (2) the LMS
  passive buff (Quick Swing 2.5 s / Wingbeat 4.5 s in Last Man Standing, table
  `LMS_STUN`); (3) Trophy Control, GUIHub and the six skin selectors rebuilt on
  one design system. Details: CACHE §25. Guide: GUIA_INSTALACION_S55.md.
- **ERROR (SHIPPED 3 TIMES — the real lesson of this session)**: three fixes in
  a row (FIX 2, 3, 4) tried to repair "prepare/hit do not show" by changing
  WHEN `track.Length > 0` was checked. The owner's 4th report carried the
  missing fact ("dura 1 frame y esta en loop"): a one-keyframe animation reports
  `Length == 0`, exactly like a track that has not loaded. No check timing can
  ever tell those two apart. Lesson: **when a gate reads an input that cannot
  distinguish the cases, remove the gate** — design so both cases behave well
  (here: play the own track on top of a base track that never stops).
  Ask for / look for the asset's shape (keyframes, loop) the FIRST time an
  animation "does not show".
- **MOCK LESSON (new harness, session workspace `scripts/harness/`)**: a
  strict mock (unknown member = error) caught real typos in MY kit code before
  it ever reached a GUI; but the mock itself had 6 defects that produced false
  failures, each one worth remembering: (a) a `task.wait` inside a LOOP was
  not re-scheduled (the scheduler only re-scheduled the first yield) — the
  Wingbeat aim loop ran once; (b) `Magnitude`, `Unit`, `CFrame.LookVector` and
  `CFrame.Position` are PROPERTIES in Roblox, I had made them methods; (c)
  `typeof` must return "Instance" for every mock instance and the datatype
  name for mock objects; (d) a chunk created by `loadstring` in the Luau CLI
  binds the BUILTIN `typeof` (its import cache ignores a global override) —
  tests route `typeof(` through a renamed global; (e) mock players must be
  parented to `Players` (scripts check `player.Parent`); (f) each `LoadAnimation`
  must copy the asset's `Looped`/`Priority` into the track, as the engine does.
- **PROVE THE TEST ON THE OLD CODE (done again)**: animator bench 97/97 vs 23
  failures on `b5bb63d`; Wingbeat flow 38/38 vs 5; server LMS 25/25 vs 7. The
  old-code run reproduces the owner's exact Output warning.
- **PARALLEL CHAT ON THE SAME BUG**: the owner runs several chats at once. The
  other chat's docs (`687a7b5`, `7d453dd`) describe its FIX 6 (Length-0 own
  track + `Looped = true` on exclusive sustained tracks) and FIX 5 (weapon
  hitbox: client reports `danteQuickSwingHit(target, "weapon")`). Its code is
  not in the repo. S55 keeps the GOOD idea (engine-side loop on exclusive
  sustained tracks) and makes the server accept the "weapon" marker, so
  either client module works; `DanteAnimator` and `dante.luau` from S55 must
  be installed last. Lesson: **fetch again right before packaging** (rule 1
  saved this delivery: the first zip would have silently reverted her new
  docs) and when two chats touch one file, write the compatibility contract
  into the cache and the install guide.
- **ENGINE FACTS USED (documented, not assumed)**: `LMSActive` on
  ReplicatedStorage is the game's LMS signal (Sonic's passive and the LMS
  damage reduction read it); `workspace.DisableLMS` is the Amy-skins LMS
  switch (true by default in Studio); `AnimationTrack.Length` is 0 for a
  one-keyframe asset; `SaveGUIConfig` accepts arbitrary keys.
- **HARNESS USAGE**: `python3 scripts/harness/run.py <test.luau> --src <repo
  path> [--repo <tree>]`; the test gets `SOURCES[<path>]` strings; run a script
  with `Mock.runScript(SOURCES[...], name)`; drive time with `Mock.step` /
  `Mock.flush`; click with `Mock.click`; layout with `Mock.Layout.settle(gui)`
  + `Mock.Layout.check(gui)`; animations with `Mock.world.animations[id]` and
  `Mock.anim.poseOf(animator)`.
- **ERROR (MINE, CAUGHT BY THE AGENTS)**: the reference kit I wrote had two
  defects — `button()` passed a `Radius` key into `Instance.new` (not a
  TextButton member: a red error in the real engine) and gradient buttons
  never restored their colour on hover-leave. All three agents found the first
  one because the strict mock rejected it. Lesson: **run the kit through the
  strict mock yourself before handing it to anyone** (I had only compiled it).
- **ERROR (SHIPPED-CLASS, CAUGHT ONLY BY THE INTEGRATION TEST)**: three GUIs
  rewritten in parallel, each with a green suite, still produced a visible bug
  together: GUIHub re-applied the saved "Trofeos open" state every 0.5 s and on
  every respawn, so a menu closed with its own ✕ reopened by itself. Lesson
  (again, S54-7): **every boundary between two rewritten parts needs a test
  that runs both REAL scripts in the same world** (`gui_integration.luau`):
  unit suites cannot see a peer's periodic side effects. And a "re-apply saved
  state" loop is only safe for objects that are re-created from scratch.
- **ERROR (TEST-SHAPE GAP)**: the skins suite booted each window at each
  viewport size and was green, but changing the viewport WHILE the window was
  open never resized it in my first integration run — because the script had
  hung on a `WaitForChild` without timeout for a remote my test had not
  created. Two lessons: (a) a `WaitForChild` without timeout inside UI
  construction hangs the whole GUI silently when the child is missing — wait
  with a cap and degrade; (b) a responsive layout needs a RUNTIME resize test
  (`variant_resize.luau`), not only "boots at size X" cases.
- **MOCK FIXES THIS SESSION (keep them)**: nested `task.wait` inside loops must
  be re-scheduled by the scheduler; `Magnitude` / `Unit` / `CFrame.LookVector` /
  `CFrame.Position` are properties; `typeof` → "Instance" for mock instances
  and the datatype name for mock objects, and chunks from `loadstring` bind
  the builtin `typeof` (tests rename `typeof(` → `typeof_mock(`); mock players
  need `Parent = Players`; `LoadAnimation` copies the asset's `Looped` /
  `Priority`; `ScrollingFrame.AutomaticCanvasSize` must not measure itself
  recursively (`Layout.measure` uses `noCanvas`); `Mock.flush(limit)` bounds
  TOTAL virtual time (GUIHub has a 20 s retry loop — use `Mock.step` there).
- **DELEGATION THAT WORKED**: three agents, each with (1) the frozen
  regression contract written out (names, remotes, cloud keys, attributes),
  (2) the same design-system document + kit, (3) its own harness copy (no
  concurrent edits), (4) a mandatory test with exact pass criteria and the
  instruction to report mock gaps instead of weakening the mock. Each agent
  also corrected facts in MY brief from the real files (Manuel's reload,
  Rouge's position memory) — briefs are hypotheses, the files win.
- **HARNESS NOW LIVES IN THE REPO** (`tools/s55_harness/`, run with
  `tools/s55_harness/run_all.sh`): S54's harness was lost with its session
  workspace and had to be rebuilt from scratch. Rule for next sessions: run
  `run_all.sh` right after the clone to prove the tree is green before
  touching anything, and add a suite per new change.

## Session 56 — S56: Dante arms, still camera v6, Trophy V2.5, lobby no-collide

- **RESULT**: (1) DanteAnimator S56 — the idle track was running at Action
  because `stunned` shares its id and the per-state priority write raised the
  shared track; the ability layer was Action too → tie → the arm blended with
  the idle inside the prepare pose. Fix: shared track = LOWEST priority of its
  states (`applyTrackPriorities`), sustained layers at Action2, leap played
  ONCE like the original (S55 looped/re-played it: "arms look different in
  the launch"). (2) Camera v6: S51 rule intact + height stabiliser for
  still-camera characters. (3) Trophy: server V2.5 + client V3.1 (massless +
  non-colliding trophies, 6 minis, swap/rotate, statues animated, selectable
  cards, pose targets). (4) collisions.server rewritten (every rig, lobby,
  late parts). Details CACHE §26. Guide: GUIA_INSTALACION_S56.md.
- **THE OWNER'S DIAGNOSIS WAS RIGHT** ("¿acaso la prioridad del Idle tiene la
  misma que la de la preparación?"): I only had to find WHY. Lesson: when the
  user proposes a mechanism, test it first — it took one bench run
  (`idle.Priority == 400`) to confirm, and the fix followed directly.
- **ERROR PATTERN (mine, S55)**: a layer "over the base" is only correct if
  the base is strictly BELOW the layer. I verified the layer's priority but
  never the BASE's, although `stunned = idle id` was written in this cache
  since S46. Lesson: **when you stack two things, assert the order of BOTH
  ends** — in code (lowest-priority rule) and in a test (A/H sections of
  `dante_animator.luau`).
- **"PORT EVERY BEHAVIOUR OF THE ORIGINAL, NOT JUST ITS CODE PATHS"**: the
  original plays the leap once (`v2:Play()`); S55 forced a loop + re-play on
  every sustained state to protect the 1-frame poses. The protection must be
  scoped to the case that needs it (zero-length poses), never to all states.
- **A FEATURE CAN BE BROKEN BY ANOTHER SCRIPT FOR YEARS**: the trophy cards
  are Tools in the Backpack, and `default.luau` hides the Roblox backpack
  CoreGui — nobody could ever equip a card through the hotbar. Found by
  asking "what does the user DO to see a saved card?" and following the
  input path, not the trophy code. Lesson: when a feature "does not appear",
  trace the PLAYER'S PATH to it (which UI shows it?) before reading the
  feature's own code.
- **WEIGHT = PROPERTIES SET FOR A DIFFERENT PURPOSE**: `Massless = not
  isVisible` was written to make the backpack-stored victim weightless; the
  same line gave every visible trophy mass and collision. Lesson: name the
  intent in a parameter (`carried`) instead of deriving physics flags from a
  visual flag (`isVisible`).
- **MOCK LESSONS (each one produced a false failure in the real code)**:
  (a) services must be excluded from the instance registry (CollectionService's
  own `HasTag` helper shadowed the tag scan → "HasTag of string"); (b) the
  dot-access child cache must be invalidated on BOTH parents when a child
  moves (a destroyed weld stayed "found" → a statue kept its weld); (c)
  `GetChildren()` must return a snapshot — destroy-while-iterating skipped
  every other card row; (d) arithmetic metamethods live on the INSTANCE
  metatable (v3mt), not on the class table (Vector3 * number failed);
  (e) GuiObject signals were declared as methods; (f) the animator's
  `print/warn` go to the captured output — dump `H.output` instead of
  instrumenting with broken gsubs; (g) `CFrame.Angles(rx, ry, rz)` is a
  3-argument dot call.
- **PATCH TOOL**: `scripts/patchlib.py` — block replacement that matches lines
  ignoring indentation and re-indents with the file's unit. Caught: the first
  version re-indented with 4 spaces when the matched block started at column 0
  (the file is tab-indented) and double-indented nested lines. Rule: always
  `git diff -w --stat` + `grep -c '^    '` on a tab file after patching.
- **MACHINE-CHECK LINE NUMBERS** (S48 lesson, hit again): 12 of the 30 line
  numbers I wrote into CACHE §26.7 from memory were wrong; `grep -n -F`
  corrected them before delivery.
- **VERIFICATION**: 245 checks on the real sources (animator 38, camera 59,
  server 87, client 54, collisions 7); each bench fails on the previous code
  at the exact sites of the owner's report; `luau-compile` OK; `luau-analyze`
  no new diagnostics (removed an unused table it found).
- **HONESTY**: the camera tremble could not be reproduced; the repo file had
  the S51 fix, so v6 ships a stabiliser + verification prints and asks the
  owner WHEN it trembles if it persists. The pose "searcher" showed no defect
  in code (same as the version that worked for her) — flagged instead of
  "fixed".
- Files touched: `StarterGui/client/DanteAnimator.client.luau`,
  `Client/Camara de OM.client.luau`, `Server/game/misc/GrabServer.server.luau`,
  `StarterGui/client/GrabClient.client.luau`, `Server/other/collisions.server.luau`,
  `GUIA_INSTALACION_S56.md` (NEW), `CACHE.md` (header, §5.3, §5.5, §26), this file.

## Session 57 — S57: Dante stuck on small steps / moves weird (video of 29-12)

- **REPORT**: "otra vez tiene el error que habíamos solucionado: se atasca
  con cosas pequeñas y empieza a moverse rara, es como si el tamaño de las
  piernas no fuera suficiente o el hip". Video: 62 frames, 336x280; first
  15 s = Windows properties flyout (ignore), then Studio: Dante walks up to a
  low checkered platform and stays frozen at its foot, slightly tilted.
- **WHAT THE VIDEO COULD AND COULD NOT SHOW**: at that resolution the platform
  height is unreadable, so the video proves the SYMPTOM (stuck with input,
  tilt) but not the step height. I did not guess a number from pixels.
- **ROOT CAUSES** (CACHE §27.1): (1) the engine forces CanCollide=true every
  frame on Torso/Head/HRP of every Humanoid — Dante's rig has its own
  Humanoid, so the S49 client sweep (Stepped = before the physics step)
  never worked; (2) the proxy HRP base sat at 1.68 (HRP 2.0 tall) while the
  visible legs reach 2.68 — the engine only walks over what passes under the
  HRP base, so steps 1.68–2.2 blocked him; (3) bonus: the hitbox had
  CanTouch=false, so buzzsaw/pinball (Touched on "collision") never fired.
- **FIX** (CACHE §27.2): collision group `DanteBodyGhost` (collides with
  nothing) on the rig body except the hitbox; proxy HRP shortened to the rig
  root's height without moving its centre → HipHeight = body hip 2.2, density
  compensated; hitbox CanTouch=true; client debug verifies the group instead
  of fighting the engine, and measures the real step height when stuck.
- **DECISION REVERSED WITH EVIDENCE**: S49 rejected collision groups because
  "attacks could miss the body". I read the Roblox docs: raycasts/overlaps DO
  respect groups (RaycastParams/OverlapParams.CollisionGroup) — but TD only
  queries parts NAMED collision/blockHitbox, and Touched ignores groups. So
  the hitbox stays out of the group and the risk disappears. Lesson: a
  recorded "rejected because unverifiable" decision is a TODO, not a verdict —
  re-check it when the evidence becomes available.
- **LESSON — the owner's intuition was data**: "legs not enough / hip" was
  literally the geometry (base of the only collider 0.5 studs below the
  visible hip). Earlier sessions explained the 1.7 away as "correct physics
  avatar" (S41) instead of asking what that height DOES. When a user describes
  a feeling in body terms, translate it into the physics quantity.
- **ERROR CAUGHT BY TEST DESIGN (before running anything)**: my first step
  scanner looked for "all rays hit up to the top" = a WALL; a step always lets
  the upper rays pass, so it would have reported "nothing ahead" for every
  step. Writing the expected numbers for H=1.5 exposed it. Lesson: write the
  expected value table BEFORE the algorithm.
- **ERROR CAUGHT BY THE ANALYZER**: FORMULA log had 9 placeholders and 10
  arguments (Luau would have silently ignored the extra arg). Run
  `luau-analyze` on every edit and diff its output against the baseline
  (ignore "Unknown global" noise).
- **ERROR — MY OWN OUTPUT DEGENERATED**: while writing the test file, the
  lower half came out as repetitive junk (nonsense lines like `T7 late =
  nil`). I noticed on re-reading and rewrote the whole file from scratch with
  computed expectations. Lesson: re-read every generated file before using it;
  a long Write is not a verified Write.
- **CACHE CLAIM THAT WAS FALSE**: §5.6 said the S55 harness "LIVE IN THE
  REPO under tools/s55_harness/" — `git ls-files` shows no `tools/` at HEAD
  (never committed). Corrected in CACHE. Lesson: the cache is a map, not the
  territory; `git ls-files` / `ls` before trusting any "lives in the repo".
- **MOCK LESSONS (each cost a run)**: the Luau CLI's `_G` is read-only →
  build the environment with `for k,v in pairs(_G)` and `loadstring` +
  `setfenv`; a local declared at file scope AFTER a closure shadows the
  closure's upvalue only for LATER code (T2's `local character/humanoid/rig`
  vs the closures defined earlier → nil upvalues): name test locals
  uniquely per section; `function T.Prop:get()` sugar does not exist in Luau
  (compute Magnitude/Unit inside `__index`); a metatable table and the global
  constructor must be different tables (assigning the global inside the chunk
  overwrote the local metatable); `.Parent = x` must be routed through the
  parenting helper or signals never fire.
- **REAL CODE BUGS THE MOCK TESTS FOUND** (both fixed before delivery): a
  late part NAMED "collision" was put in the ghost group (the handler only
  compared the hitbox object) → name guard added; the DescendantAdded handler
  requires `rig.Parent` (correct in the real flow: block [5] parents the rig
  before [6c]) — the first test scene had skipped that order.
- **OPS**: `luau-compile --binary` writes bytecode to stdout → capture bytes
  in Python; contact sheets with ffmpeg (`tile=4x3`, drawtext frame numbers)
  are still the way to read the owner's videos; the devforum threads and the
  docs markdown (`create.roblox.com/docs/reference/engine/.../*.md`) are
  fetchable with curl for exact wording.
- Files touched: `Server/game/morphs.server.luau` (S57),
  `StarterGui/client/DanteMovementDebug.client.luau` (S57),
  `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau`,
  `GUIA_INSTALACION_S57.md` (NEW), `CACHE.md` (header, §5.6, §12.4, §19.3,
  §20.1, §27), this file. Verification: `scripts/test_s57.py` = 29 + 99
  checks green; `scripts/apply_s57.py` reproduces the files from clean HEAD.
- **HONESTY**: the runtime effect cannot be tested here. The guide lists the
  three console/panel lines that prove each layer is active and the new
  step-height diagnostic if anything is still stuck.

## Session 58 — S58: Dante buff · damage · animation tags · bounce · wall · speed passive

- **RESULT**: 6 code files (CACHE §28). (1) Ability animations are TAGS on the
  rig (`DanteAnimPreparar/Lanzar/Hit`): the animator keeps each animation while
  its tag exists, cuts it on death/stun and brings it back after. (2) Wingbeat
  bounces the instant the box touches a victim (+50 % box); the server
  validates and answers `danteWingbeatMiss` on a rejection. (3) Wall: the
  horizontal push is cut so Dante falls. (4) Damage 13..35 / 21..47 (40 /
  40..85 in LMS) through `ApplyStun(…, number)`. (5) Passive +5 % / +10 % via
  `speedsBoosts` + a per-character cap. (6) `isRunning` is no longer written.
  (7) Camera impulse ×1..×1.5; cooldowns −30 % / −25 %, 25 % refund, aim +3 s.
- **ROOT CAUSE OF "TOUCHES THE EXE BUT STAYS ON THE GROUND"**: a three-leg
  design (client detects → server validates → client bounces) inside a flight
  that lasts 0.27 s at ground level with the scan starting at 0.2 s. The
  original detects on the SERVER (one leg). Lesson: **measure the time budget
  of every round trip against the window it must fit** — a port that adds a
  network leg to a timed mechanic needs a local prediction, and the server
  keeps the authority over what matters (stun/damage) and says "miss" when it
  disagrees. Order inside the loop matters too: the hit scan runs BEFORE the
  ground check, otherwise `done` is already true in the turn of the hit.
- **ROOT CAUSE OF "GLUED TO THE WALL"**: a BodyVelocity is a sustained force
  toward a velocity; blocked, it becomes a 50 000 normal force and the wall
  friction holds the body. Lesson: **a constant-velocity constraint needs an
  escape hatch for blocked axes** (ray ahead OR real speed ≪ ordered speed for
  2 turns → drop the horizontal authority). My first bench scenario (flat
  launch) could not show the fall (the cut happened 0.5 studs above the
  ground) — the test scene must give the behaviour room to appear.
- **ERROR (mine, caught while designing the test)**: the run-state fix
  remembered `isRunning` and watched for "the game changed it". The TD run
  mechanic writes `isRunning = false` on Shift-release, but the value was
  already false (we forced it), so NO attribute-changed event fires → the
  ability would have restored "running" to a player who released Shift.
  Lesson: **never fight the system that owns a state** — the ability now only
  uses the owner's own gate (`canRun`), and the owner's listener restores the
  state by itself. Also: `SetAttribute` with the same value fires nothing.
- **ERROR (mine, caught by the speed bench)**: my first passive put
  `dantePassive` into `buffTags` (movement.luau). That list DISABLES the
  speed clamp; and the `speedBoosts` guardian never lowers a value → a speed
  left by another ability would stay on Dante forever (the "speed bug" the
  fiscal was built for). Fix: per-character cap `maxRun = 33` (the `sallytrue`
  pattern). Lesson: **before registering a character in a shared whitelist,
  read what the whitelist switches off.**
- **ERROR (mine, caught by `luau-analyze`)**: `(cond) and nil or tostring(x)`
  always evaluates to the second branch → `"nil"`. The classic `and-or`
  pitfall; Luau has `if … then … else` expressions. The analyzer pays for
  itself on every edit — keep diffing its output against the baseline.
- **ERROR (mine, output degenerated AGAIN)**: the first Write of the harness
  ended in junk lines (`register orService`, `registration`), exactly like
  the S57 test file. I only noticed on re-reading. Rule (again): **write big
  generated files in parts (core / services / tests) and re-read each part
  before using it**; a long Write is not a verified Write.
- **MOCK LESSONS (each cost one run)**: chunks loaded with `loadstring` bind
  the builtin `typeof` AND the renamed `typeof_mock` must exist in the env;
  `Name`/`Parent` must be allowed on every class; `Position` and `CFrame` are
  one transform (write one, update the other); underscore fields are the
  mock's internal storage; per-instance methods live in `_Name` fields;
  `AnimationTrack:Stop` flips `IsPlaying` at once (a fade only blends the
  weight) — otherwise every "cut" check waits 0.1 s; `task.spawn` runs to the
  first yield; virtual frames = physics step → Heartbeat → due tasks.
- **TEST-DESIGN LESSONS**: measure from the TRUE start (I captured "start Y"
  3 frames after the click and read an apex of 1.58 instead of 2.25); cancel
  the previous session before launching the next (a press during an active
  session is ignored by design — the test read the OLD BodyVelocity); count
  remote messages as deltas, never as totals.
- **PROOF AGAINST THE OLD CODE**: `git archive HEAD` → run the same bench
  with `--repo`: 23/62 server failures (`DanteStun` key, 22/30/20, 3.5 s
  aim, no Miss, no passive), the client fails at "preparar tag", the ×1.5
  impulse, "isRunning NOT forced", "was running → still running" and
  **"the box touch bounced Dante at once"** (the owner's exact report), the
  passive bench fails at the missing entries. New code 215/215.
- **ENGINE FACTS (documented, not assumed)**: `AnimationTrack.Looped` is
  ReadWrite (create.roblox.com/docs/reference/engine/classes/AnimationTrack
  — "access": "ReadWrite", official sample assigns it before `Play()`). The
  owner's new `Workspace/characters/dante/Animate.client.luau` claims the
  opposite in a comment; the S55–S57 pose hold relies on the property being
  writable — recorded in CACHE §28.12.
- **CACHE HYGIENE**: two parallel chats both wrote "Session 57"; the steps
  S57 replaced the animator S57 (EnumItem comparison) in CACHE/LEARNING while
  its code stayed in the repo. Recovered as §27.6. Lesson: **when the header
  says "Previous:", check that the previous section still exists** — a
  header chain without its section is a lost session.
- **HONESTY**: not verifiable here — the real wall friction (the mock EMULATES
  the stick with a 0.1 factor; the fix removes the push either way), the real
  bounce feel, replication timing of the `dantePassive` tags, real damage
  numbers against EXE health. Four rules were my choice (CACHE §28.9):
  Quick Swing damage by distance, "camera direction" = upward aim, "height" =
  over the victim, passive on running only.
- Files touched: `Server/game/abilities/dante.luau`,
  `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau`,
  `StarterGui/client/DanteAnimator.client.luau`,
  `StarterGui/client/dataStorage.luau` (2 entries + version),
  `StarterGui/client/animator/movement.luau` (1 line),
  `StarterGui/client/abilities/abilityBasics/dante/init.luau` (print),
  `GUIA_INSTALACION_S58.md` (NEW), `CACHE.md` (header, §5.4, §24.6, §25.3,
  §27.6, §28), this file.


## Session 59 — S59: EXE iframe V3 (anti-stun lets damage in · real iframes) + EXE stun cry

- **RESULT**: 1 code file, `Server/game/stunning.luau` (CACHE §29). (1) The
  EXE 'stunned' cry plays on every NEW stun of a real EXE, with or without
  knockback. (2) Two iframe layers: REAL iframes = tags `iframes` +
  `invincibility` on a real EXE (nothing enters: stun, knockback, ragdoll,
  dictionary damage, pure damage; public gate `ExeIframeBlocks` true; RED
  Highlight; API `stun.GrantExeIframes(target, seconds)` with ownership of
  the tags it puts); ANTI-STUN = `ExeIframeState` `kneeling` (while the stun
  lives) + `standing` 4 s after the recovery (blocks the new stun, its
  knockback and the ragdoll; DAMAGE ENTERS; GOLD Highlight). Real iframes
  are checked first (priority) and repaint the Highlight red; when they
  expire the window paints gold again. Survivors unchanged (no Highlight,
  no window). Exceptions of the anti-stun unchanged (ShadowHoming, Prime /
  Specter hammer, any Amy's spin, Frontier / Specter standing); system
  stuns (panel) and `AdminChaos` pass both layers.
- **ROOT CAUSE OF "THE EXE DOES NOT CRY WHEN STUNNED"**: `ApplyStun` played
  the cry inside `if not knockbackInfo then … end`. Dante (and almost every
  TD ability) stuns WITH a knockback, so the branch never ran. Lesson:
  **a feedback cue gated on one call shape goes silent when the common call
  shape differs** — before gating a cue on a parameter, grep how the callers
  actually call (82 `ApplyStun` calls; the no-knockback shape is the rare
  one). The fix is engine-wide: every ability now produces the cry.
- **ROOT CAUSE OF "THE IFRAME BLOCKS DAMAGE AND NOTHING SHOWS IT"**: one
  gate (`exeIframeBlocksStun`) consulted before the damage block, returning
  `false, "iframe"` with no damage and no visual. Lesson: **split a "blocks
  everything" gate into layers and place each one deliberately** — the
  total-immunity layer goes BEFORE the damage block (nothing must enter),
  the anti-stun layer is computed before but ACTS after the damage block
  (`damageLanded` flag: damage in → `true` with no stun; nothing landed →
  `false, "antistun"` + whiff cue). One attribute (`ExeIframeState`) +
  the two universal tags drive one `Highlight` through three signals
  (attribute changed, tag added/removed, `Died`), so any script that adds
  the tags gets the red Highlight for free.
- **ERROR (mine, caught by the integration section, NOT a code bug)**:
  "Dante dealt 40 / 48 instead of 13..35 / 21..47 and the Wingbeat did not
  stun". The test world had ONE `alive` survivor, so the module's backup
  rule (`soloSurvivor()` → LMS tables) applied, and the earlier LMS stun
  (2.5 s) + 4 s window outlived my `H.step(5)`. Lesson: **before "fixing"
  code for a failing integration test, check whether the test WORLD
  satisfies the module's preconditions** — count the alive players, read
  the mode rules (`DisableLMS`), and compute the timeline of every window
  the test itself opened. Fixed the world (`DisableLMS`, `step(7)`,
  assert the window is over) and kept the LMS numbers as an extra check.
- **ERROR (mine, caught by re-reading the file)**: after the V3 patch the
  V2 header still said "ni daño, ni stun … 2 s tras recuperarse" — two
  truths in one file. Lesson: **when the semantics of a system change, grep
  its old vocabulary** (`anti-toque`, `V2`, `2 s`, `atraviesa iframes`) and
  rewrite every comment that describes behaviour, not only the code.
- **DESIGN DECISION (mine, tell the owner)**: the owner's V2 correction
  "admins must be able to test and punish even with the iframe active"
  lived inside the only gate. The new real-iframe layer is a second gate, so
  I had to decide whether the carve-out (system stuns + `AdminChaos`)
  extends to it. I extended it (`systemOrAdmin`, tested) because the
  owner's words about real iframes were about ABILITIES ("ninguna habilidad
  puede entrar"), not about admin tools. Lesson: **when adding a layer to a
  system with documented owner carve-outs, decide the carve-out explicitly
  and test it**, do not inherit or drop it by accident.
- **ERROR (mine, caught by `luau-compile`)**: the patch left a missing `end`
  (an anchor with one tab less than the real line). The compile step right
  after the patch caught it. Lesson kept: **patch → compile → bench, every
  time**, never a batch of edits followed by one check at the end.
- **TOOLING**: (a) `/tmp/luau` was wiped again between turns — re-download
  0.680 at the start of a turn that compiles. (b) Tabs inside heredoc
  anchors can be lost on the way to the shell: when an exact-match anchor
  with tabs fails, insert by LINE POSITION after asserting the neighbours.
  (c) Mock additions this session: `Enum.ForceLimitMode.PerAxis`,
  `Enum.OrientationAlignmentMode.OneAttachment`, `Attachment.Orientation`,
  `AlignOrientation.CFrame` / `MaxAngularVelocity`, `StringValue` values.
  (d) To test Dante's real module against the real engine, register the
  already-loaded engine for `require`: `module("stunning", stun)` (a second
  `runScript` would load a second copy with separate state).
  (e) The old-code proof stops at the first missing API
  (`GrantExeIframes`) — the FAIL lines printed before the crash are the
  proof; do not "fix" the old tree.
- **ANALYZER NOTE**: `luau-analyze` without Roblox defs reports "Unknown
  global" for every Roblox name; compare the NORMALISED message sets
  (path and line numbers stripped) old vs new. It found a real pre-existing
  bug: the committed `ApplyDamage` used `sourceChar`, a global that does
  not exist (its parameters are `targetEntity, damageKeyOrValue,
  knockbackInfo`) → always nil → the old gate always ran the "no attacker"
  branch. Removed with the rewrite.
- **NOT TESTABLE HERE**: the real look of the Highlight, the real sound,
  the replication of tags/attributes to clients, the client hitboxes
  skipping `stunned` targets during the stun itself (left as is — the
  damage-in behaviour is visible in the 4 s standing window and through
  server-side damage sources).
- Files touched: `Server/game/stunning.luau`,
  `GUIA_INSTALACION_S59.md` (NEW), `CACHE.md` (header, §29), this file.

## Session 60 — S60: stand system rework (panel · owner-only · total The World · KC phantom · GER counter + rewind · Sticky Chaos v2)

- **RESULT**: 13 code files (1 new: `Server/game/misc/StandPowers.luau`, the
  shared engine; CACHE §30). Control only for AmyRose_Dm0 (Studio open for
  her tests); panel rewritten (K / "STANDS" button, auto-scale, touch drag,
  tabs STANDS + OPCIONES with 15 options saved in the stand registry); The
  World freezes characters, physics, script-moved projectiles (pinned),
  animations, sounds (music exempt unless chosen), particles, stuns and the
  match timer, and a frozen attacker lands nothing; the owner as EXE is
  frozen by default (option); King Crimson "nota falsa" = phantom tag +
  engine hook + server probe, shown bar to 0 and fallen ghost, nothing real;
  GER counter = reflect (min 15) with a stun that pierces anti-stun and
  real i-frames; full GER rewind of positions, bars, cooldowns, stuns and
  objects (1–10 s, configurable, manual: slot second tap / panel / H key);
  Sticky Chaos v2 (ally → wall → A→B → random).
- **ASK FIRST WHEN THE SPEC HAS SEVERAL READINGS**: the King Crimson paragraph
  read three different ways. Four short questions with a recommended option
  each (AskUserQuestion) cost one round trip and fixed the design ("ilusión
  total, nada real"; rewind everything by default; reflect; freeze me as
  EXE). Lesson: when a game-design spec is ambiguous, do the investigation
  first (it answers most doubts), then ask only what still branches.
- **WIN — ONE ENGINE FOR TWO COPY-PASTED PATHS**: the shared stands and Amy
  Prime's own powers had the same freeze code twice. The new module is the
  only place that freezes/resumes; both scripts call it and keep their own
  client events. Lesson: when two systems duplicate a mechanic, extract the
  mechanic before changing it, otherwise every fix must be made twice.
- **ERROR (mine, caught by the bench) — stop timers leaking into the next
  stop**: an early resume followed by a new stop let the OLD `task.delay`
  resume the NEW stop. Fix: a generation counter per stop; delayed callbacks
  check it. Lesson: any delayed "end" must be bound to the instance of the
  thing it ends.
- **ERROR (mine, caught by the bench) — function fields**: `resumeTime.gen`
  and `recordHistory.last` crash in Luau ("attempt to index function"): Luau
  functions are not tables. Use a local next to the function.
- **ERROR (mine, caught by reasoning about the game) — the illusion could
  really down Amy**: `displayPlayers.<p>.health` reaching 0 triggers
  `downed.server.onHealthChanged` → real incap/death. Fix: the handler
  ignores `KCPhantom` characters, the phantom restores only what it
  subtracted, and the rewind recorder stores the REAL value behind the
  illusion. Lesson: before writing an "illusion" into a shared value, grep
  every listener of that value.
- **ORDER BUG (caught while reviewing, not by a test)**: the shared GER
  counter applied the reflected damage and THEN the optional full rewind,
  which would have undone the counter itself. Rewind first, damage after.
  Lesson: a rewind is a global undo — list what must survive it and apply
  those things after.
- **ENGINE GATE THAT NEEDED A FORWARD DECLARATION**: `ApplyStun` read the
  held-stun table declared 300 lines later → nil global. Luau locals are
  visible only after their declaration; declare shared state before its
  first reader (the analyzer found the twin problem in the module).
- **HARNESS LESSONS**: `H.step` only runs scheduled tasks — Heartbeat-driven
  code (probes, recorders, holds) needs `H.frames` (physics + Heartbeat per
  frame); a mock `_G` must be one shared writable table (the CLI's `_G` is
  read-only); `Clone` used a non-existent `H.new`; signals are declared, not
  lazy (`MouseButton1Click`, `Triggered`, `Touched`, `RenderStepped`,
  `InputChanged` must be declared); enum members need a fallback; the
  mock's `IsStudio()` is true, so "only the owner" tests must flip it (and
  the panel must read it live, not at load).
- **READING PITFALL**: `printf "%d\t%s"` made a 2-tab line look like 3 tabs
  and I wrote a wrong patch anchor; `sed -n | cat -A` shows the truth.
- **NOT TESTABLE HERE**: the real look of the panel on a phone, the real
  sound pause on clients, pinned projectiles' lifetimes, tweens (cannot be
  paused), the GUI mock is permissive (property typos only surface in
  Studio).
- Files touched: `Server/game/misc/StandPowers.luau` (NEW),
  `StandShareSystem.server.luau`, `TheWorldSystem.server.luau`,
  `KingCrimsonServer.server.luau`, `RequiemSystem.server.luau`,
  `downed.server.luau`, `Server/game/rounds.luau`, `Server/game/stunning.luau`,
  `Server/modules/cooldowns.luau`, `StarterGui/client/AmyStandManagerGUI.client.luau`,
  `SharedStandReceiver.client.luau`, `TheWorldClient.client.luau`,
  `RequiemClient.client.luau`, `GUIA_INSTALACION_S60.md` (NEW), `CACHE.md`
  (header, §30), this file.

## Session 61 — S61: stand fixes (blood + iframes · server mirror · fake death not killing · the GER rewind that hung)

- **RESULT**: 5 code files (CACHE §31). The phantom hits now show the TD's
  own blood (`bloodyHitParticles`, what the melee uses on survivors) + the
  ghost rig's `hit` sound, respect a 4 s hit-iframe (a real hit survivor gets
  ~7 s), and at fake 0 the ghost falls with a death cue; Amy never really
  dies (downed.server guarded in both `onHealthChanged` and
  `handlePlayerDeath`); the ghost mirror is server-driven at 30 Hz with
  delta-only updates; the GER rewind works (the cooldown lookup blocked
  forever on a wrong path) and also fires for Amy Prime; the counter rewinds
  the whole match by default.
- **THE BIG ONE — A TEST-WORLD ARTIFACT HID A FATAL BUG**: the rewind looked
  for the cooldown module under `ServerScriptService.Server.modules` (my
  invented layout) while the REAL game has `ServerScriptService.modules` (how
  dante/amy/blaze require it). `WaitForChild` inside the pcall blocked
  FOREVER in the live game — no cooldowns, no objects, no FX — while my bench
  passed because the MOCK WORLD had created the very folder the wrong path
  expected. LESSON (2nd time, now burned in): **before coding a path to
  another module, grep how the repo's own scripts require it, and build the
  test tree with the REAL layout** — a mock that "fixes" a wrong path is the
  perfect bug hider. And: never block (`WaitForChild`) inside a loop that
  must finish — `FindFirstChild` + fallback + cache.
- **DEATH BY ILLUSION — GUARD EVERY ENTRY POINT, AND CHECK WHAT THE OWNER
  ACTUALLY INSTALLED**: the fake bar writes 0 to the shared
  `displayPlayers.<p>.health`; the only killer is downed.server. S60 guarded
  `onHealthChanged` but the owner's game killed Amy anyway — either she did
  not paste that file or a second path ran. Now BOTH `onHealthChanged` and
  `handlePlayerDeath` bail on `KCPhantom`, and the install guide SHOUTS that
  downed.server.luau is required. LESSON: when a shared value can trigger
  something lethal, (a) guard every reader, (b) tell the owner exactly which
  file is life-critical, (c) assume the install may be partial.
- **MY OWN ACCOUNTING BUG (caught by the bench, but only after I fixed the
  first one)**: `data.fake -= amount; data.fake += (before - shown)` cancels
  itself out → the bar was never restored at the end of the erase, which is
  ALSO why the fake 0 stayed 0 in the marker. The restore must accumulate
  exactly what the bar dropped.
- **LAG DIAGNOSIS — MEASURE WHAT A LOOP REPLICATES**: "the clone is laggy"
  was a 60 Hz × every-part CFrame rewrite (server → every client). The fix
  was not moving it to the client: 30 Hz + full pose once + only the parts
  that moved (0.02 studs) + cached source→decoy pairs. LESSON: a "laggy
  visual" is often replication volume; count the writes per second before
  rewriting the architecture.
- **BELIEVABILITY = REUSE THE GAME'S OWN FX**: `regularHitParticles` (used on
  EXE hits) vs `bloodyHitParticles` (the melee's survivor hit FX) — one grep
  in hitReg told me which one players associate with "a survivor got hit".
  Same for the sound: the ghost is a clone of the rig, so its own `torso.torso
  .hit` sound IS the hurt sound. LESSON: for an illusion to be believable,
  copy the exact sensory language of the real event, not a generic effect.
- **DECLARATION ORDER (3rd time)**: a local function defined AFTER its caller
  is a nil global inside it. The compile does not catch it; the runtime does.
  Declare helpers before their callers, or pre-declare.
- Files touched: `Server/game/misc/StandPowers.luau`,
  `StandShareSystem.server.luau`, `KingCrimsonServer.server.luau`,
  `downed.server.luau`, `StarterGui/client/AmyStandManagerGUI.client.luau`,
  `GUIA_INSTALACION_S61.md` (NEW), `CACHE.md` (header, §31), this file.

## Session 62 — S62: the illusion downs Amy on her own screen (client side)

- **RESULT**: 4 code files (CACHE §32). The phantom marks the scoreboard
  folder (`displayPlayers.<p>.KCPhantom`), the client downed system and the
  client blood pool honour it, the third server downed entry point is
  guarded, and the mark is cleared before the bar restore.
- **THE LESSON OF THE SESSION — A GUARD IS ONLY AS GOOD AS ITS MAP OF
  LISTENERS**: S61 guarded every SERVER entry point and the owner still saw
  Amy fall. The killer was on the CLIENT: her own `downed.luau` listens to
  her scoreboard health and downs her locally. LESSON: when a shared
  replicated value drives something harmful, enumerate its readers on BOTH
  sides of the network before trusting a fix — grep the client tree too, not
  only the server, and especially the local player's OWN reactions (they
  never touch the server).
- **ILLUSION DATA NEEDS AN ILLUSION FLAG**: writing fake values into the
  shared scoreboard is safe only if every reader can tell fake from real.
  One replicated attribute on the same folder (`KCPhantom`) is enough for
  minified client code to check — cheaper and safer than expecting every
  listener to know the game state.
- **ORDER MATTERS WHEN UNDOING AN ILLUSION**: clear the flag FIRST, then
  restore the real value — so the value-change event reaches clients as a
  normal change, not an illusion change (a listener that fires on the restore
  would otherwise still see the illusion state).
- **BONUS BUG CAUGHT BY READING THE CODE**: the client blood pool at
  health-0 paints under the player's REAL character — for an invisible
  phantom that is a visual glitch AND a position leak. Same guard fixes both.
- Files touched: `Server/game/misc/StandPowers.luau`,
  `StarterGui/client/downed.luau`, `StarterGui/client/secondary/bloodPool.luau`,
  `Server/game/misc/downed.server.luau`, `GUIA_INSTALACION_S62.md` (NEW),
  `CACHE.md` (header, §32), this file.

## Session 63 — S63: the round ended at the illusion's 0 (blood starts at 0)

- **RESULT**: one condition in `rounds.luau` (CACHE §33). The round-end
  "absolute check" (health ≤ 0 AND blood ≤ 0 → dead tag + no survivors →
  round over) did not know that a FRESH survivor's blood value is 0
  (morphs.server creates `blood.Value = 0`; it only fills when downed) — so
  the phantom's fake 0 health + 0 blood killed the last survivor for real:
  round ended + Amy tagged dead (her respawn). The check now skips a
  displayer marked `KCPhantom` (the S62 illusion mark).
- **THE LESSON — CHECK THE INITIAL VALUE OF EVERY VALUE IN A CONDITION**: I
  reasoned "the illusion never touches blood, so blood stays > 0 and the
  round cannot end" without ever reading what blood STARTS at. The evidence
  (`morphs.server: blood.Value = 0`) was in the same file family I had
  already read. LESSON: when a safety argument rests on "X stays > 0", find
  the line that sets X initially — in TD many meters start at 0 and only
  become meaningful later (blood fills when downed).
- **THE OWNER'S REPORT IS A TEST CASE**: "the round ends when the clone hits
  0, and I respawn afterwards" pinpointed the system (round) AND the side
  effect (dead tag → respawn). Lesson: read the report literally — she
  described the exact mechanism.
- **ONE MARK, MANY READERS (payoff)**: because S62 put the illusion mark on
  the displayer folder (replicated), closing this hole was ONE condition —
  no new state, no new channel. Lesson: put shared flags where every reader
  of the shared value can see them.
- Files touched: `Server/game/rounds.luau` (+the guard), `GUIA_INSTALACION_S63.md`
  (NEW), `CACHE.md` (header, §33), this file.

## Session 64 — S64: GER — the spindash was invisible + the immunity was made of shared tags

- **RESULT** (CACHE §34): 7 code files, no new instances. `others.spindash`
  now sets a SERVER tag `spindash` (the detectors listed it, nobody wrote it)
  and GER's counter ends the server-side spindash; GER's immunity is a
  dedicated `GERShield` attribute with a tag guardian
  (`StandPowers.applyGerShield / clearGerShield / isGerShielded`) enforced
  in `stunning.ApplyStun / ApplyDamage / Ragdoll`, in `hitReg` and in the four
  direct-damage gates of `others.luau`; the Prime GER handles respawn,
  protected target, round reset, its own owner (never a target) and a 2.5 s
  anti-loop cooldown; the `game.abilities.others` path replaces a
  `WaitForChild("others")` that hung the invisible-EXE branch forever.
- **THE LESSON — A PROTECTION MADE OF SHARED TAGS IS NOT A PROTECTION**: GER
  expressed "immune" with `iframes` + `invincibility`, the same tags every
  other ability uses — and each of those abilities removes them when its own
  window ends. One `amyBoost` (20 s) and Amy was exposed with the server still
  believing GER was on. LESSON: when a state must survive other systems'
  cleanups, give it its OWN marker (an attribute nobody else touches), keep a
  guardian that restores the shared signals others rely on, and enforce the
  marker where the damage actually happens — not in each caller.
- **THE LESSON — THE ENGINE ONLY PROTECTED ONE CLASS OF TARGETS**: the
  central i-frame gate in `stunning` was EXE-only; for survivors the
  protection lived scattered in ~6 handlers, so every EXE ability that called
  `ApplyStun` directly went through. LESSON: when a rule is "X is immune",
  the gate belongs in the central engine for ALL targets; per-ability checks
  are defense in depth, never the only line.
- **THE LESSON — A DETECTOR CAN DEPEND ON SOMETHING THAT NEVER EXISTS**: three
  systems listed a `spindash` tag and two looked for a `spindashBoost` object;
  `grep AddTag("spindash")` → 0 writers, and the boost is created by a
  LocalScript (client instances never replicate to the server). LESSON: for
  every tag/object/attribute a detector reads, grep the WRITER and check on
  WHICH SIDE it is written; a server check for a client-only instance is dead
  code that looks alive.
- **THE LESSON — PER-CHARACTER STATE DIES WITH THE CHARACTER**: `requiemActive`
  was a script variable that survived rounds while its tags lived on a
  character that got replaced. LESSON: anything applied to a character must be
  re-applied on `CharacterAdded` or reset at round boundaries, and the client
  must be told (the UI kept saying "protected").
- **THE LESSON — NEVER LET A PROTECTION SYSTEM ACT ON ITS OWNER**: with the
  stale state, the owner as EXE was inside her own 25-stud radius (distance 0)
  and the loop rewound HER. LESSON: every "act on nearby threats" loop needs
  an explicit `target ~= self` guard; stale state turns helpers into hazards.
- **THE LESSON — BUILD THE BENCH SO IT FAILS ON THE OLD TREE FIRST**: the
  suite (121 checks on the real sources) was run against an untouched
  `git worktree` of HEAD before trusting it: 37 failures, each one a reported
  symptom (no Return to Zero on the spindash, Bob damaged while protected,
  owner rewound by her own GER). LESSON: a green suite proves nothing until
  the same suite is red on the code that had the bug.
- **BENCH LESSONS (cost me an hour each)**: (1) a helper that CREATES a
  folder by player name on every call made a second "EXE_Sonic" scoreboard —
  `FindFirstChild` then read the stale one; helpers must be idempotent.
  (2) `ApplyStun(player, duration, source, knockbackInfo, damage)` — the
  damage is the FIFTH argument; I passed it fourth and the control "passed"
  for the wrong reason. (3) A leftover engine stun (its own timer, not the
  tag) paused the EXE history recorder; reset stuns with the engine's API
  (`RestoreStun`), not by deleting tags. (4) A history window defined by
  COUNT (45 snapshots) spans more than 4.5 s when the tick runs at ~9 Hz.
  (5) `hitReg` has a 0.3 s swing cooldown keyed on `os.clock()` — a virtual
  clock that starts at 0 makes the first 0.3 s "on cooldown". (6) The
  official Luau CLI gives every module its OWN global environment and freezes
  `_G`/`os`; the shared world only works through `setfenv` + one ENV table,
  and `require("./x")` takes NO extension. (7) The CLI cannot read files from
  Luau: embed the real sources into a generated bundle.
- **THE OWNER'S QUESTION ANSWERED WITH NUMBERS, NOT OPTIMISM**: "can all the
  decompiled client be rewritten?" — 125 of 414 files (21,575 of 108,310
  lines) carry a decompile header; the Server tree is already hand-written.
  Possible, but only incrementally with the old-vs-new bench on every file;
  a single blind pass is unverifiable outside Studio.
- Files touched: `Server/game/misc/StandPowers.luau`, `Server/game/stunning.luau`,
  `Server/game/abilities/others.luau`, `Server/game/misc/hitReg.server.luau`,
  `Server/game/misc/RequiemSystem.server.luau`,
  `Server/game/misc/StandShareSystem.server.luau`,
  `StarterGui/client/RequiemClient.client.luau`, `GUIA_INSTALACION_S64.md`
  (NEW), `CACHE.md` (header, §34), this file.


## SESSION 65 — S65 (2026-12-30): BLOCK 1 REWRITE OF THE DECOMPILED CLIENT — the verification harness

**What went right**
- The twin-run method works: the REAL client code (framework + kit + real dataStorage /
  mobileButtons / screenEffects) runs twice with the same virtual-clock stimulus; every observable
  effect is traced and diffed. OLD == NEW is byte-identical (deterministic across 3 runs), and a
  deliberate mutation is caught by the static checker (`== true` → `~= false` shows up as a literal
  difference even when the twin cannot see it) — so BOTH checks are needed.
- Per-file line coverage through `luau --coverage` by writing every repo source as a real module
  file that returns its body as a function (`build/cov/NNN_name.luau`) — `loadstring` chunks are
  invisible to coverage.

**Errors and the lessons (all cost real time)**
1. Mapping decompiled arguments by READING is hopeless (phantom `v0` self slot, wrong
   DICCIONARIO comments). Lesson: always print `typeof`/`GetFullName` of each positional argument
   at runtime before naming parameters.
2. A "hang" that was really O(n²): reading a missing internal field (`inst._parent`) went through
   `__index` → `FindFirstChild` → `GetChildren` → sort of ALL siblings. Lesson: internal fields
   must bypass the property machinery; when 1k instances take 1 s and 4k take 21 s, look for a
   hidden per-access sort, not for an infinite loop.
3. The Luau CLI buffers stdout: a killed process prints NOTHING, so "no output" is not "hangs
   before the first print". Lesson: bisect with checkpoints that exit normally (error() caught by
   pcall), never trust missing prints.
4. Mock fidelity bugs that silently blocked real code paths: `IsPlaying` was a method (property in
   the engine), `Stop` re-fired `Stopped` (infinite cancel loop), animations never finished,
  `CameraSubject` was nil (abilities gate on it), `FloorMaterial` nil, `ValueBase.Value` nil,
  `HapticService` missing, string KeyCodes not cast. Lesson: when the old code "does nothing",
  instrument the exact gate line and compare every term with the engine's real default.
5. Luau has no `string.split`; `src:gsub()` returns two values; a `%f` frontier cannot match after
  a word character; CLI `require` paths are relative to the CALLING FILE (mock must use
  `./build/cov/...`, the bundle `./cov/...`); a factory module that returns a function must NOT be
   called eagerly (that runs the body without its environment).
6. Deleting a block by index in Python removed unrelated lines (the recorder definitions) — the
   twin then hung instead of failing. Lesson: after a structural edit, re-run the unit before
   touching anything else, and restore from a backup copy + re-apply.

**Process**
- Four parallel agents rewrite disjoint file sets with one shared guide; `TAG=` namespaces the
  harness outputs so their twin runs do not collide. Their results must be re-verified by the main
  session with `check.sh` before any file is reported as done.

**Session 65, addendum (first agent results)**
- A checker that compares identifier NAMES inside protocol arguments punishes the very renaming the
  task asks for: the first agent kept `vN` names in 15 files to stay "equivalent". Lesson: static
  equivalence must compare SHAPES (literals, members, order) and normalise local identifiers;
  names are exactly what a rewrite changes. Fixed in equivalence.py (locals → `_`).
- Always re-verify agent output in the main harness before reporting: 15/15 files confirmed
  EQUIVALENT + TWIN PASS by the main session, not just by the agent's own runs.

## SESSION 66 — S66 (2026-12-30): Block 1 part 2 (22 files) + the harness rebuilt from scratch

**What went right**
- Four parallel agents on disjoint file sets with one guide (REWRITE_GUIDE.md) + a rename-agnostic static checker;
  every file compiled, no `vN` left; 10 files STRICT-identical, 12 differ only by the allowed function form.
- The twin harness was rebuilt (mock, schema, methods, world, units, build.py, twin.sh) and proved itself:
  root_downed TWIN PASS and a swapped-attribute mutation is caught.

**Errors and lessons (cost real time)**
1. Two long Write calls degenerated at the end (broken expressions, repeated lines) — the S58 lesson again.
   Lesson: never write a >400-line mock/schema in one Write; split core / schema / methods / world and compile
   after each file.
2. The Luau CLI freezes `_G` and `shared` is nil: globals cannot be installed. Lesson: generate each module with
   `local game, workspace, ... = __g.game, ...` taken from the mock (list in globals.txt); `require` paths must
   have no `.luau` extension and stay below the CWD; `loadstring` chunks are invisible to `--coverage`.
3. A nil-default property written as `X = nil` in a Lua table literal does not exist (the mock then rejects it).
   Lesson: use a NIL sentinel for "property exists, default nil" (43 such props in the schema).
4. Instance metamethods recursed when internal fields (`_props`, `_parent`) were read through `__index`.
   Lesson: internal fields must be raw (keys starting with `_` go through rawset/rawget only).
5. Same method name on a service and on instances (`CollectionService:HasTag(inst, tag)` vs `inst:HasTag(tag)`)
   dispatched into itself -> stack overflow. Lesson: dispatch on `isInstance(self)`.
6. A mutable default in the world (every HUD container created with Visible = true) made `Visible = true` a no-op,
   so the game's show/hide handlers never ran. Lesson: mock worlds must reproduce the INITIAL state of every
   value a handler keys on (the S63 lesson, applied to the harness).
7. Tooling bugs found by agents: the tokenizer lacked the `..` operator; the analyzer diff compared file paths.
   Lesson: agents using a tool will find its bugs — read their reports for tooling notes, not just results.
8. The step budget ran out before all twin units were built. Lesson: build the twin units for the biggest files
   FIRST (clientReplication/shortcuts 2.7k lines), not the smallest; and say plainly which files are static-only.

## SESSION 67 — S67 (2026-12-30): Block 2 kits + client core in one working pass, two delivery zips
- Answer to "was that the heaviest part?": by file size yes (the 2.5k-line modules are done), by volume no
  (83 files / 17.4k lines remained vs 55 files / 15.3k done). Lesson: give the owner numbers per group and split
  delivery by blast radius (a kit breaks one character, the core breaks the game) even when the work is done at once.
- Pipeline that worked: 4 parallel agents on disjoint sets, one guide (+§7: STRICT under `--fn`), then ONE batch
  verification (`verify_all.sh`) and ONE load test (`twin.sh load_modules`) in the main session.
- Sandbox facts that change between turns: `~/.local/share/luau` and `/tmp/s66` may be wiped (an agent had to
  reinstall Luau 0.751); `twin.sh` needs `REFRESH_OLD=1` after the owner publishes, and must mask
  `build/old`/`build/new` paths inside error messages before diffing (false FAIL otherwise).
- `twin.sh` load lists must be written with `printf` (an `echo "\t"` writes a literal backslash-t and breaks the list).
- STRICT numbering also catches a renamed local that starts capturing an outer variable of the same name
  (shadowing) — require it from every agent.
- Core rewrite (33 files) done by 5 agents + 1 for the bootstrap; the bootstrap agent needed an explicit list of
  "do not name a top-level local X" because a dead stub references X as an undeclared global — STRICT caught the
  accidental capture. Lesson: when dead code references globals, keep the live locals' names away from them.
- The marker-block rule: the owner verifies installs by grepping comment markers, so marker text is byte-identical
  even when indentation changes; say so in the report.
- Final numbers for S67: 78 files (45 kits + 33 core), all compile, all STRICT under `--fn` except 2 justified
  renamed-global files; two load-test TWIN PASSes. Behaviour twin units remain the open debt.

## SESSION 68 — S68 (2026-12-30): the real "last part" of the client
- A header-only scan under-counts: 13 decompiled/decompiler-style files had no "Saved by" banner. The tokenizer
  based `residual_vn.py` (ignores comments/strings) is the right ruler; `grep v[0-9]` produces false positives
  from version comments (`v6`) and hand-written names, and misses names like `v50_stoppedConn`.
- A pure rename pass is provable: `equivalence.py` without `--fn` stays `EQUIVALENT STRICT` because the binding
  ids do not move. Require that proof instead of a twin run for cosmetic work.
- Identical copies (anim.client x2, Footstep x2) are rewritten once and `cmp`-checked; keep it that way.
- Stubs with "Decompiling is disabled" have no source: report them, never invent code for them.
- The sandbox drops `~/.local/share/luau` between turns; agents reinstalled it twice. Keep a note in the guide.

## SESSION 69 — S69 (2026-12-30): six owner tasks on the clean repo — what was learned
- **Verify every API assumption against the docs before using it.** I was sure `Instance:GetDescendants(reuseTable)`
  existed; the official reference shows `GetDescendants()` with no parameters. Caught before the patch was
  written; written into CACHE §39.5 so nobody "optimizes" with it later.
- **Compile the WHOLE repo, not only the files you touch.** A 414-file `luau-compile` loop (space-safe:
  `git ls-files -z` + `read -d ''`; a plain `for f in $(git ls-files)` splits names with spaces and gives
  36 false failures) found two scripts that have never been able to run: `movementGuard.server.luau`
  (identifier `señuelo` — Luau identifiers are ASCII) and `springHandler_HILLTOP.server.luau` (extra `end`).
  Fixing them would ACTIVATE dead behaviour (the anticheat in "corregir" mode, a second server bounce on the
  springs), so they were reported with the exact fix and left out of the zip. Lesson: a syntax fix is not
  "behaviour-preserving" when the broken script is a whole feature.
- **A whole-tree compile is cheap, an analyzer diff is cheap, a test that fails on HEAD is the proof.** Every
  S69 test was run twice (new code green, HEAD file red at the exact assertion). `scripts/analyze_diff.py`
  diffs luau-analyze output per file (the CLI has no Roblox defs → filter "Unknown global/type"; the plain
  formatter is `file:line:col-col: (W0) Kind: msg`, not `(line,col)`).
- **When a value is replicated for display only, check what the consumer actually shows.** The cooldown
  NumberValue was written 10×/s while every client shows `math.ceil(Value)`: writing only when the ceil changes
  is invisible. But the SERVER readers (`getPlrCooldowns`, Amy's aura `decreaseCooldown(…, 0.03)`, the GER
  rewind) need the exact time → keep it in a module table, adopt external `.Value` writes, and add an explicit
  `setCooldown` for the one external writer. Two traps found by reasoning, both covered by tests: a re-trigger
  whose duration equals the last written Value (must set the state explicitly) and a restore equal to the last
  shown Value (must go through the module).
- **Gate expensive "feature" work on the feature's own precondition.** The GER recorder scanned the whole
  Workspace at 10 Hz on every server; only the owner / Amy Prime / a lent GER stand can rewind → record only
  then, discard the history when nobody can (never let a later rewind jump to a stale snapshot).
- **Float noise breaks "analytical" tests at integer boundaries** (3.0000000000000004 → ceil 4): compare the
  new implementation side by side with a REPLICA of the old loop on the same mock clock instead of a formula.
- **Dead remote found by reading both ends:** the client sent `hrp.CFrame` 33×/s on "movement" while the server
  handler (since the first commit) accepts only `Vector3` → every packet dropped, nothing visible depended on
  it. Behaviour-preserving fix = stop sending behind a constant + report how to revive the feature.
- Harness (S55 mock) facts learned this session, all reusable:
  - `Mock.runScript`/`require` use `loadstring`; loaded chunks get the CLI's NATIVE builtins: `typeof(instance)`
    returns "table" (a chunk-level `typeof` override is not seen; prepend a `typeof` shim to the module source
    when it asserts `typeof(player) == "Instance"`) and the `coroutine` table is read-only. To give a loaded
    chunk a scheduler-aware `coroutine.wrap`: `setfenv(fn, setmetatable({ coroutine = mine }, { __index =
    getfenv(loadstring("return 1")) }))` inside a wrapper of `loadstring` (needed for `coroutine.wrap(function()
    ... task.wait ... end)()` loops, which otherwise hang at the first wait).
  - The mock's LocalPlayer is **AmyRose_Dm0 / 9052988857** (the owner): rename + change UserId before testing
    "normal player" behaviour.
  - `Signal:Fire` runs handlers inline and `setParent` fires `DescendantAdded` only for the linked instance
    (not its subtree): wrap `Signal.Connect` to run handlers in coroutines when they yield, and build late
    subtrees in-tree when testing DescendantAdded.
  - An `__index` override that calls `inst:IsA(...)` recurses forever (C stack overflow): compare `k` and
    `inst.ClassName` first. `Mock.step` runs RenderStepped every frame: add `tick`, `CFrame.Angles`,
    `CFrame:VectorToObjectSpace` and rawset `Transform` when a per-frame loop must survive.
  - `GetDescendants` costs nothing to count: wrap `Mock.InstanceAPI.GetDescendants/GetChildren/FindFirstChild`
    to measure scans; the mock's recursive `FindFirstChild` walks `__children` (no GetChildren calls), which is
    exactly how to prove "the map was not walked".
- Patching: `scripts/patch.py` takes the file RELATIVE TO THE REPO (`Server/...`, not `repo/Server/...`);
  write patch files with explicit `\t` (tab files) or 8 spaces (rounds.luau) after `cat -A`; the Read tool
  still renders 8 spaces as a tab.
- Process: the owner asked for six things at once with "careful, mechanics can break" on the performance one.
  What worked: behaviour-preserving changes only (each provable by a test that is red on HEAD), a full report
  of the audited-but-untouched items, and NO silent activation of dead scripts.

## SESSION 70 — S70 (2026-12-31): Sally Specter — "algunas habilidades dicen que deben ser cableadas"
- **The owner paraphrases the game's own console text.** "Dicen que deben ser cableadas" was the framework's
  warning `[Abilities] Nativa sin cablear: <name>` (one `warn` in `abilities/init.luau`). Lesson: grep the
  warn/error text the report paraphrases; it points at the exact code path (here: "module loaded but its
  activation function is nil" = the kit setter never ran).
- **A comment claimed the mapping existed; the code did not.** `abilityBasics/sallytrue/init.luau`'s header
  says the router maps sallytrue AND sallyspect to the sally kit; the remap chain only had `sallytrue` (the
  owner's commit `246c5f4` added sallyspect to the dispatch line and the HUD branch, not to the remap).
  Lesson: comments written by a previous session (mine) are claims, not facts — verify every "X is mapped"
  against the code before building on it, and when adding a variant remember there are THREE places: the HUD
  branch (slots), the dispatch (kit setter) and the base-class remap before `require(script[baseClass])`.
- **"Some abilities" = the native ones.** Explaining the report needs the slot mechanism: the 3 native slots
  warn, the 2 tactical slots go through `_G.CastCustomLoadoutSpell` and never warn. Enumerate slots by
  mechanism before concluding "the kit is broken".
- **A strict mock reproduces engine errors exactly.** With `__index` erroring on unknown members, the bench
  showed `sallyspect is not a valid member of ModuleScript "abilityBasics"` at `abilityBasics/init.luau:98`
  on the OLD tree and 28/28 green on the new one. Lesson (S59/S64 again): build the bench so it is RED on the
  old code at the exact assertion before trusting its green.
- **Read what the data behind a broken lookup IS before repairing the lookup.** `requestAsset`'s Sally
  Specter interception uses `key1:sub(4)` ("sally" has 5 letters → `sallyspectlyShield`, never matches). The
  obvious fix (`sub(6)`) would have made the shield load the three ICON ids stored in
  `abilityAnimations.sallyspect*` as animations → no animation at all. Reported with the correct fix for
  when real ids exist; not touched.
- **Server nil call hidden behind a surviving connection.** `sallyModule.playShieldSound` never existed;
  the RemoteEvent connection survives the error, so "everything else works" and the error stays invisible
  until someone reads the server Output. Lesson: when auditing an ability chain, grep the dispatcher for
  every function it calls and check the export exists (`git log -S` showed it never did).
- **Behaviour-preserving choice for an undefined feature.** The missing `playShieldSound` could have become
  "replicate the click to everyone" — but the owner already hears two clicks (activation + local marker) and
  would hear a third. Chose the no-op with the one-liner documented in the comment; the owner decides.
- **Documented behaviour change, tested both ways.** Loadout keys now follow the real class
  (`Loadout_sallyspect_Slot3/4`); Sally's keys no longer leak into Sally Specter. The harness has a
  "legacy" variant that is green on OLD and red on NEW on purpose, so the change is visible in the numbers.
- Harness facts learned this session (all reusable; the harness lives in `scripts/s70_harness/`, workspace
  only — not in the repo):
  - `/tmp` is wiped between turns: the Luau CLI goes to `scripts/bin/` (`setup.sh` re-downloads it).
  - The CLI's `require` passes NO arguments to a module (`...` is empty) and insists on a single return
    value → share parameters through a `params.lua` module and end scenarios with `return true`.
  - `task` is nil in the CLI, `_G` is read-only, `os.exit` does not exist → inject `task`, a fake `_G` and
    `shared` through the chunk environment (`setfenv` after `loadstring`); `print`/`warn` are captured.
  - Properties whose default is nil need the NIL sentinel (S66 lesson hit again: `Player.Character`,
    `Players.LocalPlayer`, `Camera.CameraSubject`, `Model.PrimaryPart`); `Name` / `Parent` / `ClassName`
    must be served by `__index` explicitly; `Vector3.Magnitude` / `.Unit` are PROPERTIES, not methods.
  - ".luau" has 5 characters (`sub(-5)`): an off-by-one in `kindOf` silently turned every non-init file
    into "no node" — the tree had 26 nodes instead of 119. Lesson: assert counts when building a tree.
  - The engine runs `ChildAdded` listeners in connection order: `abilities/init`'s cooldown listener
    (connected first) shows the frame, the kit's listener then skips the text → the countdown text appears
    on the next `Value` tick. A mock must keep that order, and a check must not demand the text instantly.
  - Services are children of the DataModel; the top-level repo folders ARE the services (Server →
    ServerScriptService), a directory with `init.luau` is the ModuleScript named after the directory.
  - One scenario per process: the mock's singletons (tags, scheduler, Players, remote log) are module state.

## SESSION 71 — S71 (2026-12-31): defensive order (shield → evasion → health) · Amy Prime counter · Stand panel owner-only · Dante assets
- **"A veces sí, a veces no" is a gate between two messages, not a broken hitbox.** Amy Prime's counter is
  TWO remote messages: `counterStart` on the F press and `counterHit` on the next Heartbeat (0–17 ms later)
  whenever the EXE is already inside the 9-stud radius — which is the normal case for a counter. The
  dispatcher's anti-spam throttle (0.03 s per player) silently dropped the second message: stance played,
  no stun, no cooldown, no error. When the EXE entered the radius more than 30 ms after the press the hit
  landed. Lesson: for an intermittent report, list EVERY gate the two messages pass (throttle, debounce,
  ordering, rate limit, cooldown) and replay the exact client sequence with a virtual clock
  (`tick = 1000 + S.now`, so "same instant" is deterministic). The bench must load the REAL dispatcher — a
  stubbed remote would have hidden the bug.
- **Two client/server definitions of "in range" = big EXEs never hit.** The client tests ANY EXE part within
  9 studs of Amy's root; the server measured root-to-root with a 12-stud cap. Kolossos-sized EXEs were
  detected by the client and rejected by the server. Lesson: when a report says "it detects it but does not
  hit", diff the client's detection predicate against the server's validation predicate.
- **A whitelist keyed on the wrong argument.** The first throttle exemption keyed on the ABILITY name
  (`counterHit`) but the remote's signature is `(abilityName, actionType, ...)`, the ability is
  `hammerAttack` and the action type is the SECOND argument. Lesson: read the handler's signature before
  writing a whitelist; let the bench be red on that mistake (H1 was red until the fix).
- **A chain that was fixed once lives in nine places.** The "evasion first" chain (an earlier session's
  `FIX EVASIÓN V1`) had been copy-pasted into `stunning.luau` (×2), `hitReg.server.luau` (×4),
  `others.luau` (×3) and `actions.server.luau` (×1). Lesson: when changing the semantics of a chain, grep
  for the DATA MEMBER the chain reads (`evasionMeter` / `shieldHealth` on the consumer side), then classify
  every hit: consumer (reorder), display (leave), pre-check (keep the shield exception). Never reorder only
  the sites you remember.
- **Twin tests prove a semantic change without reimplementing it.** The `defense` scenario cuts the REAL
  chain text out of each file between two anchors (OLD = `git show HEAD:`, NEW = working tree) and runs
  both on identical mock values (`displayPlayers.<p>` with health/shield/evasion). OLD red / NEW green at
  the same assertion is the proof; a hand-written copy of the chain would only test the copy.
- **Patch mistakes this session (all caught by a check written BEFORE the fix):** a splice that moved a
  block duplicated an `end` (wrong slice end); the actions patch dropped `local curseDamage = 1` (the
  curse-tick test went red on a nil arithmetic); the choke block in `others.luau` is SPACE-indented inside a
  tab-indented file, so the moved lines keep 15 spaces. Lessons: splice by line range with a
  stripped-content verification of both ends; re-check the declaration lines above a moved block; detect
  the indent style per REGION (the neighbouring lines), not per file.
- **"Owner or Studio" is an auth bypass, not a dev convenience.** The Stand panel's gate
  (`canUsePanel = owner or IsStudio`) also let every second test account in a local server open the panel,
  and the mobile "STANDS" button (`refreshOpenButton`) was shown to everybody because that path never
  consulted the gate. Lesson: gate EVERY entry point (key handler, button visibility, `setVisible(true)`,
  and `ScreenGui.Enabled` as the backstop); trust `UserId` first and `Name` second, never `DisplayName`
  (anybody can pick it).
- **Assets in another game's dump are not in the scripts.** PursuitCore (`nucleo.rar`) keeps Dante's
  portrait and ability icons as ATTRIBUTES/properties (`init.meta.json`: `CharacterIcon`,
  `DangerIcon`; `Image = "rbxassetid://..."` in the moveset scripts), while his animations and sounds are
  Studio-side child instances of the scripts (`script.Swing1`, …) — a script dump cannot contain their ids.
  Lesson: search `.meta.json` and property assignments for `rbxassetid://`, report every id WITH its name
  and its file, and state which asset types are structurally absent instead of guessing.
- **The delivery zip must carry everything uncommitted, not only this session's files.** The S70 files were
  still uncommitted when S71 started (the owner had not pushed them). Lesson: before packaging, compare
  `git status` with the previous delivery; if the previous zip was not applied/pushed, include its files
  again and say so, otherwise applying only the new zip leaves the repo half-updated.
- Harness facts learned this session (bench in `scripts/s70_harness/`, workspace only):
  - `RemoteEvent:FireServer` in the mock must hand the SENDING player to `OnServerEvent` (the engine does);
    players are parented to the `Players` service so `player.Parent` checks in the dispatcher pass.
  - Mock members added for the real GUI/dispatcher scripts: `AttributeChanged` signal, `Rotation`,
    `HoverImage`, `NumberSequenceKeypoint`, `ParticleEmitter.Transparency/Emit/EmitCount`.
  - A path-prefix off-by-one (`sub(1, 19)` for `"Server/game/abilities/"`, 22 chars) misclassified the
    real modules as "other kits" and stubbed them. Lesson: compute prefix lengths with `#"..."`, never by
    counting by hand.

## SESSION 72 — S72 (2026-12-31): speed ledger (Sally's shields) · Dante (portrait, camera, afterimages, rewards, health) · iframe glow · GER
- **Never "restore" a speed; separate the boost from the base.** Every permanent-speed bug of this
  repo came from the same shape: an ability writes an absolute speed and later writes a remembered
  or hard-coded value back. hitReg's slash is additive (-5/-10, later +5/+10); when the two cross,
  the addition lands on the restored base and stays (shield 26/45 -> slash 21/35 -> shield ends
  16/30 -> bleed ends 21/40). The fix is architectural, not another guard: the raw attributes stay
  the untouched base (every slow and every old ability keeps working on them) and a timed boost is
  a MULTIPLIER with expiry (`Server/modules/speedEffects.luau`) published as character attributes
  and applied by the client's single WalkSpeed writer. Attributes live on the character, so a
  respawn cleans them by construction. Lesson: when the owner says "he probado muchas cosas",
  stop patching restores and remove the thing that can drift.
- **Reproduce the owner's sequence with the REAL function text before believing a diagnosis.** The
  twin of `applySharedSpeed` (old vs new) driven by shield -> slash -> end -> restore printed
  "old code left 21 / 40 for good" exactly; the new text never writes a raw speed (0 writes).
- **A dead band plus a snap threshold is a sawtooth under constant motion.** The OM camera's
  height filter followed 25 % of the excess below 0.5 studs and jumped at 0.5: downhill the lag
  grew, snapped, grew... ("pequeño temblor"). Driving the REAL function text with a simulated
  descent at three speeds and measuring the largest per-frame step (0.50-0.60 old, 0.13-0.31 new)
  turned an arithmetic inference into a number. Also add hysteresis to any air/ground switch that
  feeds a filter: `FloorMaterial` flickers on ramps.
- **Three Explore agents in parallel are worth their cost for "where is X and how does it work"
  questions** (camera jitter, iframe glow, GER + afterimages), provided the brief asks for
  file:line evidence, verbatim snippets and explicit NOT FOUND lists, and each conclusion is then
  read in the code before editing. They found in one pass what would have been forty greps:
  `ExeIframeHighlight` (stunning.luau 171-197), `stillCameraHeight` (camera 265-278), the GER
  history wipe (RequiemSystem 235) and six distinct ghost-image mechanisms.
- **A visual fix must ask "who else writes this instance?".** The owner wanted the iframe glow
  outline-only, but the client indicator helpers repaint `FindFirstChildOfClass("Highlight")`,
  i.e. that very highlight when it is the only one, and tween its fill back to 0.8. Setting the
  fill to 1 would have silently reverted with the first indicator; the helpers now skip
  `ExeIframeHighlight` by name.
- **Map the owner's word to the existing mechanic before inventing one.** "El retroceso de GER"
  is a time rewind (PivotTo 4.5 s back + 1 s anchor + 6 s stun), not a knockback: CACHE S60/S61/S64
  say so. The real defects were the history wipe after each rewind and the give-up when the
  history was empty. An EXE attacking from the spot it occupied 4.5 s ago is rewound to that spot
  by design: say it, and let the owner decide whether she wants a push instead.
- **Per-client effects need no new remote when the state is already replicated.** The wingbeat
  afterimages read the tags `dante` + `flying` (the server already manages `flying`) in a small
  LocalScript; every client draws its own images under `workspace.CurrentCamera`, nothing is
  created on the server. That is the answer to "por cliente es mas rapido, no?": yes for visuals.
- **Assets without the game**: `assetdelivery.roblox.com` answers 401 without a cookie, but
  `thumbnails.roblox.com/v1/assets?assetIds=...&size=420x420&format=Png` returns public images. A
  composite of the owner's screenshot with the portrait at the new scale (frame geometry derived
  from the screenshot and the old stats) is enough to sanity-check a size change.
- **Keep an invariant check next to every hand-computed constant.** The first player-list and
  game-over portrait sizes divided by the frame aspect instead of multiplying; the "still square"
  check (width / height ratio of the entry) went red and caught it before delivery.
- **Mistakes in the bench this session (all caught by a red check, none reached the repo):**
  `setWalkSpeed` returns nothing (read `humanoid.WalkSpeed`); a mock character without a Parent
  is correctly refused by the ledger (parent it); `S.drain(3.6)` can stop one float-epsilon before
  an expiry (drain a little past it); `S.drain` fires Heartbeat once, so frame-driven scripts need
  `S.step`; the mock lacked `Vector3.X/Y/Z`, Part `AssemblyLinearVelocity` and the Part properties
  on MeshPart (a MeshPart IS a BasePart: give it the Part defaults through `__index`); `"..." :format`
  is not Luau; `\d` is not a Lua pattern class; a module-level local (`ReplicatedStorage`) must be
  injected into a cut function's environment.
- **"Old" means HEAD: when the owner has committed the previous delivery, its scenarios stop being
  red on the old tree.** Flip their expectations to "both pass" and keep the red proof in CACHE.
- **A server script with a `ñ` identifier has been dead for months** (`movementGuard.server.luau`,
  flagged since S39). Do not "repair" it silently: compiling again would switch the anti-cheat on
  and rubber-band players. Report it, as before.
- **Fetch first, then re-base.** The owner had committed both previous zips, her own data change
  and a file from another chat; the local copy was byte-identical to origin/main, so the stash was
  dropped and the work started from 29f8c13 with a clean tree.

## SESSION 73 — S73 (2026-12-31): lighter Dante ghosts · debug off · stun sound · blade glow · portrait · Cream speed boost fx
- **"Genera lag" is answered by creating less, not by writing faster.** The first afterimage
  script cloned every visible part of the rig including the weapon (12 axe meshes, guitar,
  blade): up to 40 MeshParts per image, 12 alive, every part's Transparency written every
  frame. The fix is an exclusion rule (nothing under `Weapon`, nothing under 0.7 studs, nothing
  invisible), a cap of 18 parts, 5 images instead of 12 and a fade refreshed at 16 Hz. Lesson:
  for a per-client effect, count the worst-case instances and property writes per second
  BEFORE shipping; the numbers (360 parts per frame -> 80 parts 16 times a second) are the proof.
- **"Disable but do not delete" = a constant and an early return at the top of the file.** The
  two Dante monitors also carry automatic safety nets; switching everything off is what the
  owner asked for, so the reply must list what else goes off and how to switch it back. Never
  restructure a 1,300-line file to keep half of it alive when a one-line switch is reversible.
- **The sound of a hit is a convention: read one attacker that already does it.** Knuckles'
  punch plays `playSound(attacker, 'hit')` then `playSound(attacker, 'stun')` on the ATTACKER
  (the sound lives in the attacker's torso and is replicated from there). Dante's kit did the
  same in `stunTarget` so both abilities get it, and only when the stun really landed.
- **A visual that must follow a phase should hang on the state that already replicates.** Cream's
  strong phase is the tag `speedBoostEnabled`; the client listens to the tag's removal instead of
  a new remote message or a timer. The template is cloned per client (Attachment, Part or Model
  alike) with the attach code DarkFlash already used.
- **The rig info sheet in a request is context, not a task list.** It told where the Blade lives
  (`Weapon -> ... -> Blade`, 1.1 x 2.6 x 0) so the glow could be anchored along the blade's Y
  axis without seeing the model; the rest of the sheet (sounds, KeyframeSequences) was left alone.
- **A portrait position needs the frame's geometry, which only the screenshot gives.** The frame
  of the health bar includes the username strip: the visible bar's centre is ~0.74 of the frame
  height, not 0.5. A composite preview over the owner's screenshot showed the square cut by the
  top edge and then sitting on the bar; the owner's next screenshot is the real check.
- **Bench mistakes this session (caught before trusting green):** `text:find` returns two
  values, so `text:sub(text:find(...))` cut a single line; `%"` is not a Lua escape; the mock's
  `Destroy()` left `Parent` set and its `Clone()` left `PrimaryPart` pointing at the ORIGINAL
  part, which made a weld look missing; WeldConstraint / PointLight / Beam had no properties.
  Lesson: when a check about parenting fails, test the mock's semantics with a 10-line probe
  before touching the production code.
- **A cached template must be re-validated.** The Cream effect caches the template the first
  time; the bench destroyed it and put a Model with the same name, and the stale cache cloned
  the dead emitter. One line (`Parent == nil -> look again`) made it robust.
- **Fetch again right before packaging: the owner pushes while you work.** S72 was uncommitted
  when this session started and was pushed ("ewe") while the S73 zip was being built. The clean
  recovery: `git stash push -u` (the `-u` is mandatory: untracked new files abort the merge
  with "would be overwritten"), `git merge --ff-only origin/main`, `git stash pop`; then the
  conflicted files take the stash version (`git checkout --theirs`), and the untracked files
  of the stash come back from `stash@{0}^3:<path>` (the pop does NOT restore them once the
  commit has a file with that name). Verify with `git status` = exactly this session's files.

## SESSION 74 — S74 (2027-01-01): The Kit (PursuitCore) on Dante's architecture · anti-R15 bypass for a non-R15 rig · harness gaps
- **A name-based bypass breaks the moment a second rig reuses the names.** The anti-R15 patch
  (`Server/global/RigConverter.server.luau`, `stabilizeRigPhysics`) deletes parts called HumanoidRootPart / Head / LeftHand /
  RightHand / LeftFoot / RightFoot. The Kit's custom rig is not R15 but uses exactly those names on
  its own parts, so "the Kit is not R15" did NOT mean "no bypass needed": without it the converter
  would have deleted its limbs. Lesson: a protection keyed on names must become a protection keyed on
  identity (`part:IsDescendantOf(proxyRig)`) as soon as a second model appears; keep a regression
  check that a plain R15 avatar is still destroyed.
- **With the source available, the dictionary comes before the code.** The PursuitCore dump let every
  constant (0.2 s, 300 / 150, radius 5, 1.1 / 20 / 3, stun 2 s, knockback 25, flash 0.175) be copied
  instead of guessed, and let the omissions be explicit (auto-aim, points, XP: no TD equivalent).
  Writing the table "original thing -> TD thing" at the top of the module is what makes the port
  reviewable by the owner.
- **Mechanical port of a proven sibling beats a hand-written twin.** The Kit's animator was
  generated from Dante's by asserted substitutions (`gen_thekit_animator.py`): every "expected 1,
  found N" assertion was a real difference to decide on. When a later fix was needed (declare
  `ready = false` in the session table) it went into the GENERATOR; re-running it and diffing showed
  exactly the one intended line. Rule: edit the generator, never the output.
- **Two real bugs only the behaviour bench could see.** (1) `lastShotAt = 0` as "never fired" is a
  date in the past when the clock starts at 0, so the first shot of a session was rate-limited away:
  "never" is `-math.huge`. (2) The death watcher read `health` inside `ChildAdded` of the display
  folder, but morphs parents the folder BEFORE creating `health`: a `ChildAdded` callback sees a
  half-built object, so wait for the child (`WaitForChild("health", 30)`).
- **The mock had four gaps that looked like production bugs.** (a) `playTrack` was defined but never
  bound, so `AnimationTrack:Play` fell into `Tween:Play` ("Tween not bound"): bind every class
  method explicitly and dispatch by class. (b) `SCH.flush` stops when no thread is waiting, so pure
  event-driven code (a `RunService.Heartbeat` animator) never received a frame and "the state never
  changes" was the scheduler, not the script: add an explicit frame pump (`H.pump`) for those tests.
  (c) Asset ids parsed from `rbxassetid://...` are STRINGS; registering the fake assets under number
  keys made every animation "unpublished" (Length 0). (d) The animator follows
  `Humanoid.MoveDirection`, not the root's velocity: a test that only moves the root proves nothing.
  Lesson for every red check: before touching production code, print the animator's own output and
  the tracks it loaded -- three of these four were visible in one debug line.
- **TD facts confirmed from the sources this session.** A ready cooldown has NO instance
  (`cooldowns` destroys the NumberValue at 0), unlike PursuitCore's persistent values: "set every
  cooldown to 0.5" needs `setCooldown` for the running ones and `createCooldown` for the ready ones
  by name. `stunning.ApplyStun(target, duration, source, {vector, duration, power?}, damageKey)`
  with `DAMAGE_VALUES[key] = 0` stuns without damage; the knockback is a `VectorVelocity` with
  `MaxAxesForce = power or (30000, 0, 30000)`. The TD jump cooldown disables the proxy's `Jumping`
  state, so a double jump is a velocity write, not `ChangeState`. `OnClientEvent` passes no player.
  Server selection errors are a `StringValue "selectionError"` on the character, translated by
  `DanteInstallCheck`: new codes need their help text there or the owner reads "unknown code".
- **`luau-analyze` from the CLI has no `--defs`.** The usable recipe (`scripts/analyze.py`): analyse a
  temp copy with a generated prelude `local NAME: any = (nil :: any)` / `type NAME = any` for the
  Roblox globals and types the file uses, keep the file's `--!` directives first, drop the lints the
  prelude provokes, and remember the diagnostics go to stderr (a first version read stdout only and
  reported a false "0 findings").
- **Scope discipline with a sibling that already works.** Every shared file now reads
  `proxyRig = danteRig or theKitRig`; the bench keeps Dante's checks green next to The Kit's, and
  the regeneration diff of the animator was one line. When the pattern is "the same treatment",
  the deliverable is the delta plus proof that the sibling did not move.

## SESSION 75 — S75 (2027-01-01): "The Kit cannot run" · a table shape that feeds two animators · buffs as multipliers · debug for the second proxy character
- **The S74 port shipped a bug the bench could not see: the proxy character feeds TWO animators.**
  The external `TheKitAnimator` reads `dataStorage.animations.thekit.<state>[1]`, but the game's
  GENERIC animator (`animator/animationTables.luau`) reads fixed positions `run[2..4]`,
  `idle[2..3]`, `walk[2..3]` (sprint / injured / exe variants), and `playerSounds` connects to
  those tracks without nil checks. One id per list -> `sprint == nil` -> `mainAnimations.sprint.Changed`
  throws -> the client's morph flow dies BEFORE `movement.setRunningMechanic` is bound. The bench
  was green because it only ever loaded the external animator. Lesson: when a character is driven
  by the standard client flow, put that flow (or at least its table builders) in the bench; a
  "shape check" in the boot report now warns if the lists are short. Dante's entry repeats its ids
  3-4 times for exactly this reason: a convention that looks redundant is a contract.
- **"Cannot run / cannot jump" in a proxy character means "the morph flow died before line 173 of
  animator/init.luau".** Dante's S42 bug (a `WaitForChild("leg1")`) and The Kit's S75 bug (a nil
  track) are the same family. Before touching the rig, grep the flow for what the character's data
  must contain and run the generic table builder on the real `dataStorage` table.
- **A permanent buff in this TD is a multiplier in the speed ledger, never a bigger base.** Two
  client guardians pull `walkingSpeed` / `runningSpeed` back to 16 / 30 (`speedBoosts` and the
  Heartbeat of `movement.luau`), so a base of 19.2 / 36 is undone on the next frame; the ledger
  (S72) publishes `SpeedScaleWalk` / `SpeedScaleRun` and the real WalkSpeed becomes 19.2 / 36 while
  the attributes stay canonical. `duration = math.huge` is a valid "never expires" entry (no code
  change needed); it dies with the character and must be removed when the same model morphs into
  another class. The bench proved both the fix and the clamp it avoids.
- **"20 % more altitude" is not "20 % more velocity".** Height scales with the square of the take-off
  speed, so the double-jump velocity is multiplied by `sqrt(1.2)`. Write the constant as the
  altitude bonus and derive the velocity, or the owner gets +44 % when asking for +20 %.
- **A scope word in a request is a requirement.** "The survivors' jump goes from 1.8 to 1.5 s" was
  implemented in a function every character shares; the first version changed the killers too. The
  shipped version keeps 1.8 s for the tag `exe`. When a shared function is edited, check who else
  calls it before deciding the change is universal.
- **Reuse the drawing convention the owner already knows.** "Like Rouge's sensor" meant a red,
  outline-only Highlight; `soulSight` showed the pattern of a dedicated client-side Highlight
  (local to one player, independent of the shared indicator highlight). The anti-camping rule
  ("only behind a wall or invisible") became: tag `invisible`, or all body parts transparent, or
  every sample ray blocked by a non-character (`RespectCanCollide`, characters excluded). A sample
  point sitting on the observer says nothing and is skipped, not treated as "in sight".
- **Private audio cannot be measured outside Roblox.** Both LMS tracks return 403 on the asset
  endpoint and the public metadata has no length. The right fix for "Dante's timer is wrong" was
  not a better guess but the code path that already measures: `duration = 0` makes the manager wait
  for `TimeLength`. Prefer "let the game measure" over a hand-written constant when the value
  comes from an asset.
- **A second character on the same architecture should reuse the monitors, not get new ones.**
  `DEBUG_ACTIVO = true` plus a small set of helpers (`MONITORED_TAGS`, `kitAttr` for the two
  attribute prefixes, `findMonitoredRig`, `monitoredName`) made both Dante monitors follow The Kit
  with asserted mechanical substitutions (`scripts/gen_debug_thekit.py`, idempotent guard). Their
  safety nets now protect The Kit as well, which is what the owner expects from "apply debug mode".
- **Mock gaps found by the new tests (each looked like a production bug at first):**
  `AnimationTrack:Play` was never bound (fell into `Tween:Play`); `SCH.flush` stops when no thread
  waits, so Heartbeat-driven code needs an explicit frame pump (`H.pump`); `game.Players` dot
  access on the DataModel; `BasePart.Position` of a part nobody moved; `IsDescendantOf`;
  `NumberSequenceKeypoint.new`. Also two Lua traps in the tests themselves: `string.find` treats
  `-` and `()` as pattern magic (use plain `find(..., 1, true)` for log text), and a mock part only
  moves when its own CFrame is set (place the rig's parts with the root).
- **Process.** The owner pushed the S74 zip while this session started; the recovery was the S73
  recipe (compare every file with `origin/main`, `stash -u`, `--ff-only`, drop). The sandbox had
  been recycled (the Luau CLI was gone): reinstall 0.680 into `/tmp/luau` before any compile.

## SESSION 76 — S76 (2027-01-01): The Kit — client bullets with server validation · damage · Save & Load on the TD death flow · anti-ragdoll · a fall that never drops

- **Win — network ownership explains "only one piece rolls".** The explosion gave every piece a velocity on the
  server, but parts that sit next to a player are simulated by THAT player's client: the server's velocity write was
  overwritten on the next frame. `part:SetNetworkOwner(nil)` BEFORE the impulse (in a `pcall`: it errors on
  anchored parts) fixed it. Rule: whenever the server launches something that rests near a player, take ownership
  first. The dump's `LocalEffectsModule/DebrisThrower.luau` gave the velocity ranges (x/z in [-f, f], y in
  [0.8f, 1.3f], spin +-10); the dump has NO Kit-specific gib routine, so that is the reference to quote.
- **Win — "shots must leave the client's body" done as a protocol, not as trust.** The server stopped simulating
  the projectile: `thekitFire(direction)` only opens a shot (rate, state); the client's pellet reports
  `thekitHit(model, position)` once; the server validates (open shot < 3 s, target tagged exe/decoy, hitbox within
  radius of the reported point, impact within 60 degrees of the fired direction, line of sight) and applies the effect
  once per shot. Three details that only the bench caught: (1) the client function that found the target RETURNED the
  model but nobody sent the message — a green-looking function that did nothing; (2) the server looked the hitbox
  up as a DIRECT child of the model, while TD dummies keep `collision` inside the torso / root and morphs put it
  under the rig — look it up at any depth; (3) the dispatcher's 0.03 s remote throttle dropped the hit report sent
  in the same frame as the shot (point-blank) — exempt that action and rate-limit it inside the handler instead.
- **Error — a constant used before its `local`.** `stunning.DAMAGE_VALUES[DAMAGE_NORMAL_KEY] = ...` sat above
  `local DAMAGE_NORMAL_KEY`, so the key was a nil global (table index nil at load). The bench loads the real
  module, so it cannot survive; humans reading a diff can miss it. Keep registrations below the constants block.
- **Error — rate limit stamped before validation.** The first hit reports (invalid ones) consumed the 0.05 s hit
  rate limit, so the valid report right behind them was rejected. Stamp after the cheap checks, before the
  expensive ones (raycast, descendant scan).
- **TD death flow facts (verified by running the REAL `downed.server.luau` in the harness).** The Kit is never
  revive-eligible (Fragile), so health 0 goes straight to `handlePlayerDeath` (state DEAD, tag `dead`,
  `forceGroundAndFreeze`, spectator after 6 s). A revive from DEAD exists through ONE door only: the health bar
  going above 0 -> `handlePlayerRevived` (tag `alive`, root unanchored, the TD revival bonus = `iframes` tag +
  speed for 10 s). Two traps for any "come back" ability: `forceGroundAndFreeze` keeps polling for up to 7 s and
  anchors the root when it finds ground, so an early revive can be re-anchored (guard: unanchor while the window
  lasts); the spectator screen appears at 6 s, so a "press SPACE to continue" window must end before (5 s). Also
  `rounds.luao`... `rounds.luau` ends the round when nobody has `alive` and health > 0: a waiting-to-load player
  must count as a survivor (same pattern as the King Crimson phantom).
- **Win — a death screen that changes its text safely.** The original `KitDeath` GUI is cloned as is; the line
  to change is found by its words ("retry" / "cannot" / "can't"), its original text stored as an attribute, and
  restored when the wait ends. Replication order is not guaranteed (the health bar can arrive before the
  "waiting" attribute), so the screen applies the mode on show AND on the attribute change. Touch / mouse get an
  invisible full-screen `TextButton` (no SPACE on phones); gamepad gets ButtonA.
- **Win — the fall that never drops.** The re-uploaded `Kit_Fall` asset lost its loop mark: one 0.5 s pass and
  the body fell back to the default pose while still in the air (the "spring" and "falling" reports were the same
  bug). Do not trust asset metadata: sustained base states are forced `Looped = true` and a per-frame net replays
  a track that stopped. One-shot states (jump, die, overlays) are excluded.
- **Win — retro look = timing, not assets.** The rig's original `Animate` cuts instantly (`playAnimation(name, 0)`),
  waits 0.4 s after a jump before the fall (`n4 = 0.4`), and plays a footstep sound on every keyframe from
  `FeetAttach`. Those three rules, re-implemented in the external animator plus the `lookAt` snap of the original
  passives, restored the PursuitCore feel without touching the owner's animations.
- **Luau reminder — `and` / `or` do not promise an evaluation order.** `X ~= nil and X[k]` and `a == "x" or X[m][n]`
  can index the nil table. When a lookup feeds a second lookup, write explicit locals and `if`s (the dispatcher's
  exemption now does). And when a test slice errors on a variable, check that the slice STARTS where that local
  is declared: `ultimoAbilityFire` sat above my slice start and produced a false alarm that cost a rewrite.
- **Re-wiring hazard.** Ability modules are wired again for every character; `BindToRenderStep` with a fixed name
  would error the second time. A plain `RenderStepped:Connect` that returns early when idle is enough. Likewise a
  `require` at the top level of a passives script must be protected: a broken helper module must not take the
  double jump, the sense, the death screen and the turn down with it.
- **Harness lessons (mock fixed in 7 places).** `local x = f()` keeps only the FIRST return value (use
  `table.pack`). `H.flush` stops when no thread waits, so it does not advance the clock for event-driven code:
  use `H.pump` for pure time gaps. After `H.reset()` the globals `workspace` and `H.world` are stale: re-fetch
  with `game:GetService("Workspace")`. Mock gaps fixed: ValueBase `Changed` carries the NEW VALUE (Instance.Changed
  carries the property name — `downed.server` relies on the former); `BindableEvent.Event` must be the same signal
  `Fire` uses; `CFrame.new(pos, lookAt)`; the mock indexes children by name when parented, so a renamed instance
  is not found by `FindFirstChild` (walk `GetChildren`). Mock quirks to remember: `FireServer` delivers the LOCAL
  player as first argument (never pass one); `CFrame.Angles` uses another sign convention (build camera poses with
  `CFrame.lookAt`); `CharacterAdded` is never fired by the mock (fire it); `Players.LocalPlayer` must exist for
  client-side scripts; `isStudio` is true by default (flip `SPB.world.flags.isStudio` to test the live rules).
- **Process.** The owner pushed S75 while the session started: same recipe as before (compare with `origin/main`,
  `--ff-only`). The Luau CLI had been recycled again: reinstall 0.680 into `/tmp/luau`. `luau-compile` without
  `--binary` prints the whole bytecode on success: always redirect to /dev/null and test the exit code.
- **Verification.** Three benches on the real sources: 213 + 111 + 160 = 484 checks, 0 failed; compile OK on the 15
  files; the analyzer adds no finding against the base versions.

## SESSION 77 — S77 (2027-01-01): The Kit — always-exploding death with a 10 s continue · left-click pistol · area +50 % · Save & Load reworked (1 s / 5 s / for ever, 3 loads in LMS with the X) · revive effects + anti-camp · PursuitCore stun ragdoll · Kolossos blocks and grabs · the decoy ignores The Kit

- **Win — a convincing death and a second chance without fighting the TD death flow.** The body now ALWAYS explodes
  (the debris model of S76), but when a save exists the real rig is not removed: it is hidden (transparency 1, values
  kept per part) and stays attached to the dead character while the wait lasts. Continuing is still the one revive
  door of `downed.server` (health bar above 0 -> `handlePlayerRevived`), so the proxy, the tags and the round logic
  never leave the TD's own state machine. The corpse is simply the debris: nothing removes it when the player
  continues, so it lies there until its own `Debris` lifetime ends. No key within 10 s: the rig is destroyed then
  (the real death), the save is cleared and the spectator screen is shown.
- **Win — a 10 s window that is longer than the TD's 6 s spectator timer.** The timer only checks the player state
  (DEAD) and shows the screen; the kit module polls every 0.25 s while the wait lasts and hides it again. On the
  timeout it shows the screen itself. Rule: when you extend a window past an existing timer, own the timer's effect
  for the whole window instead of assuming it will not fire.
- **Win — replace the TD revival bonus, do not fight it.** `applyRevivalBonus` (10 s `iframes`, +10 walk speed)
  runs inside the revive. The kit captures the base speeds BEFORE touching the health bar, reverts the stats with
  `gui.changePlayerStats(base)` right after, removes the `iframes` tag after 2.5 s, and adds its own +30 % as an
  entry of the real speed ledger (`speedEffects.apply`, id `thekitRevive`) so it multiplies on top of the +20 %
  passive instead of overwriting it. The TD's own delayed revert (base speeds at 10 s) is harmless.
- **Win — "the X like Sally's shield share" = the framework's own two marks.** The server sets a PLAYER attribute
  (`TheKitSaveExhausted`, replicated for free), the client shows the button's `disabled` child and sets
  `enabled = false` on both (PC + mobile) buttons, re-read on the attribute signal and in `cancelSave`. Study how
  the existing block is done before inventing a new one: here it was two lines of framework convention.
- **Error caught by the bench — the ragdoll that never toppled after a push.** `beginPursuitCoreRagdoll` returned
  early when the body was already tagged `ragdolled`. But `applyStunEffectsToCharacter` tags the body BEFORE
  `ApplyStun` pushes it, so the "topple once the push ends" call (the only reason the duration was passed) never
  ran. Rule: a guard that is right for the first call is wrong for the second one with new information — split
  "already down" from "nothing new to do".
- **Win — stun = ragdoll, only for two characters, without touching the other stuns.** The Kit and Dante have no
  stunned animation; in PursuitCore being stunned IS falling limp. A tiny classifier (`thekit` or `dante` tag)
  at the end of the stun's effect applier, at the start of its remover and after the two knockback calls gives
  them the TD's own knockdown (tag `ragdolled`, `PlatformStand`, a tumble) for exactly the stun's lifetime. Never
  hook it into `ApplyDamage`: that is a push without a stun, so nothing would ever end the limp body. The
  anti-ragdoll client already skips a `ragdolled` character (S76), and the animator plays the downed pose for the
  tag, so no new state was needed anywhere else.
- **Win — Kolossos could not grab the proxy characters at all.** `initiateGrab` needs a neck: `Torso.Neck` or
  `torso.neck`. PursuitCore characters are an invisible proxy with the rig welded to the root — neither exists,
  and the grab cancelled in silence. Fallback to the root (`PrimaryPart`) for those two tags only. "Rag doll" for
  The Kit = hold at neck height + a `Heartbeat` sway scaled by Kolossos's speed + a tag (`KitLimpGrab`) that the
  animator maps to the downed pose; everything is undone in `cleanupGrab`. The proxy cannot flop limb by limb.
- **Win — block rules per attack, in the attack's own code.** The TD's blocked-hit convention lives in each attack
  (Sonic's drop dash): spend the `blocking` tag, play `blocked`, stun the ATTACKER 1.5 s with a knockback away.
  Copying that at the top of the charged bullet's `stunTarget` and of Dante's `stunTarget` blocks exactly those;
  the pistol path goes to `ApplyDamage`, which has no block logic, so it is "not blockable" by simply not adding
  anything. The blocked PursuitCore attacker now falls into the stun ragdoll automatically.
- **Win — a nerf that is two conditions.** The decoy picks prey in two loops over `GetTagged("alive")` (random draw
  and sensing); both skip the `thekit` tag. The third loop (dodge) only reacts to survivors the sensing loop saw,
  so it needed nothing — check who fills the table before adding a third condition.
- **Harness lessons (cheap ones this time).** (1) A slice loaded with `loadstring` keeps the BUILT-IN `typeof`, so a
  mock instance is a "table": the harness renames `typeof(` to `typeof_mock(` for real scripts — do the same gsub
  for slices. (2) The mock `CFrame` has no `Rotation` property (nil compares equal to nil): measure a tilt through
  `UpVector` against `Vector3.new(0, 1, 0)` (`Vector3.yAxis` does not exist either). (3) `os.clock()` restarts at
  0 after `H.reset()`: code guarded by "now - last < cooldown" with `last = 0` returns early during the first
  second of a test — pump past it (in the game the server's clock is far ahead). (4) Instrumentation printed from
  inside a slice goes to the mock's captured output, not to stdout: pass the real `print` (`_G.print`) as a
  parameter. (5) Write the expected values from the timeline, not from the intention: three "failures" were the
  test reading the i-frames after pumping 6.5 s, the corpse at 4.9 s of its 6 s, and the grab damage after one
  tick too many. Print the virtual clock around a suspicious check before touching the code.
- **Rule re-confirmed — the first bench run of a reworked feature is mostly test plumbing.** Two `gui` mocks (one for
  the module, one for the real `downed.server`) hid the TD's calls from the test; `GRAB_COOLDOWN` at virtual time
  0; a `blocking` tag left on the target for the next cycle; a `TheKitLoadPending` attribute not cleared before
  the "no save" death. None was a product bug. The product bugs were three: the topple-after-push guard, the death
  screen looking for its template inside the rig the server had just removed, and the Die sound playing twice.
- **Process — deliver every file that differs from `origin/main`, not only the ones of this session.** The owner
  had not applied S76 yet; the S77 zip therefore carries the S76 + S77 sets together (20 code files) and the guide
  says so. Golden rule 2 ("only modified / created files") is about the REPO, not about the session.
