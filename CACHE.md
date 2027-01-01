# CACHE.md — Repository Knowledge Cache (GuardiaSoulHub / "The Disaster")

> PURPOSE: Master AI cache of the repo. Read this FIRST every session to know
> what every file does and where things go (Golden Rules 4 & 5). Written in
> English (user request). ALWAYS include this file in the delivery zip.
> Last updated: 2027-01-01 (Session 77 — S77: THE KIT, eleven owner points: the death ALWAYS explodes
> (also with a save) and the real body waits HIDDEN for 10 s ("PRESIONA ESPACIO PARA CONTINUAR"); on continuing the
> corpse of the previous body stays on the ground 6 s; the Pistol is also activated and fired with the LEFT CLICK
> (dual bind); impact area of every shot +50 % (hit radius 5 -> 7.5 studs, client and server); Save & Load reworked:
> the save lasts for ever until he dies, casting costs 1 s and the save can only be moved every 5 s, loading costs
> nothing; in LMS only 3 loads, then the ability is blocked with the X (Sally's method, player attribute
> `TheKitSaveExhausted`); on revive 2.5 s i-frames + 30 % speed (the TD's 10 s bonus is undone) and the anti-camp:
> 4 s untrackable (tag `KitUntrackable`, the killer's indicator drops him) + stun 2 s / knockback 45 to every killer
> within 30 studs of the star; PursuitCore STUN RAGDOLL (The Kit and Dante fall limp on every stun, tag `ragdolled`,
> the animator shows the downed pose); Kolossos blocks Dante's moves and Kit's charged shot (attacker stunned 1.5 s and
> pushed back) but never the pistol shots; Kolossos can now GRAB the proxy characters (The Kit hangs limp, tag
> `KitLimpGrab`, the hold sways); the Sonic.exe decoy never hunts The Kit. 5 more files touched (stunning, hitReg,
> decoyAI, dante, indicatedDetector) on top of the S76 set; 213 + 112 + 190 + 161 checks. See §47.
> Previous (Session 76 — S76: THE KIT, nine owner points: bullets simulated by the CLIENT from
> the gun (the server only validates fire + impact), bullets damage the killer (normal 1.6, charged 45 -> 25 by
> distance), free aim where the camera looks (70 degrees pitch limit), real shiftlock only while firing with the OM
> lock, retro animations (instant cuts, 0.4 s before the fall, footsteps) and a fall that never drops (sustained
> loop), retro body turn, the beta ability Save & Load (E saves, SPACE on the death screen loads, 30 s cd), a death
> explosion whose pieces all fly and roll (network ownership), the anti-ragdoll rewritten (no accidental trips, the
> stun ragdoll untouched) and the 1.5 s jump cooldown for the killers too. 13 modified + 2 created files, 213 + 111 +
> 160 checks. See §46. (Its Save & Load rules were replaced by S77 — see §47.)
> Previous (Session 75 — S75: THE KIT follow-up: the bug "cannot run" fixed (the
> generic animator needs idle/walk x3 and run x4 in dataStorage), the owner's animation ids, debug mode
> ON and following The Kit, permanent +20 % speed through the speed ledger, the "sense" passive (red
> outline of a hidden killer), double jump +20 % altitude, survivor jump cooldown 1.5 s, death explosion,
> The Kit's LMS music (180 s) and Dante's timer measured from his track. 9 modified files, 156 + 109
> checks. See §45.
> Previous (Session 74 — S74: THE KIT, the second PursuitCore character, built on Dante's
> proxy-rig architecture: his own non-R15 rig welded to the invisible avatar with the anti-R15 bypass extended
> to it; Pistol [F, held] (0.2 s per shot, hits delay every EXE cooldown to 0.5 s) and Charge Up [Q] (charge
> 1 s, Q cancels, the next shot stuns 2 s with knockback 25); passives: double jump, death screen; Fragile
> (health 15, no revives). 14 modified + 6 new files, 156-check bench. See §44.
> Previous (Session 73 — S73: Dante's wingbeat afterimages made lighter (body only, 5 alive,
> fade at 16 Hz); the two Dante debug monitors switched off with `DEBUG_ACTIVO = false` (files kept);
> Dante's blows play `hit` + `stun`; the weapon's Blade glows (light + beam + Neon) during the Quick
> Swing; the health-bar portrait lowered onto the bar; Cream's new per-client effect `Cream Speed boost`
> while the strong phase lasts. 6 files on top of the uncommitted S72 set, 457-check bench. See §43.
> Previous (Session 72 — S72: new SPEED LEDGER (`Server/modules/speedEffects.luau`):
> timed speed boosts are multipliers with expiry published as character attributes and applied by the
> client; Sally's shields use it, which removes the permanent-speed bug (raw speed is never written);
> Dante: portrait sizes, slope camera shake, wingbeat afterimages per client, landing i-frames and
> speed rewards, Quick Swing speed, health 125; iframe glow outline only; GER keeps the EXE history and
> its clones are fewer / slower / longer lived. 14 files, 424-check bench. See §42.
> Previous (Session 71 — S71: defensive order of the EXE hits is now SHIELD -> EVASION ->
> temporal -> health at all nine chain sites; Amy Prime's counter lost its `counterHit` to the 0.03 s
> remote throttle whenever the EXE was already inside the radius (impact messages exempt + server range
> 12 -> 18); the Stand panel is owner-only (no Studio bypass, mobile button gated); Dante's asset ids
> extracted from nucleo.rar (portrait 84006223734377). 7 code files, 252-check bench. See §41.
> Previous (Session 70 — S70: SALLY SPECTER abilities "must be wired": the ability router
> remapped sallytrue but not sallyspect, so `require(script.sallyspect)` died and Sally's kit was never
> initialised (3 native slots warned "Nativa sin cablear"); the tactical slots read Sally's loadout keys
> instead of Sally Specter's; the server called a `sally.playShieldSound` that never existed. 3 code files,
> 172-check mock bench on the real sources (red on the old tree). See §40.
> Previous (Session 69 — S69: SIX OWNER TASKS on clean code — options hub locked to the
> owner (only "Bajos Recursos" for normal players, server-side too), Final Escape zone jump rebuilt with a
> prepare/ready protocol + the round intro on every zone, Kolossos laugh restored, selection list wraps
> tails↔dante, and 7 behaviour-preserving performance/leak fixes (GER history recorder gate, cooldown
> replication 1 write/s instead of 10, DoomWings scan, KingCrimson capture, dead "movement" packets,
> healthbars HUD walk, kafFireworks coroutine leak). 12 test files / 480 checks green. TWO REPO SCRIPTS DO
> NOT COMPILE (movementGuard ñ identifier, springHandler_HILLTOP extra `end`) — reported, not fixed. See
> §39. Previous (Session 65 — S65: BLOCK 1 REWRITE of the decompiled client, part 1 of 2 — twin-run verification harness built (OLD git HEAD vs NEW working tree, identical traces), ALL 33 ability files of Block 1 rewritten (framework + the sonicexe/kolossos/tailsdoll/amy kits) and verified by the main session: compile, luau-analyze, static EQUIVALENCE and byte-identical twin runs on the 4 kit units; the root/secondary modules (downed, revive, continue, mobileButtons, healthbars/*, secondary/*) of Block 1 are NOT rewritten yet — see §35 for the exact per-file status. Previous (Session 64 — S64: GER — "hay errores en el
> apartado de Ger el spindash" + "algunos ataques ignoran el estado inmune
> de Ger". THREE root causes, all verified in code and reproduced by the
> bench on the OLD tree (37 failures) and fixed (121/121 on the new one):
> (1) the EXE's spindash was INVISIBLE to GER — the detectors list a
> `spindash` tag that nobody ever set and look for a `spindashBoost` object
> that the CLIENT creates (never replicates) → no Return to Zero; fixed by
> a server-side `spindash` tag in `others.spindash` (removed on every end
> path) + the counter now ends the server-side spindash (`others.cancelSpindash`);
> (2) GER's immunity was two shared tags (`iframes`/`invincibility`) set ONCE,
> and ~15 TD systems remove those tags unconditionally when their own window
> ends (amyBoost 20 s, hammer spin, hitReg's 7 s hit window, downed, KC, the
> stand cleanup...) → Amy exposed while the server still believed GER was on;
> AND the damage engine (`stunning.ApplyStun/ApplyDamage/Ragdoll`) only
> honoured those tags on EXEs. FIX: a dedicated `GERShield` attribute +
> tag guardian (`StandPowers.applyGerShield / clearGerShield / isGerShielded`,
> both GER paths use it) + the engine gates every entry point on it (system
> stuns, self-stuns, "Requiem" and "AdminChaos" still pass) + hitReg and the
> 4 direct-damage gates of others.luau read it; (3) lifecycle: GER state
> survived the round (no tags on the new character; the owner could be
> rewound by her own stale GER when she was the EXE), a respawn lost the
> shield, a protected target was never honoured by the engine. Now: round
> start/end reset GER and tell the client, respawn re-applies, a leaving
> target falls back to Amy, never against the owner, 2.5 s per-EXE
> auto-cooldown (manual trigger bypasses it), the invisible-EXE branch no
> longer hangs on the non-existent `game.others`, the reflected damage is
> read BEFORE the attack tags are stripped (spindash = 20). Also answered:
> recoding the whole decompiled TD client is possible but not advisable as
> one shot — see §34.8. See §34. Previous (Session 63 — S63: THE ROUND ENDED at the
> illusion's 0 — the owner was right: the round system. `rounds.luau`'s
> absolute check (health ≤ 0 AND blood ≤ 0 → dead tag + round end) forgot
> that a FRESH survivor's blood value is 0 (morphs.server creates blood = 0;
> it only fills when downed), so the fake bar 0 + fresh blood 0 ended the
> round and tagged Amy dead (hence her respawn). FIX: one condition — the
> round-end check now skips a displayer marked `KCPhantom` (the S62 illusion
> mark): no dead tag, no round end, no respawn. 203 checks. See §33.
> Previous (Session 62 — S62: the fake bar downs Amy on HER
> OWN screen — client side. The S61 install was complete, but the CLIENT
> downed system (StarterGui/client/downed.luau) listens to her own
> displayPlayers health and at 0 puts HER in the downed state (crawl, camera,
> HUD) no matter what the server says. FIX: the phantom now marks the
> SCOREBOARD folder (displayPlayers.<p>.KCPhantom = true, replicated), the
> client downed system and the client blood pool both honour the mark (no
> downed state, no blood pool under the invisible Amy — it would also leak
> her real position), the third server entry point (handlePlayerDowned) is
> guarded too, and stopPhantom clears the mark BEFORE restoring the bar so
> the change arrives clean. The round cannot end from the illusion (the
> round-end check needs health ≤ 0 AND blood ≤ 0; the illusion never touches
> blood). 196 checks. See §32. Previous (Session 61 — S61: STAND FIXES after the owner
> tested S60: (1) the King Crimson ghost is now believable — the TD's own blood
> FX (`bloodyHitParticles`) + the rig's `hit` sound on every phantom hit, a
> hit-iframe window like a real hit survivor (4 s, a bit shorter than the real
> ~7), and at fake 0 a death cue (double blood + a low loud death cry) while
> Amy never really dies (downed.server guarded in BOTH entry points — the file
> is REQUIRED, see §31); (2) the laggy clone: both KC pose loops rewrote every
> part at 60 Hz — replaced by the module's server-driven ghost mirror (30 Hz,
> full pose once, then only the parts that move, cached part pairs); (3) the
> GER rewind hung forever: the cooldown module was looked up at
> `ServerScriptService.Server.modules` but the real path is
> `ServerScriptService.modules` — fixed with a non-blocking lookup, the
> counter now rewinds the match by default and Amy Prime can trigger it too;
> the fake-bar accounting bug (restored nothing) is fixed. 182 checks. See
> §31. Previous (Session 60 — S60: STAND SYSTEM REWORK. Owner
> request: QoL rework of the stand panels, only Amy controls the stands, a
> total The World (projectiles, sounds — not the music — effects, match
> time) with the owner choosing whether she is frozen as EXE, King Crimson
> "nota falsa" (hits on Amy are shown — bar to 0, ghost falls — but nothing
> real happens and all returns), GER counter that now damages (reflect,
> piercing anti-stun / i-frames) plus the full GER rewind of the whole match
> (positions, bars, cooldowns, stuns, projectiles; configurable, manual), and
> a precise Sticky Chaos. DESIGN: NEW shared engine `Server/game/misc/
> StandPowers.luau` used by the shared stands AND Amy Prime's own powers;
> options as `StandOpt_*` attributes saved in the stand registry; the engine
> (`stunning.luau`) gained the "Requiem" bypass, the phantom hook
> (`KCPhantom`), the frozen-attacker gate and the stun rewind/hold API; three
> tiny owner-file edits (rounds timer, cooldown pause, downed guard). 13 code
> files (1 new). 478 checks on the REAL sources (174 S60 + 89 + 193 + 22),
> the four client scripts smoke-loaded under the mock. See §30. Previous
> (Session 59 — S59: EXE IFRAME V3 + EXE STUN CRY.
> Owner request (after confirming S58: "todo parece marchar a la
> perfeccion"): (1) the EXE's 'stunned' cry must play when it is stunned
> (Dante stunned it and the EXE stayed silent); (2) the EXE iframe system
> changes: a GOLD Highlight while it has the anti-stun window; the anti-stun
> now only blocks the STUN while DAMAGE still gets through; the REAL
> iframes ("los de toda la vida") show a RED Highlight and are reserved for
> specific abilities/functions; the anti-stun window starts whenever the EXE
> recovers from a stun and lasts 4 s; real iframes always have priority over
> the anti-stun and REPLACE it; survivor iframes stay exactly the same.
> ROOT CAUSES: the cry played only when the stun came WITHOUT knockback
> (`if not knockbackInfo`) and almost every ability pushes (Dante included)
> → the EXE stayed silent; the old window was ONE gate consulted before the
> damage block, so it blocked damage too and gave no visual clue. FIX (one
> code file, `Server/game/stunning.luau`): two layers — real iframes = tags
> `iframes`/`invincibility` on a real EXE (nothing enters, red, priority, API
> `stun.GrantExeIframes(target, seconds)`); anti-stun = attribute window
> `ExeIframeState` kneeling + 4 s standing (damage in, stun out, gold); one
> self-updating `Highlight` per EXE; the cry on every NEW EXE stun. 304
> checks on the REAL sources (89 engine incl. Dante's real module + 193 +
> 22 regression); the bench fails on the previous code at the exact sites.
> See §29. Previous (Session 58 — S58: DANTE BUFF + DAMAGE +
> ANIMATION TAGS. Owner request (one message, golden rules reconfirmed): (1)
> animation "definitive fix" with TAGS — preparar / lanzar / hit keep their
> animation until the tag is removed; (2) Wingbeat must ALWAYS bounce Dante
> up again when it touches an EXE (it hit but he stayed on the ground) and
> the hitbox grows +50 %; (3) when the boost hits a wall Dante must fall by
> gravity instead of staying glued; (4) Dante's attacks now DAMAGE the EXE:
> Quick Swing 13..35 (40 in LMS), Wingbeat 21..47 by flight distance + height
> (40..85 in LMS); (5) passive speed +5 % / +10 % in LMS through the TD
> speedBoost system; (6) Wingbeat must give back the run/walk state it had;
> (7) Wingbeat impulse grows with the camera aim; cooldowns -30 % / -25 %,
> Wingbeat refunds 25 % on hit, aim lasts +3 s. ROOT CAUSES: the bounce
> waited for the server round trip while a ground-level flight lasts only
> ~0.27 s (scan starts at 0.2 s) → the client had already landed; the
> BodyVelocity keeps ordering 80 studs/s INTO the wall with MaxForce 50000,
> the wall friction holds the body; the ability wrote stats.isRunning=false
> and never restored it; the speedBoost guardian + the movement clamp need
> the tags/entries (and the clamp must keep working → per-character cap 33).
> 6 code files; 215 checks on the REAL sources (193 main + 22 passive), each
> bench fails on the previous code at the exact sites. See §28. NOTE: the
> parallel chat's S57 animator fix (EnumItem comparison, §27.6) had been
> overwritten in this cache by the steps S57 — recovered this session.
> Previous (Session 57, steps): S57: DANTE "STUCK ON SMALL STEPS /
> MOVES WEIRD" (the owner's video of 29-12: Dante frozen at the foot of a low
> checkered platform). Two causes found and fixed, both in
> `Server/game/morphs.server.luau` (build S57): (1) the Roblox engine forces
> `CanCollide = true` EVERY FRAME on the Torso/Head/HumanoidRootPart of every
> Humanoid, and Dante's rig has its own Humanoid → the S49 client sweep (which
> runs BEFORE the physics step) could never win, so the wolf's body was
> colliding with the world. Fix = collision group `DanteBodyGhost` (collides
> with nothing) on every rig part EXCEPT the TD hitbox `collision` (queries
> respect groups: docs of RaycastParams/OverlapParams.CollisionGroup). (2) The
> proxy's HRP (the only collider) had its base at 1.68 while Dante's visible
> legs reach 2.68: every step between 1.68 and the real hip (2.2) blocked him
> ("como si las piernas no alcanzaran"). Fix = the invisible HRP takes the
> rig root's height (0.96) WITHOUT moving its centre → base at the hip,
> `HipHeight` = the body's hip (2.2), same mass (density compensated). Also:
> hitbox `CanTouch = true` (buzzsaw/pinball detect through `Touched`), new
> STUCK diagnostic that measures the real step height. Verification: official
> `luau-compile`, `luau-analyze` (no new diagnostics), 29 static checks +
> 99 behaviour checks running the REAL new code under a strict mock.
> See §27. Previous: Session 56 — S56: DANTE ARMS (shared-track
> priority bug: the idle track ran at Action because `stunned` shares its id,
> tying with the ability layer → fixed with the lowest-priority rule + layers
> at Action2 + single-play leap), STILL CAMERA v6 (height stabilizer), TROPHY
> V2.5 (carried trophies massless + non-colliding, up to 6 minis, Swap/Rotate,
> statues animated, cards selectable because the Roblox backpack is HIDDEN
> by default.luau, new client section "Guardados"), LOBBY NO-COLLIDE for every
> rig (collisions.server rewritten). 245-check mock bench on the real files.
> See §26. Previous: Session 55 — S55: DANTE FIX 5 + LMS BUFF +
> "VOID GLASS" GUIS. (1) The 4th "prepare/hit do not show" report is
> solved at the root: those poses are ONE-frame looped animations and
> Roblox reports `AnimationTrack.Length == 0` for them — every earlier fix
> still gated on Length. DanteAnimator S55 plays ability animations as a
> LAYER over the never-stopped base track (no Length gate, engine loop on
> exclusive sustained tracks, never T-pose, preempt on death/stun the same
> frame); it SUPERSEDES the parallel chat's FIX 6 and is server-compatible
> with its ARMA-HITBOX (§25.0, §25.3). (2) LMS passive buff: Quick Swing
> 2.5 s / Wingbeat 4.5 s in Last Man Standing (`LMS_STUN` in
> Server/game/abilities/dante.luau). (3) Trophy Control (GrabClient V3.0),
> the options pill (GUIHub v5.0, new "Trofeos" option) and the six skin
> selectors rebuilt on one design system; the hub ↔ Trophy bridge is
> synced both ways (an integration test caught the hub re-opening a
> closed menu). Test harness + suites now LIVE IN THE REPO under
> `tools/s55_harness/` (`run_all.sh` = 1 147 checks): run it first next
> session. See §25. Previous: Session 54 — S54: DANTE PART 2 SHIPPED (docs
> of its 5th round, FIX 5 + FIX 6, were committed by the parallel chat).
> Both PursuitCore skills ported 1:1 onto TD systems (Quick Swing [E] +
> Wingbeat [Q]): NEW Server/game/abilities/dante.luau + NEW
> StarterGui/client/abilities/abilityBasics/dante/{init,quickSwing,wingbeat};
> the rig's "Hurtbox" becomes TD's "collision" at morph time (morphs
> validatePursuitCoreHurtbox) so every TD hit detector can hit Dante.
> Behaviour bench on the real sources: 394/394 green (incl. the REAL router +
> shortcuts wiring, group H; PROVEN to fail on the previous code, see 24.10).
> FIX 1 after the owner's screenshot: the first zip carried a DEAD wiring
> ("[Abilities] Nativa sin cablear") — dante/init resolves its children from
> its own `script` (§24.9-7). FIX 2 + FIX 3 after her second report: pose T
> (Looped=false on a SHARED track) and Wingbeat dead in ~0.07 s (the dump's
> 0.1 s launch hold, not ported). FIX 4 after her third report: (a)
> wingbeatPrepare played as IDLE and wingbeatHit never played — validateTracks
> lent ability states a sibling PERMANENTLY on the tick 25/60 Length-0 race;
> (b) the hit track was forced `Looped=false` so it played one pass and froze
> instead of "holding until touching the ground" (the original NEVER writes
> Looped — verified in the dump's AnimHandler; the ASSET carries the loop).
> FIX 5 = ARMA-HITBOX (owner's request, 4th round): Quick Swing's hitbox now
> ALSO uses the rig's WEAPON geometry (DanteRig.Weapon), on top of the dump's
> original 4x5x6 box; weapon reports are marked "weapon" so the server exempts
> them from the body cone (§24.9-12). FIX 6 (5th round, her rig card confirmed
> it: prepare/hit are 1-frame looped poses): (a) a Length-0 track is a VALID
> 1-frame pose, so the own track wins even at Length 0 ("no hace esa animacion
> cuando esta en el suelo" — the aim is grounded); (b) exclusive SUSTAINED
> tracks get `Looped = true` engine-side so the pose HOLDS even if the asset's
> loop flag was lost at publish ("dura 1 frame"). NOTE: the owner commits every
> zip VERBATIM (first zip → 28c8a9a, v3 → 9818f77+ccfd53e, v4 → b5bb63d) and
> published the 5 animation ids in dataStorage (NEVER overwrite that file).
> See §24. Remaining Studio TODO: icons only.
> Previous: Session 53 — PART 2 ARCHITECTURE DECISION
> (analysis only, no code): native slots via setupAbilitySlot + logic in NEW
> files; Dante's skills do NOT ride the thief/loadout pool. See §23. Previous:
> Session 52 — S51: STILL OM CAMERA FOR
> PURSUITCORE. The OM camera orbited from the character's HEAD; with Dante
> that head is the invisible proxy's head, animated by the game animator →
> up/down camera jitter. Dante (tag in STILL_CAMERA_TAGS or attribute
> PCStillCamera) no longer exposes a head: the orbit comes from a FIXED
> point above the root. TD characters keep the head-follow camera. File:
> Client/Camara de OM.client.luau (v5, +39 lines). Previous: Session 51 —
> S50: ALL JUMPS USE "jump".
> The owner's video proved the S49 design wrong for her: a running jump showed
> "fall" from takeoff; she wants EVERY jump to show the jump animation, with
> "fall" reserved for real falls — springs/ledge drops and the tail end of a
> jump. DanteAnimator S50 + DanteMovementDebug S50 (build texts). Previous:
> Session 50 — REAL MODEL CARD: the owner's Studio
> dump of Workspace.characters.dante (§20) — AnimSaves hold the original
> animations; rig Animate is an EMPTY stub; HipHeight 2.2 vs tall leg meshes
> → measurement command shipped. Docs only, no code). Previous delivery:
> Session 49 — S49: JUMPS + BODY COLLISION. Normal
> jump → "jump" detected by the Humanoid jump EVENT (0.05 s fade, 0.3 s
> minimum); sprint jump → "fall"; sprintJump state removed; rig parts'
> CanCollide now reverted ON THE CLIENT too. Files: DanteAnimator +
> DanteMovementDebug only). Previous: S48 animation map
> (EXPLICACION_ANIMACION_DANTE.md), S47 external animator, S46 animations,
> S40–S45 movement/jump saga.
> FORMAT CONTINUITY: numbered sections; append new sections per session, do not
> delete old ones.

---

## 1. PROJECT OVERVIEW

- **Repo**: https://github.com/AmyRose21/src — Rojo-style Luau source of the
  user's own Roblox game: a Sonic.EXE "The Disaster" (TD) survival game.
  Internal name **GuardiaSoulHub**. Round-based: EXE killers (sonicexe,
  kolossos, tailsdoll) vs survivors (amy, sonic, tails, ... 25+ chars).
- **Game flow**: lobby → intermission (15s) → map load → selection phase
  (30s, players fire `remotes.morphs` with a character name) → round
  (escape rings / kill / teamVsTeam / finalEscape) → results → repeat.
- **Provenance**: big parts of the tree were rescued from a save-instance
  dump ("UniversalSynSaveInstance" headers). Such files are decompiled and
  some are 2-line stubs: `-- Decompiling is disabled` (LocalScript) or
  `-- [FilteringEnabled] Server Scripts are IMPOSSIBLE to save` (Script).
- **IMPORTANT DISTINCTION (never forget)**: `PursuitCore` (dump in
  `upload/nucleo.rar` + old `StarterGui.rar`) is ANOTHER game (OC asymmetric
  TD, "Terminators vs Users") that the user ports DATA from. Dante is a
  PursuitCore User-class character. The user's repo = their own TD game.
  Do NOT mix the two codebases.

## 2. GOLDEN RULES (from user — full version + history in LEARNING.md)

1. Always `git fetch`/fresh clone on EVERY query. Never trust memory.
2. Delivery zip = ONLY modified/created files (cache+learning always in).
3. Only re-analyze recently edited files, or files I modified before pull.
4. Investigate completely; keep a registry file of the work.
5. Maintain this CACHE.md (English) — mandatory every session.
5b. Write every lesson (wins AND errors) into LEARNING.md.
6. Verify 100%: test until sure; self-check every file I modified.

## 3. REPO / ROJO FACTS

- Rojo conventions: `*.client.luau` = LocalScript, `*.server.luau` = Script,
  plain `*.luau`/`init.luau` = ModuleScript, `*.meta.json`/`init.meta.json`
  = instance metadata (className, properties like `Disabled`, `Tags`).
- No `default.project.json` at HEAD (old `GuardiaSoulHub.project.json` was
  deleted in the Session-38 rollback). Top-level folders map to services by
  NAME: `Server` → ServerScriptService, `StarterGui` → StarterGui,
  `ReplicatedStorage` → ReplicatedStorage, `Workspace` → Workspace,
  `Client` → StarterPlayer/StarterPlayerScripts.
- **Only scripts are versioned.** No .rbxm/.rbxl meshes/models in the repo:
  rigs, GUI instances, ServerStorage assets (`assets`, `maps`, `skins`,
  `characters` after migration), `ReplicatedStorage.remotes`, `displayPlayers`
  etc. exist Studio-side only. References to them in code are normal.
- `Workspace/characters` (a `Configuration`) is moved at boot by
  `morphs.server.luau` to `ServerStorage.characters`, then cloned per morph.
- Character name key = **lowercase everywhere** (`dante`, not `Dante`).
  The user's Studio model is `Workspace.characters.Dante` — in code use
  `dante`. (morphs has a case-insensitive fallback, but tags/dataStorage keys
  are case-sensitive: keep lowercase.)
- Files count at HEAD `771eec9`: 472 tracked (S48 recount; it was 458 at
  Session 39 before the S46/S47 files were added; 473 once S48's
  EXPLICACION_ANIMACION_DANTE.md is committed). Per service: Client 14,
  ReplicatedStorage 43, Server 176, StarterGui 202, Workspace 27, plus root
  files (CACHE.md, LEARNING.md, EXPLICACION_ANIMACION_DANTE.md,
  GUIA_INSTALACION_S41/42/43/45/46/47.md, .gitattributes, src.rar).
- Many scripts are **owner-gated** by hardcoded username (`AmyRose_Dm0`
  UserId 9052988857 = game owner, `SonicTheHedgehog_Dm0`, `SophiaTH_Dm0`,
  `AmigaRoblox1234`, `Galletita_rrellena`, `Manuel_Patrick431`, `wxaa_flire`)
  and self-destroy otherwise. Studio usually bypasses the gate.

## 4. DIRECTORY MAP (quick locator)

| Path | Role |
|---|---|
| `Server/game/` | THE game core: rounds, morphs, combat, abilities, misc systems |
| `Server/game/abilities/` | Server-side per-character ability modules |
| `Server/game/misc/` | Grab-bag systems: hitReg, downed, anticheat, variant skins, stands, ranking |
| `Server/game/mapMechanics/` | Per-map events + hazard damage core |
| `Server/admin/` | Active moderation panel + old (disabled) panels |
| `Server/modules/` | Shared libs: cooldowns, LMS music, hammer resolver, webhook, Firebase |
| `Server/global/` | R15 rig converter + chat admin command modules |
| `StarterGui/client/` | Master bootstrap + all client systems |
| `StarterGui/client/dataStorage.luau` | **Client data bible** (chars, icons, anims, sounds, HUD) |
| `StarterGui/client/selection/` | Character-select screen |
| `StarterGui/client/abilities/` | Client ability framework + per-char folders |
| `StarterGui/client/animator/` | Custom Animate replacement + movement/Stats bridge |
| `StarterGui/client/secondary/` | HUD, effects replication stack, map mechanics |
| `StarterGui/client/indicators/` | Outlines/tags/radar + 10 detectors |
| `Workspace/characters/` | Character MODELS (dante, maria, vanilla) → moved to ServerStorage |
| `ReplicatedStorage/dummies/` | Selection/continue screen display models |
| `ReplicatedStorage/Modules/` | Legacy Genshin-style FX showcase framework (not live TD) |
| `Client/` | StarterPlayerScripts: wings engine, OM camera, GUIHub, anti-cheat |

## 5. COMPLETE FILE MAP (all 458 files; [c]=LocalScript [s]=Script [m]=ModuleScript)

### 5.1 ReplicatedStorage/ (41 files)

- `dummies/continue/vanillaexe/` — Model + `anim.client.luau` [c]: decompiled
  R6 Animate for the continue-screen Vanilla.exe dummy.
- `dummies/selection/maria dummy/` — Model + `Footstep.client.luau` [c]:
  material→footstep-sound mapper for the selection dummy (mirror of
  `Workspace/characters/maria/Footstep`).
- `Modules/Shared/Velocity.luau` [m] — BodyVelocity knockback factory
  (used by Client init + RockModule).
- `Modules/Shared/MockPart.luau` [m] — invisible anchored part factory
  (Server/Main only).
- `Modules/Shared/Bezier.luau` [m] — quadratic bezier (Server/Main only).
- `Modules/Shared/Abilities.luau` [m] — dead stub `{B='Fireball'}`, no consumers.
- `Modules/Auxiliary/CameraShaker/{init,CameraShakeInstance,CameraShakePresets}.luau` [m]
  — Sleitnick camera shake library (Genshin-preset names). Templates only.
- `Modules/Auxiliary/LightningBolt/{init,LightningSparks,LightningExplosion}.luau` [m]
  — Quasiduck procedural lightning. Templates only.
- `Modules/Auxiliary/RockModule.luau` [m] — debris/crater VFX. Templates only.
- `Modules/Templates/AbilityTemplate.luau` [m] — blank ability-FX boilerplate.
- `Modules/Templates/Abilities/Xiangling.luau` [m] — demo FX module invoked
  by `Assets.Remotes.FX` (place-file remote) via `Client/Client/Replicator`.
  **The whole `Modules/` tree is legacy demo, NOT the live TD ability system.**
- `VFX Auras/Dummy/` — asset-only dummy model for aura previews (2 meta.json).
- `skyboxes/DeadReception/Properties.luau` [m] — Lighting preset data;
  folder referenced by maps.luau + client enviroment/replication.
- `Efectos nuevos de TD/Amy Ring Portal/` — MeshPart + 2 scripts [s]:
  pink color-cycle glow + spin; cloned by AdminStickyChaos portals.
- `Efectos/Folder de Efectos/Efectos Polvo/Pixelate_Particle/` — dust Part +
  `Script.server.luau` [s] syncing emitter color to BrickColor.
- `Efectos/Model/` — empty model container (meta only).
- `Model/Part.f87d/**` (8 files) — copied qTexture night-lights free model
  (Zeimi/Retsatrophe) with BROKEN APIs and a fully duplicated nested copy.
  Dead code — do not use as reference.
- `Sonic Clasico/` — asset model (Classic Sonic) + decompiled collider JSON
  module (`Body/self.Collider.luau` [m]). No consumers.

### 5.2 StarterGui/ (200 files)

Root:
- `donations.client.luau` [c] + meta — donation board UI (**disabled** via meta).
- `announcements.client.luau` [c] — admin announcement typewriter feed
  (`remotes.announcement`).
- `Dark Flash.client.luau` — **EMPTY FILE** (dead; real one in client/).
- `StarterGui.rar` — binary backup archive (old PursuitCore dump subset).

`client/` root-level (bootstrap + data + 37 systems):
- `init.client.luau` [c] — **master bootstrap**: wires every subsystem with a
  giant argument bundle (remotes: morphs/actions/abilities/hitReg/gameStats/
  expressions/headRotation/blink/replication/infect/abilityCooldowns/
  movement/playerSounds/unreliableReplication). Also Amy Prime global music muter.
- `dataStorage.luau` [m] — **CLIENT DATA BIBLE** (see §6.2).
- `default.luau` [m] — core defaults: removes CoreGui items, device detector,
  mobile jump/ability buttons, movement replication (0.03s CFrame stream via
  `remotes.movement`), reset button, debug GUI, torso tilting, jump cooldown,
  ping/FPS stats.
- `mobileButtons.luau` [m] — mobile HUD button factory (icons from dataStorage).
- `CharacterLoadoutGUI.client.luau` [c] — "Arsenal V5" loadout editor (key L),
  cloud keys `Loadout_<char>_<slot>`, casts via `_G.CastCustomLoadoutSpell`.
  [S69: OWNER-ONLY — the script destroys itself for everybody else (§39)].
- `SpellThiefGUI.client.luau` [c] — Spell Thief HUD (30 spells, V cast,
  `SpellThiefRemote`: CastStoredSpell/ApplyCustomCooldown).
- `GrabClient.client.luau` [c] — owner-only trophy/grab menu (`GrabEvent`).
- `PlayerHammerGUI.client.luau` [c] — Amy hammer arsenal GUI
  (`PlayerHammerRemote`, `GetCustomHammers`).
- `{Amy,Sonic,Rouge,Sally,Manuel,Shady}VariantGUI.client.luau` [c] — 6
  owner-gated skin menus → `<X>VariantChange` + `morphs` + `Get<X>Variants`.
- `AmyExpressionsGUI.client.luau` [c] — owner facial expression panel
  (`expressions` remote).
- `AmyStandManagerGUI.client.luau` + `SharedStandReceiver.client.luau` [c] —
  stand lend/revoke + receiver cast (`StandShareRemote`, key V).
- `TheWorldClient.client.luau` [c] — Za Warudo time stop (key U, `TheWorldRemote`).
- `KingCrimson.client.luau` [c] — Epitaph/Time Erase with 2.5s ghost replay
  (keys T/Y, `KingCrimsonAction`). [S69: the per-frame pose capture only runs on
  Amy Prime / owner clients (§39)].
- `RequiemClient.client.luau` [c] — GER Return-to-Zero rewind (keys G/H/J,
  `RequiemAction`).
- `AdminStickyChaosUI.client.luau` [c] — portal stand panel (key X,
  `AdminStickyChaosRemote`).
- `DarkFlashUI.client.luau` [c] — owner test AoE (`DarkFlashTest`).
- `SuperFormInput.client.luau` [c] — Super Form + flight (P/R,
  `ToggleSuperForm`).
- `SuperGhostEffect.client.luau` [c] — pink afterimages for super players.
- `Anti-Ragdoll.client.luau` [c] — BodyGyro + state forcing anti-ragdoll.
- `GlobalAudioPreloader.client.luau` [c] — batch preloader (skips music in
  LowResourceMode).
- `HitboxDebugger.client.luau` [c] + meta — hitbox visualizer (**disabled**).
- `SoulLogClient.client.luau` [c] — temp diagnostic (soul system).
- `DiagnosticoEscudo.client.luau` [c] — temp shield diagnostic (was removed
  once; re-added by rollback — candidate for deletion).
- `FinalEscapeFix.client.luau` [c] — client fixes for finalEscape zones
  (`finalEscapeZone` remote, chase music/camera cleanup). [S69: v2.0 — handles the
  `(name, "prepare")` zone jump: HUD/camera back, map environment, intro with the map
  name, answers `(name, "ready")`; marker `[FINAL ESCAPE v2.0]` (§39)].
- `StudioDefaultSettings.client.luau` [c] — Studio-only dev defaults.
- `LowResourceMode.client.luau`, `AmyPrimeVisuals.client.luau` [c] —
  self-destroying stubs (moved into `Client/GUIHub`).
- `continue.luau` [m] — death "CONTINUE?" arcade screen (`remotes.infect`
  Restore/Shatter; dummies from `ReplicatedStorage.dummies.continue`).
- `downed.luau` [m] — downed HUD + crawl boost.
- `revive.luau` [m] — revive prompt + `actions:FireServer("revive", target)`.

`client/buttons/` — AFK toggle, settings panel (volumes, OM camera toggle,
mobile button editor), spectate + full freecam engine (3 modules).

`client/selection/` — **character select screen**: `init.luau` (tag
`selecting` activates; candidate list = `requestAsset("characters","survivors"
|"exes")`; D/A cycling; one-player-per-character lock via tags; confirm →
**`morphs:FireServer(string.lower(name))**`; clones preview dummies from
`dummies.selection`), `cameraLoop.luau` (selection cameras).

`client/secondary/` (25) — HUD extras & replication stack:
`crosshair` (ability crosshairs), `info` (lobby char info wall), `intro/`
(round-start cinematic + per-char tips), `chase` (chase music/controller),
`playerList` (scoreboard), `reactors`, `bloodPool`, `mechanics` (water/oxygen,
shields, pinball/buzzsaw/laser map mechanics), `objects` (springs, rings,
turrets), `cutscene` (tornado/eggman/cream NPCs), `camera` (shift-lock +
lookAtMouse), `headRotation/` (camera-relative head look + replication),
`texts/` (HUD texts + objectives; HorrorLMS block has a syntax corruption),
`panic`, `gameOver` (rank screen S–F), `blink` (eye blink replication),
`ladders`, `expressions` (contextual faces via `expressions` remote),
`clientReplication/` (**the FX stack**: `replication.luau` routes ~60 action
strings, `unreliableReplication.luau` water FX, `screenEffects.luau` overlays,
`shortcuts.luau` 2.5k-line visual effects library).

`client/indicators/` — outline/tag/radar system: `init`, `shortcuts`,
`directionalIndicators`, detectors: `abilityDetector` (shield/heal colors),
`hitIndicator`, `redRingDetector`, `sensorDetector` (+hideTarget),
`soulSight` (Prime relationship labels), `exeDetector`, `teamDetector`,
`indicatedDetector`, `downedDetector`, `morphedDetector`.

`client/abilities/` — see §6.3 (framework + per-char folders: amy, amylegacy,
sonicexe, sally, sallytrue, blaze, tails, tailsdoll, kolossos, eggman,
vanilla, knuckles, shadow, rouge, silver, metalsonic, sonic, cream, dante
[NEW S54: init + quickSwing + wingbeat, see §24]).

`client/animator/` — custom Animate replacement: `init.luau` (table loading,
jump/land/climb handlers, Amy roll-land hip guard), `animationTables.luau`
(5 named tables; per-char IDs come from dataStorage; super/carry sets
hardcoded), `updateAnimations.luau` (state machine), `movement.luau`
(**Stats→Humanoid bridge**, run mechanic, per-EXE caps, double jump
rouge/eggman/fiona, flutter cream/vanilla), `runEffects.luau` (FOV; bobble
dead), `speedBoosts.luau` (buff guardian), `shortcuts.luau` (state animators:
pushed/downed/grabbed/dead/stunned/hammer), `playerSounds/` (material
footsteps + replication + Amy Prime jump voices).

`client/enviroment/` — map atmosphere/music state machine + skybox switcher +
solo detector. `client/healthbars/` — HUD health bars (health/blood/shield/
evasion, cooldown icon glow via `abilityCooldowns` remote, chase hands,
donor gradients; `shortcuts.luau` holds `characterInfo` per-char ability
icons + ~70 special names).

`gui/camera/LocalScript.client.luau` [c] — lobby camera view button.
`artWall/` — global ranking board (was fan-art; `dir.luau` still has art).

### 5.3 Server/ (175 files)

Root scripts: `AdminServerHandler.server.luau` [s] (own `AdminRemote`,
skipMap/setMode, admin id 9052988857), `DummySetup.server.luau` [s]
(Studio-only dummy-as-players, `_G.GetPlayerProxy`), `AmyPrimeDeathSoul.server.luau`
[s] (soul/continue system, `remotes.infect` + `SoulContinueTest`),
`EmeraldPulseEffect.server.luau` + `FireTornadoEffect.server.luau` [s]
(pure VFX loops).

`Main/` — template remnants: `init.server.luau` (Xiangling demo via place-file
remotes `Assets.Remotes.Ability/FX`), `Hitbox.luau` (raycast wrapper). Dead.

`global/` — `RigConverter.server.luau` [s] (**R15 stabilizer**: on every
`morphs` event disables R15 auto-states, per-char HipHeight, RigBuffer,
transparency watchdog; **critical for Dante R15**), `adminCommands/` (chat
command modules: endRound, startRound, setTimer, setWalkspeed, setRunningSpeed,
setHealth, addscore/setscore/removerank (owner), disableCooldowns,
printHelloWorld; EXECUTION_LEVEL 1 meta).

`modules/` — `cooldowns.luau` [m] (**THE cooldown system**: NumberValues in
`displayPlayers.<player>.cooldowns`, `workspace.NoCd` global bypass),
`CooldownOLD.luau` (empty), `AmyMusicManager.luau` [m] (LMS music+buff,
`GetServerAudioIDs` RF), `AmyMusicDocumentation/Test` (stale), `HammerSkinResolver.luau`
[Amy hammer resolution chain), `verifyPlayerMagnitude` (anti-teleport check),
`customThrottle` (throttle factory), `SecureWebhook` (Discord via proxies),
`FirebaseService` (RTDB wrapper).

`game/` root:
- `init.server.luau` [s] — bootstrap: requires every ModuleScript under
  `ServerScriptService.game` in task.spawn+pcall.
- `morphs.server.luau` [s] — **THE morph system** (see §6.1; S54:
  `validatePursuitCoreHurtbox` turns the PursuitCore `Hurtbox` into TD's
  `collision`, §24.8).
- `rounds.luau` [m] — game loop (intermission → selection → match → end;
  gamemodes classic/doubleTrouble/teamVsTeam/finalEscape with 8-zone chain).
- `player.luau` [m] — teleports (black box, random spawns) + anti-fall
  rescue. NOT character loading.
- `dataStorage.luau` [m] — **server speed catalog** `speedsBoosts`
  ({runSpeed, tag} pairs; NOT the same as client dataStorage).
- `gui.luau` [m] — `changePlayerStats` (writes PlayerGui.stats attributes)
  + speed defender/fiscal loops.
- `exeList.luau` [m] — EXE designation + lobby leaderboard + Shuffle.
- `stunning.luau` [m] — **combat core**: DAMAGE_VALUES catalog, ApplyStun/
  ApplyDamage (chain evasion→shield→temporal→health), EXE iframe V2,
  Ragdoll, decoy mirror.
- `tortureState.luau` [m] — Tails Doll shadow-life state.
- `abilityCooldowns.luau` [m] — icon color echo remote handler.
- `actions.server.luau` [s] — `remotes.actions` dispatcher (0.02s flood
  guard): settings, afk, revive, hazards, ringCollected, debug panel...
- `replication.luau` [m] — server→client FX bridge.
- `soundEffects.luau` [m] — 3D sound utility.
- `maps.luau` [m] — map registry (26 entries, TD/OM categories).
- `revives.luau` [m] — revive eligibility + LMS execution.
- `joined.server.luau` [s] — displayStats build, DataStore settings
  (`PlayerSettingsStoreV2`), canPlay tag, Died tag-strip.
- `cleanup.server.luau`, `corpses.server.luau` (map corpse NPCs),
  `studio.server.luau` (dev overrides), `SoulLog.server.luau` (temp diag),
  `springHandler_HILLTOP.server.luau` (dormant map).

`game/abilities/` — `init.luau` [m] (**dispatcher**: `remotes.abilities` →
~90 action keys → per-char modules; injects spellThief.onAbilityCast; S54:
+ 6 `dante*` keys, pcall-guarded) +
per-char: `dante` (NEW S54: Quick Swing + Wingbeat port from PursuitCore,
§24), `amy` (hammer kit + Super aura), `sonic` (dropDash, peelOut+carry
Amy), `tails` (glide, armCannon, turretRepair), `knuckles`, `shadow`
(homing/boost), `rouge`, `silver`, `blaze`, `cream`, `eggman`, `sally`,
`vanilla` (grab), `metalsonic`, `others.luau` (**EXE + minion kit**, 3109
lines: attack/grab/spindash/teleport/invisibility/decoy/fly/torture...),
`decoyAI.luau` (Sonic.EXE clone AI, 2329 lines), `spellThief`+`thiefAbilities`
+`thiefHelpers` (stolen-spell system), `SpellThief.server.luau` (dead proto).

`game/misc/` — 7 owner-gated `*VariantSystem.server.luau` (skins → player
attr `Selected<X>Skin`; AmyVariantSystem doubles as owner command hub),
`timeSurvived`, `infect` (stub), `blink`, `solo`, `playerSounds`,
`movement` (relay), `movementGuard` (anticheat + 4 honeypot remotes),
`hitReg` (central melee M1 + resistance profiles), `downed` (bleedout state
machine), `beingChased`, `headRotation`, `expressions` (**duplicate** of
admin one — bug), `AmyMusicOverride`, `GlobalRanking` (DataStore leaderboard),
`TheWorldSystem`, `DarkFlash`, `debug`, `AdminStickyChaos`, `KingCrimsonServer`,
`RequiemSystem`, `StandShareSystem` (**broken, 3 syntax errors**),
`SuperForm`, `GrabServer`, `DevGUIConfigStore` (cloud GUI keys
`SaveGUIConfig`/`GetGUIConfigs`), `DummySpawnerSystem` (dead module),
`privateServers` (VIP HUD).

`game/mapMechanics/` — `hazardWatchdog` (server hazard scanner),
`hazardChain` (saw/laser/drown/tornado damage core), `kafFireworks`,
`kafBlackout`, `hillFlooding`, `notPerfectAnimations`, `ChaosEmeralds`
(super-form system, currently disabled by config).

`admin/` — `adminCmds.server.luau` (TextChat loader), `GameLogger`
(webhook, URL empty = inert), `expressions.server.luau` (newer duplicate),
`moderationGui/` (ACTIVE panel: `remotes.moderationGui` RF dispatch, group
35960318 ranks, kick/ban/announce/timer/speed commands, airstrike),
`adminCmdsOLD/` + `modPanelOLD/` (disabled legacy, contains old Firebase
secret), `banRedirect/` (disabled).

`other/` — `outLaik` (targeted leaker ban), `collisions` ([S56] lobby no-collide
for EVERY rig + late parts; was R6-only once), `PlayerHammerSystem`, `remove unused`, `migration` (soft shutdown),
`accountAge` (7-day gate), `GarbageCollector` (physics/tag janitor),
`ManualCleaner` (owner cleanup).

### 5.4 Workspace/ (28 files)

- `characters/init.meta.json` — container is a **Configuration**.
- `characters/dante/` — Model meta + `Animate.client.luau` [S58: now the owner's 290-line
  "REVIVIDO" Animate with the id drawers, commit `81dcf53`; the morph disables it
  (§28.12). Before it was a] **2-line dump
  stub at HEAD** (full 434-line version recoverable in git — §9).
- `characters/maria/` — Model meta + `Footstep.client.luau` [c] (material
  footsteps, 37 lines, functional).
- `characters/vanilla/` — Model meta + `anim.client.luau` [c] (full 531-line
  decompiled R6 Animate with animation drawers).
- `SSCHARA/` — standalone HD-Admin-style showcase rig; only
  `StarterCharacterScripts.server.luau` (death dissolve VFX) functional;
  rest dump stubs.
- `game/credits/` — SurfaceGui board + rebuilt credits script (hardcoded
  staff + ORIGINAL_DATA attr backup).
- `game/donations/` — board + donationsHandler (**disabled**; depends on
  Studio-only `key`/`donateRemote` children) + decompiled shortcuts
  (products $5–$5000, donor leaderboard).
- `Model/` — `print("Hello world!")` stub.

### 5.5 Client/ (14 files — StarterPlayerScripts)

- `LocalScript.client.luau` [c] — **DoomWings procedural wing engine**
  [S69: backup scan = top-level character models every 3 s + native recursive
  FindFirstChild on other top-level containers every 15 s (§39)].
  (scans for "DoomWings"/"Doom" parts; Blender bone chains Bone..Bone.007;
  states Hover/Idle/Gliding/FlyingForward/Physics/Dead; flight detected via
  **tags `flying`/`gliding`** or attr `IsSuperForm`). [S54: it only registers
  instances NAMED "DoomWings"/"Doom" — it IGNORES Dante's rig (his wings are
  the Motor6D joints WingLeft/WingRight, animated by the wingbeat*
  animations). For Dante the `flying` tag only matters to the movement
  anticheat whitelist. §24.9.]
- `Client/init.client.luau` [c] — Xiangling test (C key).
- `Client/Replicator.client.luau` [c] — FX module replicator.
- `cleanup.client.luau` [c] — wipes StarterPlayerScripts after 1st tick
  (running clones survive).
- `antiDex.client.luau` + `antiDecompileIntegration.client.luau` [c] —
  anti-exploit pair (mutual watchdog; UGCValidationService spam trick).
- `adminCmds.client.luau` [c] — hides admin chat commands by RankLevel.
- `GUIHub.client.luau` [c] — **GUIHub v5.1 · S69** (was v4.1) owner menu (options:
  martillo/loadout/camara/bajos/musica/skins/cara/diag; cloud keys
  `GUIHub_*`, `LowResourceMode_Active`). [S69: `loadout` and `camara` are
  `ownerSolo`; normal players only get `bajos`; log prefix `[GUIHub v5.1]` (§39)].
- `Camara de OM.client.luau` [c] — **OM Cam v6 · S56** over-shoulder camera
  (toggle from `displayStats.<player>.settings.omCamera`; QoL fixes F1-F8;
  S51 still camera for `dante`, S56 height stabiliser — §22, §26.2).
- `Test de musica.client.luau` [c] — owner audio master GUI (M key,
  `AmyMusicOverride` remote).
- `Test de movimiento martillo.client.luau` [c] + meta — hammer C0 debugger
  (**disabled**, buggy past line 141).

### 5.6 tools/s55_harness/ (Session 55 — assistant test infrastructure, NOT for Studio)

**[S57 CORRECTION — verified with `git ls-files` at HEAD `0fa7046`: this folder
is NOT in the repo.** It was never committed (the S55 zip did not carry it).
Treat the table below as the DESCRIPTION of a harness you must rebuild, not as
files you can run. S57 rebuilt its own (`scripts/apply_s57.py`,
`scripts/test_s57.py` + `scripts/s57_harness/` in that session's sandbox):
splices exact regions of the REAL sources into a Luau-CLI bundle with a strict
Roblox mock, run through `loadstring` + `setfenv` (the CLI's `_G` is
read-only). Nothing in this folder is pasted into Studio. It runs the REAL repo scripts
inside the official Luau CLI through a Roblox mock (strict on member names).

| Path | Role |
|---|---|
| `tools/s55_harness/run_all.sh` | runs every S55 suite on the current tree; exit 1 on any failure (run it FIRST next session) |
| `tools/s55_harness/run.py` | bundles mock + repo sources + one test into a single script for the Luau CLI; downloads Luau 0.680 to `/tmp/luau-0.680` when `--luau` is not given; `--repo <tree>` runs the same tests on another checkout (e.g. an old commit) to prove a test fails there |
| `harness/01_scheduler.luau` | virtual time: `task.*`, `Mock.step`, `Mock.flush`, heartbeat connections |
| `harness/02_datatypes.luau` | Vector2/3, UDim(2), Color3, ColorSequence, TweenInfo, CFrame, Rect, `Enum` with typo detection, `typeof` override |
| `harness/03_instance.luau` | Instance tree, signals, attributes, tags; PROPS / SIGNALS lists = the strict member catalogue (add real Roblox members here when a script needs one) |
| `harness/04_services.luau` | game + services, tweens (goal keys validated), input, CollectionService tags, players, remotes (`Mock.remoteLog`), `require`, JSON |
| `harness/05_layout.luau` | lazy layout engine (UIListLayout / UIGridLayout / UIPadding / UIScale / UISizeConstraint / AutomaticSize / ScrollingFrame) + `Layout.dump` + `Layout.check` (off-screen, zero-size text, text overflow, overlaps) |
| `harness/06_testkit.luau` | `T.check/eq/near/section/summary`, `Mock.runScript`, `Mock.setupRemotes`, `Mock.click` |
| `harness/07_anim_engine.luau` | Animator / AnimationTrack / Humanoid mock with a pose evaluator (`Mock.anim.poseOf`) |
| `tests/*.luau` | `dante_animator`, `dante_wingbeat_flow`, `dante_server_lms`, `trophy_control`, `guihub`, `variant_gui`, `variant_resize`, `gui_integration`, `smoke_grabclient` |
| `GUI_DESIGN_SYSTEM.md`, `gui_kit.luau` | the "Void Glass" design rules and the reference helper block embedded by the S55 GUIs |

## 6. CORE SYSTEMS

### 6.1 Character selection → morph (the flow to extend for Dante)

1. `rounds.startRound()` teleports `canPlay` players to the black box, adds
   tags `selected`+`selecting` (+ `exe` for designated EXEs).
2. Client `selection/init.luau` shows carousel from
   `dataStorage.requestAsset("characters","survivors"|"exes")`; confirm →
   **`remotes.morphs:FireServer("charname")`** (lowercase string).
3. `Server/game/morphs.server.luau` validates vs `characterNames` (26
   entries; one player per char via tags; EXE chars need `exe` tag;
   amyrosefrontier locked to owner) → clones model from
   `ServerStorage.characters.<name>` (Workspace.characters was moved there
   at boot) or `ServerStorage.skins/<char>/<skin>` → migrates Motor6Ds/
   Welds + folders (torso, arm1/2...) onto the player's real R6 rig →
   hides R6 parts → adds char tag + `morphed` → builds
   `displayPlayers.<player>` (stats folder, health with per-char maxHealth,
   cooldowns folder) → per-char HipHeight + hitbox attachments from
   `ServerStorage.assets` → `alive` tag for survivors.
4. `RigConverter.server.luau` (same event) stabilizes R15 rigs.
5. `rounds.processSelectionPhase()` → `in-game`/`canHit`/`canGrab` tags →
   `teleportRandomLocation` (exe→side2, survivors→side1) → match loop.

### 6.2 Client dataStorage.luau — the data bible

- `characters.names` (25): sonicexe, kolossos, tailsdoll, tails, knuckles,
  eggman, amy, cream, sally, shadow, rouge, metalsonic, silver, blaze, sonic,
  amylegacy, amyrosefrontier, vanilla, fiona, maria, whisper, tangle,
  amyspectr, sallyspect, lilac.
- `characters.exes` (3): sonicexe, kolossos, tailsdoll.
- `characters.survivors` (20): all others (note: amyrosefrontier &
  amyspectr are in names but not survivors; sallytrue has assets but no
  list entry — morph/variant-only).
- Per-char entry: `characters[char] = {[1]=cameraOffset, [2]=WalkSpeed,
  [3]=Jump, [4]=RunSpeed}` (e.g. sonic {-0.2,22,6,30}, amylegacy fastest).
- `characterIcons[char] = {4 decal ids}` (4 expression states; several reuse
  placeholders).
- Other tables: `mobileButtons`, `abilityPositions` (7 HUD slots),
  `crosshairs`, `deviceIcons`, `bindIcons`, `healthbarTextures`,
  `speedsBoosts` (~28 named speed states), `soundtracks`, `abilityAnimations`
  (with tag-based interception: amylegacy/sallyspect/amyspectr remap),
  `abilityIcons`, `animations[char] = {idle, walk, run, jump, fall, land,
  grabbed, downed, dead, stunned, hallucinating}` arrays of 2-4 ids.
- `requestAsset(category, key...)` = universal getter. `findCurrentCharacter`,
  `createAnimation`, `stopAnimations`, `updateMobileButtonsData`.

### 6.3 Abilities architecture (client → server)

- **Level 1** `client/init.client.luau` → `abilities.setAbilities(42 args)`.
- **Level 2** `abilities/init.luau`: waits `morphed` tag; `createAbility(
  name, pcKey, xboxKey, icon, dualMouse, handler|"empty", enabled)` binds
  ContextActionService priority 2001 + mobile button; variant→base mapping
  (amyrosefrontier/maria/amyspectr→amy, sallytrue/sallyspect→sally,
  fiona→rouge, whisper/tangle→silver, lilac→shadow); cloud loadouts
  (`Loadout_<char>_<slot>` keys replace native buttons, cast via
  `_G.CastCustomLoadoutSpell`); COOLDOWN_TO_ABILITY map wires
  `displayPlayers.<me>.cooldowns` ChildAdded → icon countdown.
- **Level 3** `abilityBasics/<char>/init.luau` `set<Char>Variables`:
  builds `abilitiesUI`, anims, cooldown pairs, requires ability modules.
- **Level 4** `abilityBasics/<char>/<ability>.luau`: `v0.<ability>(
  inputState)` / `call<Ability>` / `cancel<Ability>`; shared toolkit in
  `abilities/shortcuts.luau`: `checkForCooldowns`, `secureLocalCooldowns`,
  `setAbilityCooldowns` (icon states + cancel-on-downed/dead/stunned),
  **`setHitbox` / `syncHitboxes`** (RenderStepped GetPartsInPart over
  parts named `collision`/`blockHitbox`; tag rules exe↔alive/decoy/turret;
  fires `abilities:FireServer(targetModel, clientDistance)`).
- **Server** `game/abilities/init.luau`: `remotes.abilities` → 0.03s
  throttle → ~90-key dispatch → per-char module handlers → cooldowns via
  `modules/cooldowns.createCooldown(player,"<char><Ability>Cooldown",s)`
  → damage via `stunning.ApplyStun(...,"<DamageKey>")`.
- Hitbox naming convention: `hitbox`, `hammerHitbox`, `spindashHitbox`,
  `chargeHitbox`, `pushHitbox`, `fireTornadoHitbox`... (NOT "hurtbox").

### 6.4 Stats / speeds (no per-rig Stats folder in TD!)

- TD has **no Stats folder inside rigs** (that is PursuitCore convention).
  TD state = CollectionService tags (alive, exe, morphed, in-game, downed,
  iframes, invincibility, flying...) + `PlayerGui.stats` attributes
  (`walkingSpeed`, `runningSpeed`, `jumpPower`, `canMove/Run/Jump`,
  `isRunning`, `isDowned`, `isStunned`...) written via
  `gui.changePlayerStats` + cooldown NumberValues in
  `displayPlayers.<player>.cooldowns`.
- Client bridge: `animator/movement.luau` applies stats→Humanoid each
  change; Heartbeat anticheat clamps (walk 16/run 30 base; per-EXE caps
  39-45); server side `gui.luau` defender/fiscal loops + `movementGuard`.
- **JUMP CHAIN (S43 — the "camina pero no salta" trap)**: the server
  (`stunning.luau` applyStunEffectsToCharacter) sets WalkSpeed=0 AND
  JumpPower=0 on stun; `removeStunEffectsFromCharacter` restores ONLY
  AutoRotate. The ONLY jump restorer is CLIENT-side: the "stunned" tag
  mirror in `animator/shortcuts.luau setStunnedAnimations` sets
  `stats.isStunned` true/false, and `movement.luau` `checkExternalAttribute`
  restores `JumpPower = stats.jumpPower` on the false edge — NO fallback on
  that line (nil attr = broken restore = jump 0 forever). The whole chain
  binds AFTER the playerSounds WaitForChild("leg1") hang point (fixed for
  Dante by S42 compat legs). Legit JumpPower zeroers to respect:
  stun (tag + BoolValue "stunned"), GrabServer (tag "trophyGrabbed",
  self-restores via character attr Grab_OrigJumpPower), ChaosEmeralds super
  cutscene (attr IsSuperForm / tag "Super", then restores 75 itself),
  stats.canJump=false. Morph tail (morphs.server.luau ~line 1102) sets
  stats.jumpPower + humanoid JumpPower 60 (75 OM) for every selection
  incl. dante. Dante-side guardians (S43): server JUMP-GUARDIAN in
  DanteDebug 2s loop + client auto-heal in DanteMovementDebug 10Hz.
  **S44 CORRECTION (the REAL killer)**: post-S43 proof (user screenshot:
  JumpPower 60 + stats 60 + state Jumping + velY -0.0 on flat grass)
  killed the JumpPower theory as the PRIMARY cause — the actual pin is
  the RIG's own Humanoid running its state machine CLIENT-side (server
  ChangeState(Physics) does NOT stick on a client-simulated assembly):
  in Running it applies its stand/leg force to the shared weld assembly
  and cancels the proxy's jump impulse. Fixed in S44 — see §14.
- Server speed catalog: `Server/game/dataStorage.luau` `speedsBoosts`
  {runSpeed, requiredTag}; client copy in client dataStorage.

### 6.5 Damage chain (universal)

evasionMeter → shieldHealth → temporalHealth → health. EXE iframe V2
(kneeling/standing, `ExeIframeState` attr). Central catalog
`stunning.DAMAGE_VALUES`. Hazards via `mapMechanics/hazardChain`.

### 6.6 Cooldowns

`modules/cooldowns.luau`: NumberValues in
`ReplicatedStorage.displayPlayers.<player>.cooldowns` (replicates to all
clients for UI). Global bypass attr `workspace.NoCd`. [S69: the exact time
lives in the module (weak table); the Value is written only when `math.ceil`
changes; `getPlrCooldowns`/`decreaseCooldown` are exact; new `setCooldown`
(used by the GER rewind) (§39)].

## 7. REMOTE EVENT CATALOG (ReplicatedStorage.remotes unless noted)

Core: `morphs` (char select), `abilities` (~90 msgs), `actions` (bus),
`hitReg`, `replication` + `unreliableReplication` (FX), `gameStats` (RF),
`abilityCooldowns` (icon color echo), `movement`, `playerSounds`, `blink`,
`headRotation`, `expressions`, `infect`, `reportDevice`,
`finalEscapeZone`, `roundEnded` (RS root).
Cloud: `SaveGUIConfig` / `GetGUIConfigs` (RF), `GetServerAudioIDs` (RF).
Stands/owner: `TheWorldRemote`, `KingCrimsonAction`, `RequiemAction`,
`AdminStickyChaosRemote`, `StandShareRemote` + `GetStandPlayersList` (RF,
broken), `ToggleSuperForm` (RS root), `DarkFlashTest`, `GrabEvent`,
`PlayerHammerRemote` + `GetCustomHammers` (RF), `AmyMusicOverride`,
`SpellThiefRemote`, `SoulContinueTest`, `DummySpawnerRemote` (dead),
`moderationGui` (RF), `GetAutoCompleteCommands` (RF), `announcement`,
`UpdateGlobalRanking`, `DebugForceClean`, `AdminRemote` (RS root).
Variants: `<Amy/Sonic/Shady/Rouge/Sally/Manuel>TailsDoll>VariantChange` +
`Get<X>Variants` (RF). Honeypots: `AC_SetWalkSpeed`, `AC_Teleport`,
`AC_GodMode`, `AC_KillAll`.
Place-file-only (NOT in repo): `Assets.Remotes.Ability/FX`,
`donateRemote`. Missing-but-referenced: `ChatMessage`.

## 8. HOW TO ADD A NEW SELECTABLE CHARACTER (verified checklist)

1. `Server/game/morphs.server.luau` → add name to `characterNames` (~line
   34) + per-char maxHealth/HipHeight entries where tables exist.
2. `StarterGui/client/dataStorage.luau` → `characters.names` +
   `characters.survivors` + `characters[char]={offset,walk,jump,run}` +
   `characterIcons[char]={4 ids}` + `animations[char]` +
   `abilityIcons`/`abilityAnimations` if it has abilities.
3. `Workspace/characters/<name>/` → `init.meta.json` (className Model) +
   rig scripts inside the model (Animate/anim/Footstep pattern).
4. `ReplicatedStorage/dummies/selection/<name> dummy/` → preview dummy
   (init.meta.json Model) so selection/intro screens show it.
5. Client abilities: `StarterGui/client/abilities/abilityBasics/<name>/
   {init.luau, <ability>.luau}` + per-char `createAbility` block in
   `abilities/init.luau` + router branch in `abilityBasics/init.luau`.
6. Server abilities: `Server/game/abilities/<name>.luau` + handler entries
   in `Server/game/abilities/init.luau` dispatch table; cooldown names
   `<name><Ability>Cooldown` via modules/cooldowns.
7. `StarterGui/client/healthbars/shortcuts.luau` → `characterInfo[char]`
   (ability icons + chase indicator position).
8. Tag cleanup lists: `rounds.luau` `CHARACTER_NAMES` +
   `actions.server.luau` char list (BOTH are currently incomplete/buggy —
   add the new char to both).
9. Optional: intro tips (`secondary/intro/shortcuts.luau`), jump cooldown
   list in `default.luau`, LMS music (`modules/AmyMusicManager`), super
   visuals (`mapMechanics/ChaosEmeralds`), expressions tables.
10. R15 rigs additionally: `Server/global/RigConverter.server.luau`
    HipHeight table + morphs R15 handling (this is where past Dante work
    concentrated — see §9).
11. EXEs also need: `exeList` awareness, chase music in `secondary/chase`,
    EXE-side indicators, `others.luau` kit or custom.

## 9. DANTE — STATUS & HISTORY (the current mission)

**Current state at HEAD (updated 2026-12-29, Session 54): INTEGRATED as
"Part 1" (see §12) + "Part 2" SHIPPED — skills Quick Swing [E] / Wingbeat [Q]
and a valid TD hitbox (see §24). The text below this line keeps the
Session-39 historical record.**

**Historical state at Session 39 (2026-12-27): NOT integrated.**
- `Workspace/characters/dante/` = Model meta + 2-line stub Animate only.
- No `dante` in morphs `characterNames`, client dataStorage, abilities,
  healthbars, or ANY code (rg -i "dante" = 0 code matches).
- Rig/Stats details the user provided (R15 MeshParts, Tail, Wings,
  Hurtbox 3x6x3, axe weapon with Motor6D in RightHand, Stats folder
  WalkSpeed16/RunSpeed30/Sprinting/StunTime/IFrames, Wingbeat flight,
  Quick Swing, custom Animate with downed/crawl/SprintJump) come from
  **PursuitCore conventions** — TD equivalents must be adapted (§6.4).

**Git history holds a COMPLETE previous integration (deleted by user in
commit `cd2a5d9` "ok", 2026-12-27 — the Session-38 rollback that also
removed all session docs/CACHE/LEARNING). Recoverable blueprints:**
- `git show cd2a5d9^:Server/game/abilities/dante.luau` (304 lines: Quick
  Swing E — windup 0.1, range 15, hitbox 4x5x6 @(0,0,-2), knockback 25,
  iframes 0.8, cd 22; Wingbeat Q — sets TD tag `flying`, cd 30/10/20,
  stun 1.5; uses stunning/soundEffects/cooldowns/movementGuard).
- `git show cd2a5d9^:StarterGui/client/abilities/abilityBasics/dante/
  {init.luau(26), quickSwing.luau(73), wingbeat.luau(169)}` (wingbeat =
  RenderStepped AssemblyLinearVelocity toward camera 80+20 up, local
  hitbox 7.5^3, `wingbeatHit`/`wingbeatEnd` FireServer, WingbeatPrepare/
  WingbeatLeap anims, HUD cooldown integration).
- `git show cd2a5d9^:Server/game/misc/danteAnimator.server.luau` (329:
  proxy-rig animator driving the nested visible rig).
- `git show cd2a5d9^:Client/DanteJumpDiag.client.luau` (164: jump diag).
- `git show 61bb2d0:Workspace/characters/dante/Animate.client.luau` (434:
  drawer-based animation reader: NumberValue-with-ID / child Animation /
  Animation-as-drawer / StringValue formats; states idle/walk/run/jump/
  fall/sit/die/downed; proxy-rig architecture; failed-ID logging).
- `git show cd2a5d9^:Server/game/morphs.server.luau` (dante integrated:
  `PURSUITCORE_NAMES = {dante = true}`, anti-R15 bypass, HipHeight 1.75
  pinned, collision revert, jump-power guardian — the S38c v4 fix set).
- `git show cd2a5d9^:Server/global/RigConverter.server.luau` (349 lines
  vs HEAD; pursuitcore tag respect).
- Also at `61bb2d0`: `ReplicatedStorage/CharacterMovesets/{Users,Zombies}/
  Dante/**` — **original PursuitCore moveset sources** (Wingbeat, Quick
  Swing, Leap, Swing + ClickPrompt pattern) copied from the dump.
- Old memory files: `git show cd2a5d9^:CACHE.md` (2298 lines),
  `git show cd2a5d9^:LEARNING.md` (222 lines), `git show cd2a5d9^:
  GUIA_SESION*.md` (10-38c_v4), `GUIA_REINSTALACION.md`.

**Lessons from the rolled-back era (why it was rolled back)**: the proxy
architecture (invisible avatar + nested visible rig) accumulated physics
bugs — the final unresolved one was the **jump wedge on slopes** (HipHeight
2.1875 regression + runtime collision re-enables + TD friction 2.0 on
"leg" parts burying feet uphill; JumpPower zeroed by stuns). S38c v4
shipped morphs v4 (HipHeight 1.75, collision revert, JumpPower guardian)
+ `default.luau` FIRMA-C fix, but user rolled everything back to restart
clean. **Do NOT blindly resurrect the proxy approach; user may prefer a
native morph this time — ASK before designing (Part 2 decision).**

**Flight note**: `Client/LocalScript.client.luau` (DoomWings engine)
auto-animates wings for any character tagged `flying`/`gliding` or with
`IsSuperForm` attr — the old integration used TD tag `flying` to drive it.
[S54 CORRECTION: only for rigs that own a "DoomWings"/"Doom" instance;
NOT Dante's rig — see §5.5 and §24.9.]

## 10. KNOWN BUGS / DEAD CODE (verified Session 39)

Bugs:
- `StandShareSystem.server.luau` — 3 syntax errors (`StandStatsyStand]`
  lines 574/788/807) → whole script dead.
- `expressions` remote handled TWICE (`game/misc/expressions.server.luau`
  vs `admin/expressions.server.luau` — newer admin copy wins; misc one
  should be deleted).
- `secondary/texts/init.luau` HorrorLMS block has decompiler syntax
  corruption (`curseWordsath.random(...)`) — would error if HorrorLMS ran.
- `rounds.luau` CHARACTER_NAMES + `actions.server.luau` lists are
  incomplete (miss sonic/vanilla/fiona/maria/whisper/tangle; amylegacy
  dup) → stale tags can survive rounds.
- `TheWorldSystem`/`RequiemSystem` use undeclared globals
  (`primeIntroPending`, `sparedPlayer`) that work by accident.
- `revives.luau` unreachable `blood<=200` branch.
- `Client/Client/Replicator.client.luau` `require(...) or warn(...)` —
  warn never fires for missing module (would error instead).
- modPanelOLD contains a hardcoded Firebase secret (disabled but present).
- GameLogger + moderationGui webhook URLs empty → Discord logging inert.

Dead/stubs: `Dark Flash.client.luau` (0 bytes), `Modules/Shared/Abilities`,
`CooldownOLD`, `AmyMusicTest` (stale APIs), `Main/**` (place-file remotes),
`SpellThief.server.luau` (proto), `DummySpawnerSystem.luau` (never
required), `infect.server.luau` (intentional stub), `springHandler_HILLTOP`
(map not in rotation), `qTexture` tree (broken APIs + duplicate copy),
`amy/Superfly.luau` (empty), `amy/hammerCounter.luau` (orphaned),
`metalsonic/selfRepair.luau` (unwired), `runEffects.setRunningBobble`
(early return), `tailsdoll/laugh.luau` (replaced by torture), sallytrue/
folder = byte-identical clones of sally/ (sync hazard), `DiagnosticoEscudo`
+ `SoulLogClient` + `SoulLog.server` (temp diagnostics), donationsHandler
(disabled + missing Studio children).

## 11. SESSION LOG POINTER

Full history in LEARNING.md. Sessions 1-38 recovered from git
(`cd2a5d9^:LEARNING.md` + GUIA_SESION*.md). Session 39 = this file's
rebuild after the full rollback.

## 12. SESSION 40 — DANTE PART 1: NATIVE CHARACTER + ANTI-R15 BYPASS + DEBUG (2026-12-28)

User request: add Dante the character itself (Part 1, NO abilities yet —
"only the character"), keep the R15 body SAFE from the anti-rig-15 patch,
and add a SPECIAL movement debug for every type of movement he has, to
monitor desyncs ("defases") and where errors generate.

### 12.1 Architecture chosen (and WHY — read before touching Dante again)

- The TD client is HARD-BOUND to the avatar: `animator/init.luau` captures
  `player.Character` at join (module init) and listens for the `morphed`
  tag ON THAT INSTANCE. A character swap (player.Character = rig) would
  leave the whole TD client (anims, movement mechanics, sounds, downed
  system) pointing at a dead instance. → Character swap is NOT viable.
- Therefore Dante enters as **proxy-welded rig** (same pattern as every TD
  cosmetic morph, but with a complete R15 model): the player's avatar
  (R6 or R15) stays as the physics "proxy", Dante's R15 rig is welded
  root-to-root inside the character as child model **"DanteRig"**, all rig
  parts CanCollide=false + massless + guarded, rig Humanoid forced to
  Physics state (visual puppet only). This is NOT the old S37-38 proxy:
  HipHeight is COMPUTED (see 12.4), rig never scales, no friction on rig
  legs, no jump-power regressions.
- The anti-R15 patch (== `Server/global/RigConverter.server.luau`) destroys
  R15 parts RECURSIVELY (0.1 size + transparency + RigBuffer) on every
  morphs event for R15 avatars. Dante's parts (UpperTorso, Head, limbs)
  WOULD be destroyed. → Triple bypass: tag "dante" + attribute
  `DanteRigAttached` + child model "DanteRig"; RigConverter excludes the
  whole rig subtree from BOTH destroy loops AND the Heartbeat transparency
  enforcer, and KEEPS morphs' HipHeight (its default 1.75 would float/sink
  Dante). **[S57: the proxy HRP now takes the rig root's height, so the proxy
   HipHeight EQUALS the body's hip (2.2) and the HRP base sits at the hip — see
   §27.2; the 1.7/1.68 value below is the pre-S57 history.]**

### 12.2 Files touched this session (the zip contains exactly these)

MODIFIED (7):
- `Server/game/morphs.server.luau` — dante in `characterNames`; health 165
  in createDisplayFolder; `resolveDanteRig()` (robust: container
  "Dante"→StarterCharacter, or Model "dante"/"Dante" with Humanoid; skips
  the Rojo stub that has no Humanoid); `findDanteAnimateTemplate()` (looks
  for a LocalScript named "DanteAnimate" inside any dante-named container);
  the ATTACH block (see 12.3); hidePlayerParts now takes an exclusion
  container; dante skips ClearCharacterAppearance (only strips
  accessories/clothing at character ROOT level — rig nested content is
  untouchable); dante skips OM-map ScaleTo; friction 2.0 excluded from rig
  parts (the S38 wedge cause); newMorphedCharacter/dummy paths nil-safe.
- `Server/global/RigConverter.server.luau` — anti-R15 bypass (12.1).
- `StarterGui/client/dataStorage.luau` — names+survivors+dante stats
  `{-0.2,16,6,30}` + characterIcons (AMY PLACEHOLDER — replace with Dante's
  own art later) + characterIconStats + gameOverIconStats +
  playerListIconStats (Amy placeholders) + full `animations.dante` table
  (spec ids; land/grabbed/stunned/hallucinating use game generics; SprintJump
  82626657604989 lives in the rig's animator, not here).
- `StarterGui/client/healthbars/shortcuts.luau` — characterInfo.dante
  (nil icons, default chase-indicator position; ready for Part 2 abilities).
- `StarterGui/client/selection/init.luau` — dummy preview is now TOLERANT
  (missing "<char> dummy" or missing HRP/controller → warn + skip instead of
  hanging WaitForChild forever); v67 height table: dante=4.5 +
  DEFENSIVE FIX lilac=4 (was missing → Vector3.new(0,nil,0) crash for lilac
  players!).
- `Server/game/rounds.luau` — CHARACTER_NAMES += dante (also removed the
  accidental duplicated "amylegacy").
- `Server/game/actions.server.luau` — characterNames += dante.

CREATED (3):
- `Workspace/characters/dante/DanteAnimate.client.luau` — the rig's own
  animator (cloned/activated by morphs; the dump's original Animate is
  preserved renamed "Animate_Drawers" as ID source). Plays on the rig's own
  Animator (its R15 Motor6Ds: Tail/Weapon/limbs). States: die > downed/
  crawl > stunned/grabbed(idle pose) > fall > jump/sprintJump > run > walk >
  idle. Run decision: TD stats `isRunning` intent first, adaptive threshold
  (walkingSpeed+4) fallback (S34 lesson). Drawer reader supports the 4 dump
  formats (NumberValue / Animation children / Animation-as-drawer /
  StringValue); DEFAULT_IDS = the 9 spec anims. Publishes
  `rig.DanteAnimState` attribute for the debug to cross-check. In
  standalone (selection dummy/shop) it only idles and lets external
  controllers drive.
- `StarterGui/client/DanteMovementDebug.client.luau` (v4) — CLIENT movement
  monitor (owner only): humanoid states, WalkSpeed/JumpPower/HipHeight/
  PlatformStand anomalies (0 values without downed/stunned/dead/grabbed/
  trophyGrabbed tags), rig weld offset (DEFASE soldadura >0.2), CanCollide/
  Transparency/Size watchers per rig part, RigBuffer abduction + SIZE
  SHRINK (anti-R15 strike signatures), RIG_STATE_HIJACK (rig humanoid leaving
  Physics, jump-whitelisted), STUCK/WEDGE detector (input active + speed <1
  for 1.5s + floor material + REAL slope angle — raycast EXCLUDES the
  character itself, S43: it used to hit Dante's tail and always read
  ~75.7°), JUMP_BLOCKED (jump requested, velY<15 at 0.15s — tuned so a
  legit JumpPower-60 jump reads ~30; now prints JumpPower + stats.jumpPower
  and AUTO-HEALS a dead JumpPower at jump request), [S42] stats guardian
  (heals broken walk/run stats + normalizes jumpPower attr) + fallback
  sprint + isRunning mirror, [S43] 10Hz JumpPower auto-heal (same guards as
  the server guardian), anim-vs-movement defase via DanteAnimState, TD
  stats attribute log. On-screen panel (F8 toggles, draggable, 14 rows
  incl. "Salto"). Kill-switch: `workspace:SetAttribute("DanteDebug", false)`
  (guardians + fallback sprint stay ON — they are the fix, not the debug).
- `Server/game/misc/DanteDebug.server.luau` (v4) — SERVER mirror: per-character
  1 Hz sampling (stuck with input, >45 speed log), JumpPower/WalkSpeed
  zeroing without legit cause, [S43] JUMP-GUARDIAN in the 2s loop (the
  game's server zeroes JumpPower on stun and NEVER restores it server-side;
  the only restorer is the client reading stats.jumpPower — if that chain
  breaks, jump stays 0 forever; the guardian heals JumpPower→stats.jumpPower
  when <=0 unless stunned/downed/dead/grabbed/trophyGrabbed/SuperForm/
  canJump=false, and normalizes stats.jumpPower to 60 when missing),
  rig CanCollide re-enables REVERTED + logged with full part path (reveals
  WHO re-enables), SIZE SHRINK / RigBuffer / rig-state watchers, cleanup on
  death/removal/tag-loss. Same kill-switch (guardians stay ON without it).

### 12.3 The morph attach block (morphs.server.luau, order matters)

1. Resolve rig (no tags yet → a missing/broken rig returns cleanly with a
   `selectionError` StringValue: "dante-rig-missing"/"dante-rig-broken").
2. Validate HumanoidRootPart+Humanoid, THEN add tags "dante"+"morphed" +
   attribute (RigConverter wakes 0.3s after the same remote event; this
   handler is synchronous so the tag is always there in time — but never
   tag before validation or an early return leaves a ghost morph).
3. Animate: original → "Animate_Drawers" (disabled, kept as ID source);
   "DanteAnimate" enabled or cloned from the template.
4. Rig parts: CanCollide=false (with auto-revert guard + 2s throttle),
   CanQuery/CanTouch=true, Massless, unanchored.
5. Rig Humanoid: puppet mode (Physics forced + StateChanged re-forcer,
   WalkSpeed 0, AutoRotate off, Health/MaxHealth huge, states disabled,
   DisplayDistanceType None).
6. Parent rig into character as "DanteRig", rigRoot.CFrame = proxy HRP
   CFrame, WeldConstraint "NativeRigWeld" HRP↔HRP.
7. Hurtbox 3x6x3 (respect existing one; only fix CanCollide/CanQuery/
   Massless; create defensively if the rig lacks it).
8. Proxy HipHeight = COMPUTED (see 12.4) + attributes DanteBaselineHip /
   DanteFeetOffset for the debug to compare.
9. Unlock proxy (PlatformStand/Sit false, AutoRotate true, WalkSpeed 16 if
   it arrived 0, UseJumpPower+JumpPower 60 [S43] — the game's morph tail
   later sets 60/75 per map; this is the safety net).
   Stats normalization BEFORE AddTag ([0], S42+S43): walkingSpeed 16 /
   runningSpeed 30 (only when out of range), canRun/canMove/canJump only
   when nil, jumpPower 60 only when missing/<=0 (respects the tail's 75 on
   OM maps), stale isStunned/isDowned/isDead cleared to false (PlayerGui
   stats survive respawns; a stale true freezes the client restore chain).
   Print with all the numbers.

### 12.4 HipHeight math (do not "fix" without testing slopes)

feetOffset = rigHip.HipHeight + rigRoot.Size.Y/2 (distance rig HRP→feet).
Proxy must stand with HRP center at feetOffset above ground:
- R15 proxy: HipHeight = feetOffset − proxyRoot.Size.Y/2 (R15: HipHeight is
  measured ground → BOTTOM of the HRP; center = HipHeight + rootSize/2).
- R6 proxy: HipHeight = feetOffset − 1.0 (R6: HipHeight is measured ground →
  BOTTOM of the Torso; HRP center = HipHeight + 1.0 because the R6 Torso is
  2 studs tall). [S41 FIX: v1 used −3.0, which sinks a Dante on an R6 proxy
  exactly 2 studs into the floor — user is R15 so it never fired, but it
  was wrong; do not restore it.]
LIVE VALUES in the user's Studio rig (S41 screenshots): rig Hip 2.2,
rig HRP Size.Y 1.0 → feetOffset 2.7 → R15 proxy (HRP 2.0) HipHeight 1.7.
THAT 1.7 IS CORRECT — it is the invisible physics avatar, NOT Dante's body
(see 12.8). Clamped to [-1, 3], rounded 2 decimals. RigConverter keeps it
(bypass). The old S38 bug was HipHeight 2.1875 from the ×1.25 OM rule —
dante never scales now, so that path is dead. New attribute since S41:
DanteRigHipSpec (rig Hip at attach, e.g. 2.2) — the debug compares the
BODY against it and alerts CUERPO ALTERADO if anything touches it.

### 12.5 Studio-side requirements (TELL THE USER when Part 1 is delivered)

1. The Dante rig model must be in `Workspace.characters` (moved at boot to
   ServerStorage.characters) as EITHER a Model "Dante"/"dante" containing
   the R15 rig with its own Humanoid, OR a container "Dante" with the rig
   as child Model "StarterCharacter" (+ FacialExpressions etc. can stay in
   the container).
2. The Rojo stub `Workspace/characters/dante/` (repo) provides
   "DanteAnimate" — the morph finds and clones it into the rig
   automatically. If the user's own Animate (drawers) is inside the rig,
   it is preserved as "Animate_Drawers" and PREFERRED over defaults.
3. Selection preview: create `ReplicatedStorage.dummies.selection["dante
   dummy"]` (any copy of the rig) for the carousel/intro screen. Without
   it the game now WARNS and skips the preview (no hang) — but the black
   box will show no body for that player, so adding it is recommended. A
   user-made dummy without "controller" is also skipped gracefully.
4. Icons: characterIcons.dante currently reuses AMY placeholders — replace
   the 4 decal ids with Dante art when available.
5. Health 165, walk 16 / run 30 (PursuitCore spec, matches TD base speeds).

### 12.6 What Part 2 (abilities) will need — DO NOT FORGET

- abilityBasics/dante/{init,quickSwing,wingbeat} + abilities/init.luau
  createAbility block + Server/game/abilities/dante.luau + dispatch entry
  (blueprints in git history: `git show cd2a5d9^:...` per §9).
- Wingbeat flight uses TD tag `flying` (movement-anticheat whitelist).
  [S54 CORRECTION: the DoomWings engine (Client/LocalScript.client.luau) does
  NOT animate Dante's wings — it only registers instances named
  "DoomWings"/"Doom"; Dante's wings are the Motor6D joints WingLeft/WingRight
  moved by the wingbeatPrepare/Leap/Hit animations published from
  RBX_ANIMSAVES.dante. DONE in S54 — see §24.]
- Update characterInfo.dante icons + abilityIcons/abilityAnimations when
  the abilities get art.
- The debug system already cross-checks DanteAnimState; extend it with
  wingbeat-specific monitors (flight velocity, cooldown echo).

### 12.7 Verification performed this session

- Python Luau block/bracket/string checker on all 10 touched files: PASS
  (scripts/check_luau.py pattern — re-run it after any future edit).
- Full read-through of the attach block, RigConverter bypass paths, and
  all three new scripts (scopes, upvalues, connection cleanup).
- git diff -w parity check (no accidental whitespace damage on tab files;
  all edits applied via Python with \t strings per LEARNING.md rule).
- Known-unsafe patterns checked: no character swap, no HipHeight override
  by RigConverter, no ClearCharacterAppearance on the rig, no friction on
  rig legs, no OM scaling of the rig, tags only after rig validation.

### 12.8 SESSION 41 (2026-12-28) — "dice 1.7 y el cuerpo de Dante es 2.2"

User report: debug panel shows HipHeight 1.700 while Dante's body is 2.2,
plus screenshots with "Rig offset: SIN RIG", "Anim: -", JUMP_BLOCKED
velY=-0.0 and ATASCADO/WEDGE on a 75.7° Pavement slope.

DIAGNOSIS (three separate things, do not confuse them again):
1. The 1.700 is the PROXY's HipHeight (the invisible physics avatar) and it
   is CORRECT: rig Hip 2.2 + rig HRP 1.0/2 = feet 2.7; R15 proxy HRP 2.0 →
   2.7 − 1.0 = 1.7. Dante's body keeps its 2.2. A proxy Hip of 2.2 would
   make the wolf FLOAT 0.5 studs. The v1 panel only showed the proxy value
   with no rig column, so it looked like the body was wrong.
2. REAL BUG (v1 race): morphs adds the tag "dante" BEFORE parenting the rig
   (§12.3 step 2 vs step 6). CollectionService tag signals fire
   synchronously, so the client monitor bound with rig=nil and showed
   "SIN RIG" / "Anim: -" FOREVER even with the rig perfectly attached.
   Same for baseline: DanteBaselineHip is written after the tag, so the v1
   baseline captured the PRE-morph avatar Hip (false deviation alerts).
3. 75.7° is a near-vertical WALL: the Roblox engine itself blocks walking
   and eats jumps pressed against it — engine behavior, NOT a Dante bug.
   Real cradle bugs are <45° on walkable ground.

FIXES SHIPPED (v2):
- StarterGui/client/DanteMovementDebug.client.luau v2: rig binding is now
  async (poll up to 20s + alert SIN RIG only if truly absent); baseline
  read from DanteBaselineHip attribute (with replication-order guard);
  panel rows "Cuerpo (rig)" (shows rig Hip, e.g. 2.200 OK, alerts
  ALTERADO vs DanteRigHipSpec), "Hip proxy" (proxy value + baseline) and
  "Pies" (full formula); ATASCADO/JUMP_BLOCKED now classified by slope
  (>=60 PARED engine-normal, 45-60 borderline, <45 real bug); bind-time
  FORMULA log with verdict CORRECTO/DEFASE GROUNDING.
- Server/game/misc/DanteDebug.server.luau v2: same FORMULA log server-side,
  rig Hip watcher (CUERPO ALTERADO), proxy Hip watcher (HIP PROXY DESVIADO
  vs baseline).
- Server/game/morphs.server.luau: R6 branch fixed to feetOffset − 1.0
  (was −3.0, would sink 2 studs — latent, user is R15); sets
  DanteRigHipSpec attribute; [MORPHS][DANTE] print now shows the full
  formula (cuerpo Hip + root/2 = pies | proxy root → Hip).

VERDICT for the user: Dante's body was NEVER altered. 1.7 = physics avatar;
2.2 = body (both now visible separately on the panel).
---

## 13. SESSION 42 (2026-12-28) — "no entra en estado de correr; camina lento"

USER REPORT: Dante never enters run state when pressing Shift/the run
button; walks AND runs slow with no difference; jump fine. Panel showed
"Velocidad: 1.2 / Objetivo: 1.3 (walk)". Also confirmed: the RIG_STATE_
HIJACK "salió de psi" warnings were just him jumping (normal).

### 13.1 ROOT CAUSE (verified in code, not guessed)

The game's client-side character wiring lives in
StarterGui/client/animator/init.luau inside the "morphed" tag handler:

    humanoid.WalkSpeed = stats:GetAttribute("walkingSpeed")   -- line ~65
    ... playerSounds.setPlayerSounds(character, ...)          -- line ~161
    movement.lockClimbingMovement / setRunningMechanic /      -- lines 172-175
    setMovementAttributes / setSpeedAttributes

playerSounds/init.luau lines 28-29 do `character:WaitForChild("leg1")`
and `WaitForChild("leg2")` — **parts that only TD dummy morphs have**
(the dummy rig brings leg_1/leg_2, morphs renames them to leg1/leg2 for
amylegacy, and the normal morph flow parents dummy folders into the
character). Dante is a proxy + nested R15 rig: NO leg1/leg2 exist →
**WaitForChild yields FOREVER → the whole morphed handler hangs at line
161 → sprint binding, movement-attribute listeners, speed attributes,
running FOV, bobble and shortcuts NEVER run for Dante.**

Why 1.3: PlayerGui "stats" ScreenGui survives respawns (that is why the
server "fiscal" exists for inflated values). walkingSpeed was a stale
leftover from previous rounds (slow chains: trap 0.82x, bleedout -5,
plus partial math.lerp heals → decimals like 1.3). animator/init line 65
applies stats.walkingSpeed to the proxy humanoid BEFORE anything else —
for OTHER characters the hung-less flow + server sanitizer correct it
within seconds (listeners re-apply); for DANTE the handler was hung
AFTER line 65, so nobody ever corrected it → walked 1.3 forever. The
server sanity loop DOES fix the attribute to 10 every 2s, but nothing
applied the corrected attribute to the humanoid (that is the listeners'
job — which never got wired). Sprint didn't work because the binding
itself never ran (Shift/L2/run-button = movement.setRunningMechanic).

### 13.2 FIX SHIPPED (3 files, all Dante-scoped; shared TD files untouched)

1. Server/game/morphs.server.luau
   - NEW helper `createDanteCompatLeg` (file scope, before the remote
     handler): invisible non-collide massless 0.4³ Part "legN" welded
     (WeldConstraint, DanteCompatLegWeld) to the proxy HRP at foot
     height (offset Y = proxyHip + HRP.Y/2 − 0.2, X ±0.45), with the
     TD shoe structure legN.shoe.effectN.fire + .sparks (Folders +
     ParticleEmitters, Rate 0, disabled — consumed by
     clientReplication.setHomingAttack/setShoeEffectsState and
     playerSounds fire effects; Dante never triggers them, but the
     structure keeps those paths error-free).
   - [Dante block, step 0] BEFORE AddTag(dante)/AddTag(morphed):
     normalize PlayerGui stats — walkingSpeed outside [10,16] → 16,
     runningSpeed outside [20,30] → 30, canRun/canMove/canJump nil →
     true. (Server-side attribute writes replicate; beats the race with
     animator/init line 65 which reads stats as soon as "morphed"
     replicates.) Only at morph time; in-round legit slows (trap 13,
     bleedout 11) are inside the accepted ranges and untouched.
   - [step 8] create leg1/leg2 once (guard: only if leg1 missing) AFTER
     the proxy HipHeight calc (uses final value).
   - [step 9] proxy WalkSpeed forced to 16 at spawn (was "only if <=0").
   - Final print now mentions legs + stats normalization.
2. StarterGui/client/DanteMovementDebug.client.luau v3
   - GUARDIAN (always on, 10 Hz): after 2s of continuous
     walkingSpeed<10 → set attribute 16 + proxy 16 (matches the game's
     own <10-heal policy in movement.luau); nil → 16 immediately;
     runningSpeed nil/<20 → 30; canRun/canMove/canJump nil → true.
     Skips frozen states (downed/stunned/dead/grabbed/ragdolled).
   - FALLBACK SPRINT: 3s after monitoring starts, if the game's own
     wiring is absent (hud has no "run" button frame — created by
     setRunningMechanic regardless of device — and/or leg1 missing),
     bind "danteRunFallback" (LeftShift + ButtonL2) replicating the TD
     logic: hold mode by default, toggle if displayStats.<player>.
     settings.runToggle.Value; guards canRun/canMove/isDowned/isDead/
     isStunned/Climbing; sets stats.isRunning + proxy WalkSpeed 30/16.
     Mobile: ImageButton fallback (icon 9341634922, toggle like the TD
     button). Idempotent with the game's own binding (same writes).
     isRunning attribute changes are ALWAYS mirrored to the proxy
     WalkSpeed (covers hung-flow case). Cleanup in stopMonitoring
     (UnbindAction + destroy button).
   - RIG_STATE_HIJACK: whitelist of normal puppet transitions
     (Physics/Jumping/Freefall/Landed/Running/RunningNoPhysics/
     StrafingNoPhysics/Climbing/GettingUp) — silent; only unexpected
     states (Seated/Ragdoll/Dead/FallingDown/...) alert (2s anti-spam).
   - Rig root: direct → recursive → PrimaryPart search + 10 Hz retry
     (fixes "Rig offset: SIN RIG"/"root 0.00" display when the rig root
     is not a direct child).
   - Panel v3: + "Flujo TD" (OK (TD cableado) | legs OK, sin boton run
     (respaldo) | sin leg1 (respaldo activo)) and "Stats" (w=/r=/corriendo=).
     13 rows, panel 270x286.
3. Server/game/misc/DanteDebug.server.luau v3
   - Same RIG_STATE whitelist (jump = normal, per user confirmation).
   - watchRigParts: alert if leg1/leg2 missing (flow will hang → update
     morphs). guardian in the 1 Hz sampler (every 2nd tick, not frozen):
     walkingSpeed<10 → 16, runningSpeed<20 → 30, canRun/canMove/canJump
     nil → true, proxy WalkSpeed in (0,10) → 16.

### 13.3 CONNECTIONS (who reads leg1/leg2 — all verified safe)

- animator/playerSounds/init.luau 28-29: WaitForChild (THE hang — now
  satisfied); 210-216 fire emitters (shadow tag only — never for Dante).
- animator/playerSounds/shortcuts.luau 314: footsteps from
  particlesStorage (not legs). setTargetSounds CREATES the walk/land/
  crawl/jump/climb sounds in the HRP if missing → no further hang.
- clientReplication/shortcuts.luau 550+/667+: setHomingAttack/
  stopHomingAttack/setShoeEffectsState (event-driven; shoe structure
  provided just in case).
- Server mapMechanics/ChaosEmeralds: super-form recolor lists (sonic
  only). Server misc+admin expressions.server.luau: leg1/leg2 read but
  unused (dead decompiled vars). morphs friction loop: legs match "leg"
  name → friction applied, irrelevant (CanCollide=false). RigConverter
  R15_PARTS_TO_HIDE: "leg1"/"leg2" NOT in list → untouched.
- Hud "run" button: created by setRunningMechanic via
  mobileButtons.createMobileButton("run","run","runButton",false,hud,
  true) — frame named "run" inside PlayerGui.gui.hud, exists on ALL
  devices (visible only on touch) → used as the "is the TD flow wired?"
  detector.

### 13.4 WHAT THE USER WILL SEE AFTER S42

- Console (server): "[MORPHS][DANTE] ... Legs TD creadas ... stats
  normalizados (walk 16 / run 30)."
- Panel: "Flujo TD: OK (TD cableado)" + "Stats: w=16 r=30 corriendo=false".
- Shift/L2 (hold) or the setting's toggle: Dante runs at 30, walks 16;
  run animation kicks (DanteAnimate reads stats.isRunning and the
  speed threshold walkingSpeed+4).
- If a morph pre-S42 is ever left installed: warning
  "FLUJO TD COLGADO ... sprint de RESPALDO activo" and the fallback
  keeps sprint working anyway.

## 14. SESSION 44 (2026-12-28) — "vez lo sabía": jump_blocked PERSISTS after S43 → the RIG Humanoid pin

### 14.1 The evidence that broke the S43 theory

User screenshot taken ~12 min AFTER installing S43 (debug v4 format
live: "jumpPower 60.0 / stats 60 / pendiente 0.0" — only v4 prints
those): state Running→Jumping logged, then "JUMP_BLOCKED: salto pedido
pero velY=-0.0". JumpPower was ALIVE (60) — so S43's "stun zeroes
JumpPower" was only a secondary hole, not the killer. Signature: state
enters Jumping + JumpPower 60 + grounded flat grass + velY EXACTLY ~0
→ the engine applied no vertical impulse, or a force cancels it within
the same step.

### 14.2 Root cause (the real one)

The visible Dante body (DanteRig) carries its own Humanoid
(rigHumanoid), welded root-to-root into the player's avatar assembly
(the proxy). morphs [4] forces it to Physics state and re-forces on
every StateChanged — BUT THAT CODE RUNS ON THE SERVER, and the
assembly is simulated by the CLIENT (network ownership). Server-side
ChangeState/SetStateEnabled do NOT stick on a client-simulated
humanoid: client-side, the rig Humanoid runs its own state machine →
Running while grounded → its stand/leg force acts on the WHOLE shared
assembly (proxy+rig weld = one rigid body). The proxy's jump impulse
(+60 Y) is cancelled by the rig's stand force within a step: walk/run
keep working (the pin is VERTICAL only), the Jumping state still
transitions, velY reads ~-0.0. The classic "second humanoid = can
walk, can't jump".

Proof trail in our own history:
- S41 debug alerted "RIG_STATE_HIJACK: el Humanoid del rig salió de
  Physics" and the user translated it as "sali de psi" when jumping —
  the rig Humanoid was leaving Physics exactly on jumps even then.
- S42's debug rewrite WHITELISTED Running/Jumping/Freefall/Landed as
  "normal puppet states" (RIG_STATES_NORMALES — to silence the alerts)
  instead of investigating: the pin went unwatched from then on.
- Timeline matches: the jump broke right after S42 (when the animator
  flow began fully running for Dante), not after any property change.

### 14.3 Fix (S44, 3 files, Dante-scoped only — shared TD files untouched)

1. `StarterGui/client/DanteMovementDebug.client.luau` (v5)
   - bindRig now NEUTRALIZES the rig Humanoid ON THE CLIENT (the side
     that simulates the assembly): forcePuppetPhysics() disables
     Running/RunningNoPhysics/StrafingNoPhysics/GettingUp/Jumping/
     Freefall/Landed/Seated/Swimming + ChangeState(Physics); runs once
     on bind; a StateChanged guard re-forces on any escape and alerts
     RIG_STATE_HIJACK. Replaces the wrong S42 whitelist.
   - Jump monitor v2: JUMP_BLOCKED now reports UseJumpPower, JumpHeight
     and the rig Humanoid state. PHYSICAL RESCUE: if velY<15 at 0.15s
     after a jump request with no legit freeze (stun/downed/dead/grab/
     trophy/ragdoll/Super/canJump=false; Freefall/Swimming excluded),
     applies hrp.AssemblyLinearVelocity=(vx, JumpPower, vz) from the
     client and warns "JUMP_BLOCKED + RESCATADO (S44)"; a 0.2s follow-up
     reports "RESCATE INSUFICIENTE" with full data if an external force
     still pins the assembly (next diagnostic goldmine).
   - UseJumpPower guard (restored to true if hijacked to false — mode
     flip = the engine ignores JumpPower). JumpHeight only ALERTED (the
     game touches it legitimately).
   - Panel "Salto" row: "60 (spec 60, UJP ok, JH 8.5, rig Physics)".
2. `Server/game/morphs.server.luau`
   - [4] rig puppet contract: the same state disables SERVER-side
     (covers server-simulated moments, e.g. cutscenes/teleports; the
     client-side block in the debug is the one that counts at runtime).
   - [9] JumpHeight=8.5 pinned at attach beside UseJumpPower=true +
     JumpPower=60 (if anything flips the mode to JumpHeight, a 0 there
     would mean a dead jump; 8.5 ≈ the arc of JumpPower 60).
3. `Server/game/misc/DanteDebug.server.luau` (v5)
   - Logs the proxy jump config when the monitor starts (JumpPower/
     UseJumpPower/JumpHeight/WalkSpeed) + restores & alerts on
     UseJumpPower hijack to false.

### 14.4 Why layered (defense in depth)

Layer 1 kills the pin at the source (client-side puppet Physics).
Layer 2 (morphs) restates the contract server-side. Layer 3 (rescue)
makes the jump happen EVEN IF some unknown force remains. Layer 4
(diagnostics: UseJumpPower/JumpHeight/rig state inside JUMP_BLOCKED +
panel + the RESCATE INSUFICIENTE follow-up) guarantees that any future
report contains the exact data needed. The S43 guardians stay: they
closed a real secondary hole (stuns leaving JumpPower 0 forever).

### 14.5 Verification performed this session

- scripts/apply_s44.py: 10 marker-based edits, each with uniqueness
  asserts; check_luau.py block/paren balance OK on the 3 files.
- Region re-reads of every edit; 3 indentation defects introduced by
  the patch script in morphs (2 lines lost leading spaces + a merged
  line) were caught in review and fixed; grep sanity: single
  occurrences of every new block, no duplicated statements left.
- grep "v5 cargado"/"(servidor v5)" prints present on both monitors.

## 15. Session 45 (2026-12-28) — S45: BUILD VISIBLE + install validation

### 15.1 The 3rd "jump broken" report was a false alarm (fix never installed)

- New screenshots still showed v4 formats: alert "JUMP_BLOCKED: salto pedido
  pero velY=... (JumpPower %.1f al pedirlo, stats.jumpPower %s, ...)" with
  NO UseJumpPower/JumpHeight/rigHum fields, and panel "Salto: 60 (spec 60)"
  (v5 prints "60 (spec 60, UJP ok, JH 8.5, rig Physics)").
- The delivered S44 zip was re-verified byte-identical to repo v5 (diff x3)
  → the user never installed it; Studio kept running S43/v4. The S44 jump
  fix (client-side rig-Humanoid neutralization + physical rescue) has NEVER
  executed in the user's place. S44 theory + fix remain unchallenged.

### 15.2 What S45 adds (no jump-logic changes)

- `local SCRIPT_BUILD = "S45"` in the 3 Dante files.
- Panel header: "DANTE · DEBUG MOVIMIENTO (F8) · S45".
- Client monitor start: banner "[DANTE-DEBUG] BUILD S45 ACTIVO (cliente)..."
  + cross-check of `workspace.DanteMorphsBuild` /
  `workspace.DanteDebugSvBuild` → alert "INSTALACION INCOMPLETA: cliente
  S45, morphs X, debug-servidor Y" (nil = file never replaced).
- morphs.server.luau sets `DanteMorphsBuild="S45"` at boot (top level,
  after the remotes locals); DanteDebug sets `DanteDebugSvBuild="S45"` at
  boot and also alerts server-side if the morphs build differs.
- Jump rescue message prints the live build: "JUMP_BLOCKED + RESCATADO
  (S45): ...". Attach log now reads "[MORPHS][DANTE] [S45] Rig R15
  adjuntado...". Server monitor log: "es DANTE. Monitor servidor S45
  activo (baseline ...".
- USER INSTALL CHECK (1 step): morph to Dante → console MUST show
  "[DANTE-DEBUG] BUILD S45 ACTIVO (cliente)"; panel header MUST end in
  "· S45"; panel "Salto" row MUST read "60 (spec 60, UJP ok, JH 8.5, rig
  Physics)". Anything else = stale file(s); the INSTALACION INCOMPLETA
  alert names exactly which side is stale.

### 15.3 Game's own jump systems (catalogued — NOT Dante bugs)

- `default.luau SetJumpCooldown` (wired by init.client.luau:254 at join, on
  the proxy humanoid): v164 fires on EVERY Jumping event; rigs NOT in the
  whitelist (rouge/eggman/cream/tails/shadow/sonic/sally/sallytrue/
  sallyspect/vanilla/fiona — dante NOT included) get the Jumping state
  disabled at their FIRST jump; every character has a 1.8s no-jump window
  after each landing (Jumping re-enabled only if stats.canJump==true).
  A "knockback" child part forces stats.canJump=false while it exists.
  Do NOT "fix" this for Dante alone — it is the game's own cooldown.
- `Anti-Ragdoll.client.luau`: BodyGyro MaxTorque (9e9, 0, 9e9) on the proxy
  root (Y=0 → cannot pin vertical) + forces states only on the FIRST
  Humanoid it finds (the proxy). Re-enables every Motor6D in descendants
  (incl. the rig's — harmless, we do not disable them). Not a jump blocker.

### 15.4 S45 delivery (zip — only modified/created files)

- Server/game/morphs.server.luau (S45)
- Server/game/misc/DanteDebug.server.luau (v6 · S45)
- StarterGui/client/DanteMovementDebug.client.luau (v6 · S45)
- GUIA_INSTALACION_S45.md + CACHE.md + LEARNING.md (docs, always included)
- Verification: scripts/apply_s45.py (12 S45 markers + 7 S44 no-regression
  markers, all green) + check_luau.py balance OK on the 3 files + region
  re-reads of every edit.

## 16. SESSION 46 (2026-12-28) — S46: DANTE ANIMATIONS — the T-pose root cause & fix

### 16.1 User report & repo update

"Puedes arreglar las animaciones de dante? Les coloque las animaciones a su
datastorage y aun sigue en pose T todavia. (son las animaciones correctas yo
las subi." — user pushed commit 53ef24c "Update dataStorage.luau" (their
first-ever own code edit): replaced the dante animation entry in
`dataTable.animations.dante` (StarterGui/client/dataStorage.luau) with
THEIR OWN re-uploaded animation ids: idle 114242084724321 (×3), walk
119704731157430 (×3), run 73157125998404 (×4), jump 103691164485421, fall
130153371373870, land 0, dead 90560338106849, stunned 114242084724321
(their idle); downed/crawl/grabbed/hallucinating left as before. Also
pushed S41–S45 sessions to GitHub (their origin/main = their live game,
including a restructure: the old `Workspace/characters/dante` stub folder
became `ReplicatedStorage/dummies/selection/dante dummy`, and
`Workspace/characters/Dante/DanteAnimate.client.luau` (the S40 file) was
deleted from the repo — in Studio the rig + DanteAnimate live in
**ServerStorage.characters.Dante**, which Rojo does not export, so the
repo cannot see the rig).

### 16.2 Root cause of the eternal T-pose (definitive)

The visible Dante body (DanteRig, nested in the invisible proxy) is
animated ONLY by the LocalScript `DanteAnimate` inside the rig — the
game's own animator (StarterGui/client/animator/init.luau) builds tracks
on the PROXY humanoid's Animator (invisible for Dante). DanteAnimate v1
(S40) sourced ids from: (1) the rig's Animate_Drawers (the PursuitCore
dump Animate = FOREIGN ids), (2) drawers under the script, (3) hardcoded
DEFAULT_IDS — all PursuitCore originals. Roblox only plays animations
owned by the game owner (or shared by them) → every candidate id belongs
to the PursuitCore owner → LoadAnimation "succeeds" but the track stays
at Length 0 forever → nothing ever plays → T-pose since day one. The
user's dataStorage edit was the right idea but NO code path read
`animations.dante` for the rig (the animator reads it for the invisible
proxy only).

### 16.3 Fix (4 files — physics/jump systems untouched, verified identical to origin/main)

1. `Workspace/characters/Dante/DanteAnimate.client.luau` — FULL REWRITE
   (v2 · S46; delivered as the paste-into-rig file, same as S40 flow):
   - ID SOURCES per state, priority order: (1) client dataStorage
     `animations.dante` (reads via PlayerGui.client.dataStorage module,
     pcall-protected, retry up to 15 s in the 10 Hz loop for late
     discovery, full candidate rebuild when found); (2) drawers
     (Animate_Drawers / Animate / script children, incl. SprintJump/dead
     aliases); (3) DEFAULT_IDS — now the USER'S OWN uploaded ids
     (idle 114242084724321, walk 119704731157430, run 73157125998404,
     jump 103691164485421, fall 130153371373870, die 90560338106849,
     stunned=idle, grabbed 104708347226899 game-generic; downed 140045885855455
     + crawl 71615767369070 still PursuitCore-old, documented).
   - KEY MAPPING from dataStorage: idle/walk/run/jump/fall[1] → same
     states; downed[1] → downed, downed[2] → crawl; dead[1] → die;
     stunned[1] → stunned, grabbed[1] → grabbed (NEW states, were idle);
     OPTIONAL key `sprintJump = { ID }` (else jump plays for sprint-jump;
     the user's old NOTE wrongly suggested reusing the fall id —
     documented instead as the optional key).
   - DEAD-ID VALIDATION: LoadAnimation on a foreign id returns a track
     stuck at Length 0. At t≈2.5 s and t≈6 s (and after any rebuild) each
     state's track is re-checked: Length 0 → hot-swap to the first
     candidate with Length > 0 (warns with the dead id and the
     replacement); if NO candidate is alive → the state falls back to a
     live sibling (FALLBACK_STATE chain: sprintJump→jump, crawl→downed→
     idle, run→walk, ... — NEVER T-pose) and the console says exactly
     which animation to re-upload and where to put the new id.
   - Startup print `[DANTE-ANIMATE] S46 activo. <state>:<source>, ...`
     (source = dataStorage | cajon | default); rig attributes:
     `DanteAnimateBuild="S46"` (install check) + `DanteAnimState`
     (existing, panel reads it). Loose mode (selection dummy) unchanged:
     idle only. Cleanup on Destroying unchanged.
2. `StarterGui/client/animator/animationTables.luau` — SHARED file, 2-line
   guard (the ONLY shared-game edit this session, pattern copied from the
   file's own SUPER_IDS convention): mainAnimations.land and
   carryAnimations.land now use
   `(subAnimationsAssets.land[1] ~= 0 and subAnimationsAssets.land[1]) or 123297577549073`
   — the user's `land = { 0 }` would otherwise produce a dead/id-0 land
   track that everything touching mainAnimations.land (stopAllLandingAnimations,
   whenLanded) could trip over. 0 → game-generic land. No effect on any
   other character (their land[1] ≠ 0).
3. `StarterGui/client/dataStorage.luau` — base = the USER'S version from
   origin/main (their animation ids intact, byte-verified); only the
   SprintJump NOTE comment replaced with accurate docs for the optional
   `sprintJump = { ID }` key.
4. `StarterGui/client/DanteMovementDebug.client.luau` → v7 · S46:
   SCRIPT_BUILD="S46"; panel "Anim" row now shows
   `<state> · <DanteAnimateBuild>`; alerts "SIN ANIMADOR" (no DanteAnimate
   child inside the rig) and "DanteAnimate VIEJO (S40...)" (running but no
   build attribute); build cross-check is now TOLERANT: morphs /
   debug-servidor are valid from S45 up (S46 changes no physics — an
   S46-only client with S45 server files is a CORRECT install; only
   <S45 or nil alerts).

### 16.4 State of the pending jump_blocked bug

Not forgotten, NOT touched: S45's conclusion (fix never installed) plus
the user's push proves S45 IS now installed (S45 files in origin/main).
The user's current report is about animations only; jump rescue/UseJumpPower/
rig-neutralization code verified intact by test_s46.py no-regression
markers. If jump_blocked still reproduces on S45, its RESCATE INSUFICIENTE
follow-up output (S44) is the next diagnostic.

### 16.5 Verification performed (scripts/test_s46.py — 61/61 green)

- check_luau balance (blocks/parens/strings) on all 4 files.
- DanteAnimate v2: BUILD S46, attribute published, reads
  dataStorage.animations.dante, pcall require, Length>0 validation,
  FALLBACK_STATE, stunned/grabbed states, 2.5s/6s revalidation, 15 s
  dataStorage retry, DanteAnimState kept, drawers kept, user's ids as
  defaults, exactly 2 "[VIEJA PursuitCore]" marks, touches NO physics
  (no JumpPower/WalkSpeed/SetStateEnabled writes).
- animationTables: guard present exactly 2×, SUPER_IDS pattern intact.
- dataStorage: all 10 of the user's edited ids byte-verified present;
  land = { 0 } preserved; S41-v3 marker + auto-report preserved.
- DanteMovementDebug: S46 build, animator checks, tolerant cross-check,
  all S42–S45 jump/mobility markers intact.
- morphs.server.luau / DanteDebug.server.luau / animator/init.luau
  verified BYTE-IDENTICAL to origin/main (physics untouched).

### 16.6 S46 delivery (zip — only modified/created files)

- Workspace/characters/Dante/DanteAnimate.client.luau (v2 · S46 — paste
  into the rig in ServerStorage.characters.Dante; optional: also into
  the "dante dummy" for the selection preview)
- StarterGui/client/animator/animationTables.luau (land=0 guard)
- StarterGui/client/dataStorage.luau (user's ids + fixed sprintJump note)
- StarterGui/client/DanteMovementDebug.client.luau (v7 · S46)
- GUIA_INSTALACION_S46.md + CACHE.md + LEARNING.md (docs, always included)

USER INSTALL CHECK: morph to Dante → console MUST print
"[DANTE-ANIMATE] S46 activo. idle:dataStorage, ..." and the panel "Anim"
row MUST show "· S46". "SIN ANIMADOR" in the panel = the script was not
pasted INSIDE the rig. "MUERTA(...)" lines name the ids to re-upload
(known: downed 140045885855455 / crawl 71615767369070 are still
PursuitCore's; Dante uses a sibling animation meanwhile — never T-pose).

---

## 17. SESSION 47 (2026-12-28) — S47: POSE T DEFINITIVE FIX — EXTERNAL ANIMATOR

### 17.1 What the user reported (exact failure chain)

User: "aun sigue en pose T todavia... el animate tiene info y esta revivido
y el datastorage tiene animacion el juego aun sigue tomandolo como si no
tuviera (Sin animador)". Panel screenshot shows the S46 warning repeating
every 10s: "SIN ANIMADOR: ... pegarlo como hijo del rig
ServerStorage.characters.Dante, zip S46".

ROOT CAUSE (why S46 failed even though dataStorage was correct): S46's
animator had to be MANUALLY PASTED INSIDE the rig as a direct child named
exactly "DanteAnimate" (LocalScript). Three traps killed that:
1. The user "revived" the rig's OLD dump "Animate" stub and pasted the info
   there — but morphs.server.luau block [2] RENAMES any rig child named
   "Animate" to "Animate_Drawers" and sets Enabled=false (it's the old TD
   animator with PursuitCore's dead ids). The paste was auto-disabled at
   every selection → "SIN ANIMADOR" + T-pose forever.
2. Guide bug: S46 said "ServerStorage.characters.Dante" — in Studio EDIT
   mode that folder does not exist; morphs moves Workspace.characters to
   ServerStorage only at RUNTIME (morphs.server.luau lines 20-21:
   `workspace.characters.Parent = ServerStorage`).
3. findDanteAnimateTemplate (morph fallback, recursive search inside
   ServerStorage.characters' "dante" child) only rescues scripts that are
   actually inside that container — a paste in the wrong copy of the rig
   (or into the Animate stub, or as a non-BaseScript) is never found.

KEY LESSON: any fix that requires pasting scripts inside the rig in
ServerStorage/Workspace.characters is fragile for this user. Fixes must
install into StarterGui > client (proven install path: user replaced
DanteMovementDebug/dataStorage there successfully many times).

### 17.2 The S47 fix — DanteAnimator (EXTERNAL animator)

NEW FILE `StarterGui/client/DanteAnimator.client.luau` (LocalScript, ~850
lines). Port of the S46 in-rig animator with the rig discovered EXTERNALLY:

- Discovery: (a) own character — CharacterAdded + CollectionService tag
  "dante" (morph does NOT respawn; tag pattern copied from the proven
  DanteMovementDebug pending-connection flow) → polls up to 45 s for the
  child "DanteRig" (morph names the clone DanteRig, morphs.server.luau
  line 458); (b) selection preview — Workspace.DescendantAdded + startup
  scan for Models named "dante dummy" (case-insensitive; the dummy is
  cloned into the selection map by selection/init.luau setSelectionDummy;
  LocalScripts do NOT run inside Workspace so the old S46 optional-paste
  advice for the dummy could never work — this fixes the preview too).
- Session architecture: sessions[rig] → {candidates, tracks, trackCache,
  trackSource, currentTrack, currentState, isProxyMode, ...}; one global
  Heartbeat drives all sessions at 10 Hz each (accumulator gate); sessions
  not yet initialized are skipped (session.ready set at end of setup task;
  session whose rig dies before Humanoid is found is stopped, not leaked).
- Coexistence with the internal animator: after finding the rig's Humanoid
  + Animator, waits up to 2 s for an internal child "DanteAnimate" that is
  a LocalScript AND publishes rig.DanteAnimateBuild (S46+ does this in its
  first frame). If found → external STANDS DOWN (only one animator, ever).
  If the internal exists but never reports build (old S40/broken) or is a
  server Script → external disables it locally (Enabled=false, client-side
  only; server-Script animations never replicate to the owning client
  anyway) and takes over. A server-Script internal does NOT count as a
  live animator (its tracks don't replicate to the owner).
- Id sources (same priority as S46): 1) dataStorage.animations.dante via
  require(PlayerGui[.client].dataStorage).requestAsset("animations","dante")
  — THE user's edit spot; 2) rig drawers "Animate_Drawers"/"Animate"; 3)
  DEFAULT_IDS (the owner-uploaded set: idle 114242084724321, walk
  119704731157430, run 73157125998404, jump/sprintJump 103691164485421,
  fall 130153371373870, crawl 71615767369070*, downed 140045885855455*,
  die 90560338106849, stunned=idle, grabbed=104708347226899; * = old
  PursuitCore ids that don't load here — known, sibling-fallback covers).
- Validation identical to S46: foreign-owner ids "load" but Length=0 →
  re-validated at ticks 25/60 (~2.5s/6s) → switch to next live candidate
  in-place (hot swap, keeps playing state) → if none live, fall to sibling
  state (FALLBACK_STATE chain) → never T-pose. dataStorage retry up to 15 s
  (150 attempts × 0.1 s) then drawers/defaults.
- State machine identical to S46 (computeState): die (tag/health) > downed
  (crawl if moving) > stunned > grabbed > Freefall→fall > Jumping→
  sprintJump if stats.isRunning else jump > Climbing/Swimming→walk >
  MoveDirection: run if stats.isRunning OR speed>walkingSpeed+4 else walk
  > idle. Loose rigs (dummy) are idle-only (isProxyMode=false). PROXY
  MODE IS READ-ONLY: reads the proxy Humanoid/tags/stats, writes NOTHING
  to physics (no JumpPower/WalkSpeed/SetStateEnabled writes anywhere).
- Publishes for the debug panel: rig.DanteAnimateBuild="S47-ext",
  rig.DanteAnimState on every state change. Only the LOCAL player's rig is
  animated (animation replication shows it to everyone else).

### 17.3 DanteMovementDebug → v6 · S47

- SCRIPT_BUILD="S47"; startup banner + final print updated.
- "Anim" row rewritten: 1st branch rig.DanteAnimateBuild set (any animator
  reporting: "S47-ext" external / "S46" internal) → `<state> · <build>`;
  2nd branch internal child exists but no build → "interno sin build" +
  alert pointing to install the EXTERNAL DanteAnimator (zip S47); 3rd
  branch nothing → 6 s grace (monitorStartedAt, external needs seconds to
  find the rig + read dataStorage) then "SIN ANIMADOR" + alert "crear
  LocalScript 'DanteAnimator' en StarterGui > client" — NO more
  "pegarlo como hijo del rig" instructions (that text caused the bug).
- The old S46 alerts ("zip S46", "pegarlo dentro del rig") removed.
- Mismatch detection (moving with idle anim / stopped with walk-run anim)
  kept — works with both internal and external state attributes.
- Cross-build validation unchanged: morphs/debug-servidor valid from S45.

### 17.4 Why NOT the alternatives (decision record)

- Extending findDanteAnimateTemplate to also search Workspace.characters:
  rejected as PRIMARY fix — still depends on manual paste + rig internals.
  The external animator makes the whole rig-paste class of failures
  impossible. (The internal S46 path still works if ever pasted correctly
  — external stands down; Rojo users keep the internal flow.)
- Merging the animator INTO DanteMovementDebug (single-file install):
  rejected — monitor vs. fix separation; a debug-script error would kill
  the animator too; file would exceed 1900 lines.
- Auto-injecting a LocalScript from a server script at runtime: IMPOSSIBLE
  in Roblox (scripts cannot set .Source at runtime; Instance.new of
  scripts can't carry code). This is WHY the external client-side approach
  is the only robust option.

### 17.5 Verification performed (scripts/test_s47.py — 67/67 green)

- check_luau balance (blocks/parens/strings/comments) on both files.
- DanteAnimator: no script.Parent usage; DanteRig discovery; tag "dante";
  "dante dummy" preview; EXT_BUILD="S47-ext"; publishes both attributes;
  LocalScript-only stand-down; disables broken internal; session.ready
  flag set AND guarded; dataStorage requestAsset source; drawers; defaults;
  Priority assignments; Length==0 detection; resolveLiveFallback; all 11
  states covered by STATE_KEYS/FALLBACK_STATE (idle excluded from fallback
  by design)/TRACK_PRIORITY; no infinite WaitForChild.
- DanteMovementDebug: S47 build, monitorStartedAt grace, new SIN ANIMADOR
  text (external install), no leftover "pegarlo como hijo del rig",
  "estado · build" row.
- Regression: morphs.server.luau, DanteDebug.server.luau, dataStorage.luau,
  animationTables.luau, Workspace/characters/Dante/DanteAnimate.client.luau
  (internal S46 kept working for Rojo users), selection/init.luau all
  verified BYTE-IDENTICAL to origin/main — jump/mobility fixes (S42–S45)
  untouched.

### 17.6 S47 delivery (zip — only modified/created files)

- StarterGui/client/DanteAnimator.client.luau (NEW · external animator)
- StarterGui/client/DanteMovementDebug.client.luau (v6 · S47)
- GUIA_INSTALACION_S47.md + CACHE.md + LEARNING.md (docs, always included)

USER INSTALL CHECK: morph to Dante → console MUST print
"[DANTE-ANIMATOR] S47 externo activo (jugador ...). idle:dataStorage, ..."
and panel F8 "Anim" row must show "idle · S47-ext". "SIN ANIMADOR" after
that = DanteAnimator LocalScript missing/misnamed/wrong type in
StarterGui > client. T-pose should be gone with ZERO rig edits.

### 17.7 Open items

- jump_blocked: S45 files are pushed (user's GitHub has them); no new
  reports since. If it reproduces, the S44 "RESCATE INSUFICIENTE"
  diagnostics are the next step.
- downed/crawl ids are still PursuitCore's (MUERTA warnings expected until
  the owner re-uploads those two; sibling fallback keeps Dante animated).

---

## 18. SESSION 48 (2026-12-28) — DANTE ANIMATION MAP (verified line index)

> NOTE (S49): the DanteAnimator line numbers in §18.2 belong to the S47
> file. For the CURRENT file (S49, 963 lines) see §19.4 and
> EXPLICACION_ANIMACION_DANTE.md (re-verified by scripts/test_s49.py).

User request: "necesito una explicación donde de todos los archivos se
maneja la animación de Dante" — WHERE, among all files, Dante's animation is
handled. Pure explanation task: NO code was changed. Everything below was
re-verified by reading the files at HEAD `771eec9` (same commit S47 shipped
in; origin/main == HEAD, no newer commits).

### 18.1 The 3-file answer (memorize this)

| Question | File | Studio location |
|---|---|---|
| WHO animates (engine) | `StarterGui/client/DanteAnimator.client.luau` (852 lines, S47) | StarterGui > client > DanteAnimator (LocalScript) |
| WHICH ids | `StarterGui/client/dataStorage.luau` → `dataTable.animations.dante` (lines 1426-1442) | StarterGui > client > dataStorage (ModuleScript) |
| HOW the body reaches the player | `Server/game/morphs.server.luau` Dante ATTACH block (454-725) | ServerScriptService > game > morphs |
| Backup engine (optional, in-rig) | `Workspace/characters/Dante/DanteAnimate.client.luau` (664 lines, S46, `rig = script.Parent`) | pasted inside the rig (ServerStorage.characters.Dante at runtime) |

User rule of thumb: change an id → edit dataStorage only; change WHEN a state
plays → edit DanteAnimator only; morphs is never touched for animation.

### 18.2 DanteAnimator.client.luau — verified function index (S47)

- 74-86 DEFAULT_IDS (owner-uploaded ids; crawl/downed marked old PursuitCore)
- 89-92 STATE_KEYS (11: idle walk run jump sprintJump fall crawl downed die
  stunned grabbed) · 94-105 FALLBACK_STATE · 107-119 TRACK_PRIORITY
- 130-169 animationIdFromDrawer (4 dump drawer formats)
- 211-248 harvestDataStorage — line 230
  `ds.requestAsset("animations","dante")`; uses ONLY [1] of each key
  (downed[1]→downed, downed[2]→crawl, dead[1]→die, optional sprintJump)
- 250-266 harvestDrawers (Animate_Drawers / Animate) · 269-278
  buildSessionCandidates (order dataStorage > cajon > default)
- 281-301 loadTrack (LoadAnimation on the RIG's Animator, cache, warn once)
- 303-317 pickTracks · 325-336 resolveLiveFallback · 338-397 validateTracks
  (Length==0 → next live candidate, hot swap; none live → sibling state)
- 399-417 reportSummary → console `[DANTE-ANIMATOR] S47 externo activo
  (<label>). idle:dataStorage, ...` (`MUERTA(id)` after live check)
- 422-445 findProxyCharacter / refreshProxyMode (reads PlayerGui.stats)
- 447-462 setCurrentState (Stop/Play 0.15 fade, publishes rig.DanteAnimState)
- 476-545 computeState — priority: die (tag dead / health<=0) > crawl (downed
  + moving) > downed > stunned > grabbed > Freefall→fall > Jumping→
  sprintJump if stats.isRunning else jump > Climbing/Swimming→walk > moving:
  run if isRunning or speed>walkingSpeed+4 else walk > idle; loose rig → idle
- 565-619 ONE global Heartbeat, 10 Hz per session; dataStorage retry ≤150
  ticks (15 s); revalidation at ticks 25 and 60
- 645-762 startSession (≤5 s Humanoid/Animator wait, 2 s internal-animator
  coexistence check lines 701-735, publishes rig.DanteAnimateBuild="S47-ext")
- 767-816 own-character watch (tag "dante" → child "DanteRig", 45 s)
- 823-850 selection dummy watch (Model "dante dummy" in Workspace → idle only)

### 18.3 Supporting files (role in animation only)

- `StarterGui/client/animator/animationTables.luau` 41-46 & 107-108 — land=0
  guard (game animator, invisible proxy).
- `StarterGui/client/animator/init.luau` 15-18 captures player.Character;
  61-79 morphed handler loads `animations.<char>` on the PROXY Animator —
  never animates DanteRig.
- `StarterGui/client/DanteMovementDebug.client.luau` 105 SCRIPT_BUILD="S47";
  1044-1068 panel "Anim" row + "SIN ANIMADOR" alert.
- `StarterGui/client/DanteInstallCheck.client.luau` 122-126 checks
  `animations.dante` exists in dataStorage.
- `Server/global/RigConverter.server.luau` 49-71 anti-R15 bypass (keeps the
  visible body alive; not animation).
- `StarterGui/client/selection/init.luau` 242-265 setSelectionDummy clones
  "dante dummy" into Workspace (preview → animated by DanteAnimator).
- `morphs.server.luau`: 44 name list · 233 resolveDanteRig · 254
  findDanteAnimateTemplate · 367-377 clone · 454-522 stats + tags ·
  **524-548 block [2]: rig child "Animate" → renamed "Animate_Drawers" +
  Enabled=false; enables/clones "DanteAnimate"** · 624-630 parent as
  "DanteRig" + NativeRigWeld · 661-688 proxy HipHeight.

### 18.4 NOT animators (do not confuse)

- `ReplicatedStorage/dummies/selection/dante dummy/Animate.client.luau` =
  115-byte decompiled stub ("Decompiling is disabled") — does nothing.
- Pasting code into the rig's old "Animate" never works (auto-renamed +
  disabled by morphs block [2]).

### 18.5 S48 delivery (zip — only modified/created files; no code)

- EXPLICACION_ANIMACION_DANTE.md (NEW, Spanish, user-facing explanation)
- CACHE.md + LEARNING.md (docs, always included)

Verification: every line range in §18 and in the explanation was read
directly from the files at HEAD (not copied from memory); HEAD vs
origin/main identical (`771eec9`); `git status` clean before edits.

---

## 19. SESSION 49 (2026-12-29) — S49: JUMPS + CLIENT-SIDE BODY COLLISION

User report (two problems):
(a) "la animación jump no se reproduce a veces; hace la de sprint jump en un
salto normal, y en los sprint debería usar la animación fall";
(b) "se siente que el hip de Dante no es suficiente: al caminar el modelo se
mueve un poco de lado a cada paso; en escalones se atranca con pequeñas
inclinaciones y se desliza lento; no pasa con los personajes normales de TD".

### 19.1 Root causes found in code (HEAD `771eec9` before the fix)

1. **isRunning is a KEY state, not a movement state.** TD sets
   `stats.isRunning = true` on the "run" action press and `false` on release
   (`StarterGui/client/animator/movement.luau` 97-110), or toggles it in
   toggle mode (113-125) — regardless of whether the player moves. The
   S47 DanteAnimator classified a jump as "sprintJump" from `isRunning`
   ALONE (old computeState Jumping branch) → a standing jump with Shift
   held (or sprint toggled on) was treated as a sprint jump.
2. **"sprintJump" had no animation of its own**: dataStorage has no key, so
   candidates fell to drawers, then DEFAULT_IDS.sprintJump = the JUMP id.
   So sprint jump and normal jump shared one track.
3. **Jump was polled, not event-driven**: computeState runs at 10 Hz with a
   0.15 s fade-in; the engine's Jumping state is short (~0.3 s at JumpPower
   60, shorter on a quick tap) → the jump animation often showed for a
   fraction of its fade. TD's own animator reacts to `humanoid.Jumping`
   with `jump:Play(0.05)` (`animator/init.luau` 231-240, bound at 351).
4. **Rig collision was only reverted on the SERVER.** morphs [3]
   (morphs.server.luau 550-572) and DanteDebug.server (192-200) set/keep
   CanCollide=false; the CLIENT (physics owner of the character) only
   ALERTED (old DanteMovementDebug 527-531 "COLISION ON ..."). Roblox's
   Humanoid can re-enable limb collision on the simulating client; the
   server never sees those flips. A colliding rig foot/leg at floor level
   explains the per-step sideways nudge and the stair catches. (HYPOTHESIS
   at runtime — cannot be reproduced in the sandbox; S49 ships the fix
   AND the proof: the new alert fires when it happens.)

### 19.2 The S49 fix — 2 client files (StarterGui > client, proven install path)

`StarterGui/client/DanteAnimator.client.luau` → BUILD "S49" (963 lines):
- STATE "sprintJump" REMOVED from DEFAULT_IDS / STATE_KEYS /
  FALLBACK_STATE / TRACK_PRIORITY / DRAWER_ALIASES / harvestDataStorage.
  A `sprintJump` key in dataStorage is ignored (harmless if present).
- `isReallyRunning(session)` (499-507): stats.isRunning == true AND
  horizontal speed > walkingSpeed + 4 (same threshold as the run state).
- `computeState` (515-600): Freefall → "jump" while a NORMAL jump is younger
  than JUMP_MIN_TIME (0.3 s), else "fall"; Jumping → "fall" if really
  running else "jump" (registered once per jump via `noteJump`; cleared on
  the ground and on Landed).
- EVENT path: `onProxyStateChanged` (621-637) on the proxy Humanoid's
  StateChanged: Jumping → noteJump + setCurrentState immediately (pcall);
  Landed → clear. `bindProxyState` (641-658) keeps the connection on the
  current proxy Humanoid (called from the Heartbeat re-read and from
  startSession; disconnected in stopSession). Handler ignores events until
  session.ready.
- `FADE_IN = { jump = 0.05 }` (106-108); `setCurrentState` uses
  `Play(FADE_IN[state] or 0.15)` (478).
- Physics untouched: no JumpPower/WalkSpeed/SetStateEnabled writes.

`StarterGui/client/DanteMovementDebug.client.luau` → SCRIPT_BUILD "S49":
- Rig part CanCollide listener (533-568) now SETS CanCollide=false on the
  client (pcall), counts reverts and alerts (throttled 3 s):
  "COLISION ON en parte del rig '<name>' -> desactivada en cliente [S49] (N reversiones...)".
- `RunService.Stepped` sweep (570-580) over all rig BaseParts before each
  physics step (belt and braces for deferred signal scheduling).
- Install hints "zip S47" → "zip S49"; Anim row comment generic.

### 19.3 Decision record (what was NOT done, and why)

- Collision groups for the rig (bulletproof vs CanCollide flips): REJECTED —
  RaycastParams/OverlapParams have a CollisionGroup filter; a group that
  does not collide with "Default" could make attack hitboxes miss Dante's
  body (TD hit detection uses GetPartsInPart/raycasts). Not verifiable here.
- HipHeight knob: NOT added **in S49**. **[S57 SUPERSEDES THIS: the problem
  was not the HipHeight NUMBER but the HRP HEIGHT — its base sat at 1.68
  because the root is 2.0 tall; the fix shortens the root (§27.2).]** The S49
  reasoning was: the proxy's HipHeight (1.7) is within 0.05 of what RigConverter
  gives a normal character (amy 1.75, default 1.75; sonic 1.9), so HipHeight
  alone cannot explain "normal TD characters don't do
  this"; the rig is the difference. If the wobble persists WITHOUT the new
  collision alerts, the next suspect is Root-joint translation in the
  user's walk animation (fix would be a per-frame root translation lock).
- `morphs.server.luau` NOT changed (user is R15; see open item below).
- `dataStorage.luau` NOT shipped: its S46 comment still mentions the
  optional `sprintJump` key (now ignored). Shipping it risks overwriting
  the owner's own unpushed id edits; documented instead.
- Internal `Workspace/characters/Dante/DanteAnimate.client.luau` (S46) NOT
  changed: it still has the old sprintJump logic. The user does not have
  it installed; the external animator stands down if a working internal one
  appears — so installing it would bring the old jump behaviour back
  (told the user in the guide).

### 19.4 DanteAnimator S49 line index (current)

70 header end · 86-97 DEFAULT_IDS · 103 JUMP_MIN_TIME · 106-108 FADE_IN ·
112-115 STATE_KEYS (10 states) · 117-127 FALLBACK_STATE · 129-140
TRACK_PRIORITY · 143-145 DRAWER_ALIASES · 150-189 animationIdFromDrawer ·
231-267 harvestDataStorage (250 requestAsset) · 269-285 harvestDrawers ·
288-297 buildSessionCandidates · 300-320 loadTrack · 322-336 pickTracks ·
344-355 resolveLiveFallback · 357-416 validateTracks · 418-436
reportSummary · 441-450 findProxyCharacter · 452-464 refreshProxyMode ·
466-482 setCurrentState · 486-494 horizontalSpeed · 499-507 isReallyRunning
· 510-513 noteJump · 515-600 computeState · 604-614 refreshCurrentTrack ·
621-637 onProxyStateChanged · 641-658 bindProxyState · 664-718 Heartbeat ·
722-749 stopSession · 751-873 startSession · 878-896 engageRigWatch ·
898-918 watchCharacter · 934-961 dummy watch.

### 19.5 Verification performed (scripts/test_s49.py — 119/119 green)

- REAL syntax check: official Luau compiler 0.680 (`luau-compile --binary`)
  on both edited files → exit 0 (baseline origin/main files also compile).
  `luau-analyze --mode=nonstrict`: only "Unknown type 'AnimationTrack'/'Model'"
  (Roblox types not declared in the sandbox) — no new diagnostics.
- 81 line anchors (both edited files + the untouched Dante files) match.
- Content markers: S49 changes present; no `"sprintJump"` in code lines;
  S42-S47 fix markers still present (RIG_PUPPET_DISABLE, forcePuppetPhysics,
  JUMP_BLOCKED, DanteMorphsBuild, fallback sprint, monitorStartedAt,
  Length==0 validation, dante dummy, DanteAnimState).
- Regression: morphs, DanteDebug.server, RigConverter, dataStorage,
  animationTables, animator/init, DanteInstallCheck, selection/init, the
  internal DanteAnimate and the dummy stub are byte-identical to origin/main.
- NOT verifiable here (needs the live game): the runtime effect of both
  fixes. The guide tells the user exactly what to look for.

### 19.6 S49 delivery (zip — only modified/created files)

- StarterGui/client/DanteAnimator.client.luau (S49)
- StarterGui/client/DanteMovementDebug.client.luau (S49)
- GUIA_INSTALACION_S49.md · EXPLICACION_ANIMACION_DANTE.md (updated to S49
  line numbers + §9 body/physics) · CACHE.md · LEARNING.md

### 19.7 Open items

- **Runtime confirmation from the user**: jump feel (cases 1-4 in the guide)
  and whether the "COLISION ON ... desactivada en cliente [S49]" alert
  appears while walking/on stairs (proof that the engine was colliding the
  body). If the sideways wobble persists without alerts → investigate the
  walk animation's hip motion next.
- **SUSPECTED latent bug (R6 avatars only — untested, NOT changed)**: the
  R6 branch of the HipHeight formula uses `feetOffset - 1.0` (morphs 678-681,
  mirrored in DanteMovementDebug ~562 and DanteDebug.server 145). In R6 the
  default HipHeight is 0 with the legs ON the ground, i.e. HRP centre =
  3 + HipHeight, so the correct value looks like `feetOffset - 3.0` (the
  original v1 that S41 "fixed"). The owner is R15 so it never fired. If an
  R6 player reports Dante floating ~2 studs, this is the first thing to
  test (change the three places together).
- Internal DanteAnimate (S46) diverges from the external animator in jump
  logic (intentional, documented).
- dataStorage comment about the optional `sprintJump` key is stale (harmless).

---

## 20. SESSION 50 (2026-12-29) — REAL MODEL CARD (owner's Studio dump of the rig)

The owner pasted a full inspector dump of `Workspace.characters.dante`.
Until now the rig was invisible to the repo (Studio-only). FACTS (owner
data, not inferred):

- Model "dante" (lowercase), PrimaryPart HumanoidRootPart, 12,498 descendants.
  R15 custom MeshParts + extras: Tail, WingLeft, WingRight, FuelAttach, Face
  (1.4 invisible cube), Hurtbox (3x6x3, CanCollide in the model), Weapon.
- Humanoid: Health/MaxHealth 165, WalkSpeed 30, JumpPower 60, JumpHeight 7.2,
  HipHeight 2.2, AutoRotate true, BreakJointsOnDeath false, DisplayDistanceType
  None, HealthDisplayType DisplayWhenDamaged.
- HumanoidRootPart 1.34 x 0.96 x 0.85, invisible, **Anchored = true** (edit
  mode). → morph block [3] un-anchors every rig part (morphs line 560) and
  block [6] disables the Hurtbox collision (line 639): both already handled.
- Joint names: RootJoint (HRP→LowerTorso), Neck, UpperTorso
  (LowerTorso→UpperTorso), Left/Right Shoulder/Elbow/Wrist, Left/Right
  Hip/Knee (NO ankle joints), plus Tail, WingLeft, WingRight, FuelAttach,
  Weapon (RightHand→Weapon). Animations published from this rig reference
  these names (not Roblox's "Root"/"Waist").
- Sizes: Head 1.54x1.47x1.52 · UpperTorso 1.23x1.31x0.87 · LowerTorso
  1.55x1.08x1.00 · arms upper 1.29 / lower 1.24 / hands 0.71 · legs upper
  0.90x1.49x0.89, lower 1.02x2.34x1.14 · Tail 1.53x2.38x2.33 · wings
  2.04x1.31x0.88 · Weapon part 0.23x3.80x0.23 (axes axe2..axe11,
  HerosbladeGuitar, Blade + fire/trail FX; sounds Swing1/2, uppercut, shriek,
  Hit) · HRP.Leap + HRP.Indicator sounds · footsteps in FeetAttach ·
  UsernameLabel BillboardGui inside Head.
- `Stats` folder inside the rig (PursuitCore system, unused by TD):
  WalkSpeed 16, RunSpeed 30, Sprinting true, DisableHeadRot, StunTime 0,
  DamageSpeed 0, IFrames 0, Carry nil, Variables/WingbeatJump false,
  Variables/WingbeatReady false, Cooldowns/Wingbeat -0.1, Cooldowns/Quick
  Swing -0.1.
- **The rig's `Animate` LocalScript is EMPTY** (2 comment lines from the
  save-instance tool). → the S46/S47 "cajones / Animate_Drawers" id source
  is ALWAYS EMPTY for this rig; dataStorage.animations.dante is the only
  real id source (defaults as last resort). The dump tool's "T-pose cause =
  empty Animate" was already solved by the S47 external animator.
- **AnimSaves → `ServerStorage.RBX_ANIMSAVES.dante`** holds the ORIGINAL
  KeyframeSequences: dante_idle, dante_walk, dante_runwip, dantejump,
  dantefall, dante_DIE, dante_downidle, wingbeatprepare, wingbeatleap,
  wingbeathit, swing1, swing2, 507765644_Climb. The owner already published
  most (the dataStorage ids). NOT yet published: `dante_downidle` → publish
  it and put the id in `downed = { id, id }` (no separate crawl animation
  exists in the rig) → removes the last `MUERTA` warnings.
  wingbeat*/swing* are for Part 2 (abilities), already in the place file.

### 20.1 The "hip not enough" question — new angle **[resolved in S57, §27]**

Leg meshes are 1.49 + 2.34 studs tall while HipHeight is 2.2. That does NOT
prove the feet sink (the boxes may be angled/bent legs); it must be
measured. Shipped a Studio command-bar snippet (EXPLICACION §10, compiled
with luau-compile) that prints the model's HipHeight vs the real one
(HRP centre − lowest leg/foot mesh corner − HRP half height, legs/feet only
so the Tail is ignored). If real > 2.2 → set it on the rig's Humanoid in
Studio; morphs recomputes the proxy from `rigHumanoid.HipHeight` at every
morph (feetOffset = Hip + HRP.Y/2, line 670) — no script change needed.
Note: with HRP.Y = 0.96 the proxy value is 2.2 + 0.48 − 1.0 = 1.68 (the
S41 note said 2.7/1.7 with HRP.Y 1.0; the code uses the live size).

### 20.2 Things to watch (no code change made)

- Face / Weapon sub-parts: block [3] un-anchors ALL rig parts. If any of
  them is only parented (no WeldConstraint/Motor6D path to the root) it will
  fall at runtime. Not reported by the owner → probably welded. If
  something of the axe/face ever "falls off", add a defensive weld in the
  morph for parts with no joint path to the root.
- UsernameLabel BillboardGui in Head = PursuitCore name tag; if a floating
  name shows over Dante, hide/remove it.
- Stats folder inside the rig is inert in TD (TD reads PlayerGui.stats).
- PursuitCore sounds (Leap, Indicator, footsteps) are inert (no code).

### 20.3 S50 delivery (docs only — zip rebuilt with the current docs)

- EXPLICACION_ANIMACION_DANTE.md (§10 model card + measurement command,
  AnimSaves note, "Animate is empty" note) · CACHE.md · LEARNING.md.
  The S49 zip (Dante_S49_Saltos_y_Cuerpo.zip) was rebuilt so its docs are
  the current ones; the two S49 scripts are unchanged.

---

## 21. SESSION 51 (2026-12-29) — S50: ALL JUMPS USE "jump" (video-confirmed)

The owner uploaded a 32 s video (bandicam 2026-12-28 12-42-05) and clarified:
"When Dante is still it plays the normal jump animation, but when running it
plays the fall animation. It only happens in run, not in walk or idle."
So the video shows S49 working AS DESIGNED — and the design was wrong for her.

### 21.1 Interpretation history (why this matters)

Original request (S49 session) was ambiguous: "la animación jump no se
reproduce a veces; hace la de sprint jump en un salto normal y en los spring
debería usar es la animación fall". I read it as "sprint jumps → fall" and
shipped that. Her video + clarification now say: every jump (idle/walk/run)
must show the JUMP animation; "fall" is for real falls. Best reading of the
original text: "spring" = springs/launch pads — those (launched, no Jumping
state) should show fall. Both readings agree on idle/walk; they differed
only on running jumps, which she has now settled.
LESSON: ambiguous movement terms (sprint vs spring) — confirm the mapping
BEFORE shipping a behaviour, or ship the TD-reference behaviour and say so.

### 21.2 The S50 fix — 2 client files (StarterGui > client)

`StarterGui/client/DanteAnimator.client.luau` → BUILD "S50" (948 lines):
- Jumping state → ALWAYS "jump" (computeState 565-573 + event handler
  onProxyStateChanged 607-622). `noteJump(session, "jump")` unconditionally.
- Freefall → "jump" while the jump is younger than JUMP_MIN_TIME (0.3 s),
  else "fall" — springs/ledge drops never register a jump → immediate fall.
- `isReallyRunning` DELETED (its only callers were the two jump sites; the
  run/walk classification in computeState keeps its own inline check).
- Header/comments updated; all [S49] tags → [S50] where behaviour stands.

`StarterGui/client/DanteMovementDebug.client.luau` → SCRIPT_BUILD "S50"
(cosmetic only): zip refs S49 → S50, panel example "S50-ext", final print
describes the new jump rule. Collision fix text keeps its [S49] runtime
label (that alert string is what the user will actually see).

### 21.3 S50 line index (DanteAnimator)

68 header end · 84-95 DEFAULT_IDS · 101 JUMP_MIN_TIME · 104-106 FADE_IN ·
110-113 STATE_KEYS · 115-125 FALLBACK_STATE · 127-138 TRACK_PRIORITY ·
141-143 DRAWER_ALIASES · 148-187 animationIdFromDrawer · 229-265
harvestDataStorage (248 requestAsset) · 267-283 harvestDrawers · 286-295
buildSessionCandidates · 298-318 loadTrack · 320-334 pickTracks · 342-353
resolveLiveFallback · 355-414 validateTracks · 416-434 reportSummary ·
439-448 findProxyCharacter · 450-462 refreshProxyMode · 464-480
setCurrentState · 484-492 horizontalSpeed · 495-498 noteJump · 500-586
computeState (Jumping branch 565-573) · 590-600 refreshCurrentTrack ·
607-622 onProxyStateChanged · 626-643 bindProxyState · 649-704 Heartbeat ·
707-734 stopSession · 736-858 startSession · 863-881 engageRigWatch ·
883-903 watchCharacter · 919-946 dummy watch.

### 21.4 Verification performed (scripts/test_s50.py — 113/113 green)

- Real `luau-compile` on both files (exit 0); line anchors for the whole
  animator + the debug build lines; content markers (BUILD S50, no
  "and \"fall\" or \"jump\"", isReallyRunning 0, noteJump "jump" ×2,
  no sprintJump in code lines, S42-S49 fix markers intact).
- Regression: the 10 untouched Dante files byte-identical to origin/main.
- NOT verifiable here: the in-game result. The guide lists the 5 checks
  (idle/walk/running jump → jump; spring → fall; panel Anim row shows
  jump while airborne from a running jump).

### 21.5 S50 delivery (zip — only modified/created files)

- StarterGui/client/DanteAnimator.client.luau (S50)
- StarterGui/client/DanteMovementDebug.client.luau (S50)
- GUIA_INSTALACION_S50.md (NEW) · EXPLICACION_ANIMACION_DANTE.md (updated
  to the S50 line map + new jump rules) · CACHE.md · LEARNING.md

### 21.6 Video-processing ops note

The local .mp4 could NOT be analyzed by the vision API directly (video_url
returns 400 "图片输入格式/解析错误", even after re-encode). Workaround that
WORKED: ffmpeg contact sheet (fps=2, 5x13 tile, timestamps drawn) → single
image via --image. The sheet reading confirmed the owner's report (deliberate
jump poses on idle/walk takeoffs, limp/fall stretches after running jumps).
ffmpeg is available in the sandbox; /tmp is wiped between sessions.

---

## 22. SESSION 52 (2026-12-29) — S51: STILL OM CAMERA FOR PURSUITCORE CHARACTERS

User report: on OM maps the OM camera follows the character's head ("al menos
los de TD") but with Dante it TREMBLES (up/down repeatedly) — motion-sickening.
Decision from the owner: from now on Dante (and future PursuitCore
characters) gets a STILL camera: no head-following.

### 22.1 Root cause (verified in code)

`Client/Camara de OM.client.luau` (StarterPlayerScripts, 614→653 lines) —
the OM camera's orbit origin:
- line 538: `cameraOrigin = (head and not isUnstableAction) and
  head.Position or (root.Position + Vector3.new(0, 1.8, 0))`
- `getActualHead(char)` (now line 251): the TD morph "head" folder's part
  "head", else the fallback `char.Head` — the avatar's head.
Dante's character has NO "head" folder → the fallback `char.Head` = the
INVISIBLE PROXY's head. The TD game animator (animator/init.luau morphed
handler) plays the DANTE animation ids on the PROXY's Animator, so the proxy
head bobs with every idle/walk/run — the camera inherits that bob = the
up/down jitter. TD characters orbit from their welded cosmetic "head" part
(stable for them) — unchanged by this fix.

### 22.2 The S51 fix — 1 file, pure additions (+39 lines, 0 removed)

`Client/Camara de OM.client.luau` → "v5 · S51":
- `STILL_CAMERA_TAGS = { dante = true }` + `isStillCameraCharacter(char)`
  (line 232/236): true if attribute `PCStillCamera` or any listed tag.
- `getActualHead` (line 251): the still-camera check runs FIRST, WITHOUT the
  per-character cache (the morph swaps tags on the SAME character instance —
  a cached head would serve the previous character's head after a re-morph).
  Still-camera characters return nil → line 538 falls to the fixed origin
  `root.Position + (0, 1.8, 0)` (the existing stable fallback) → the camera
  stays still (moves only with the root).
- Future PursuitCore characters: add their tag to STILL_CAMERA_TAGS or set
  the `PCStillCamera` attribute from their morph — no further edits needed.
- Load-time print `[OM-CAM] Camara de OM v5 (S51) cargada...` (line 653) for
  install verification in F9 (the file previously had no build marker).
- TD characters: byte-for-byte the same behaviour as before (head-follow).

### 22.3 Verification performed (scripts/test_s51.py — 30/30 green)

- Real `luau-compile` on the camera file (exit 0). `luau-analyze
  --mode=nonstrict`: only the PRE-EXISTING LocalShadow warning
  ('abilities', original code) — no new diagnostics.
- Line anchors for every addition + the untouched original head logic
  (cachedHead scan, fallback Head, cameraOrigin line).
- Diff shape: `git diff origin/main -- "Client/Camara de OM.client.luau"`
  = +39 / -0 (pure additions; nothing original removed or altered).
- scripts/test_s50.py still 113/113 (DanteAnimator/DanteMovementDebug
  untouched this session — S50 stands).
- NOT verifiable here: the in-game feel. Guide check: morph Dante on an OM
  map and walk — camera stable; TD character unchanged.

### 22.4 S51 delivery (zip — only modified/created files)

- Client/Camara de OM.client.luau (v5 · S51) — installs into
  StarterPlayer > StarterPlayerScripts (DIFFERENT folder from the Dante
  scripts' StarterGui > client; the guide flags this).
- GUIA_INSTALACION_S51.md (NEW) + CACHE.md + LEARNING.md (docs).
- NOT in the zip (already delivered in S50): DanteAnimator.client.luau,
  DanteMovementDebug.client.luau.

### 22.5 Repo state note

The owner pushed commit `2c3b441` = my S49 delivery scripts + model-card-era
docs (verified: nothing of her own in it). The local working tree still
carries the S50 versions of DanteAnimator/DanteMovementDebug (installed by
her from the S50 zip) — those stay ahead of origin/main until she pushes
them together with S51.

---

## 23. SESSION 53 (2026-12-29) — PART 2 ARCHITECTURE DECISION (no code)

Question from the owner: for Dante's abilities (Part 2), is it better to use
the personalization/loadout system ("el thief que ya esta adaptado, le
coloca su imagen y todo eso") and place them as native abilities, bypassing
the local-file work?

### 23.1 How the personalization system ACTUALLY works (verified lines)

- Panel: `StarterGui/client/CharacterLoadoutGUI.client.luau` ("PERSONALIZAR
  HABILIDADES V5 «VACÍO DORADO»", tecla L). Saves `Loadout_<char>_<slot>` to
  the cloud (SaveGUIConfig remote); mirrors are read at morph time.
- Dispatcher: `StarterGui/client/abilities/init.luau` 447
  `setupAbilitySlot(charName, slotKey, defaultName, keybinds, defaultIcon)`:
  cloud value "Nativa" → create the NATIVE ability (463); anything else →
  button with the equipped spell's icon (SKILL_ICONS_MAP → dataStorage
  abilityIcons, 466-475) and the press routes to
  `_G.CastCustomLoadoutSpell`.
- Fallback: abilities/init.luau ~270-279 — if the character has no native
  module for that ability name, EVERY button press falls to
  CastCustomLoadoutSpell automatically.
- Cast: `SpellThiefGUI.client.luau` 2357 `_G.CastCustomLoadoutSpell` → tag
  checks + local cd check + local effects → `SpellThiefRemote:FireServer(
  "CastStoredSpell", pos, spellName)` → `spellThief.luau` (server):
  P0 gate (exe banned; allowed if "ladrona" OR the player's Loadout_* attrs
  contain exactly that spell — [FIX SALLY/LOADOUT] case 2; sally defaults
  hardcoded case 3) → anti-flood → `thiefAbilities[spellName](player,
  character, hrp, targetPos, extraArg)` (thiefAbilities.luau, 2754 lines).
  Cooldowns via ApplyCustomCooldown + SPELL_COOLDOWN_MAP → cooldowns module.
- SLOT REGISTRATION IS ALWAYS IN THE SHARED LOCAL FILE: even the pure
  "personalized" characters (fiona/maria/whisper/tangle — router
  placeholders, abilityBasics/init.luau 104-127 "sin habilidades nativas")
  have their slot blocks in abilities/init.luau (682-706). The loadout
  system fills slots; it does not create them.

### 23.2 Decision (recommended to the owner, accepted reasoning)

**Native slots + new files — Dante's own skills do NOT enter the thief pool.**
Register Dante's slots the amy/sonic way:
`setupAbilitySlot("dante", "Slot1", "quickSwing", "F", "ButtonR2",
"danteQuickSwing")` etc. This single pattern gives BOTH:
1. Native default ("Nativa" → Dante's own ability) for every player, and
2. the personalization system ON TOP for free — any player can equip pool
   spells into Dante's slots from the L panel and the system auto-places
   their icons (exactly what the owner likes about "el sistema").
- Ability logic in NEW files: `StarterGui/client/abilities/abilityBasics/
  dante/{init,quickSwing,wingbeat}.luau` + `Server/game/abilities/dante.
  luau` (+ ~2 entries in the server `abilityHandlers` table,
  Server/game/abilities/init.luau 21-34/36+) + dante icons in dataStorage
  (abilityIcons — the owner already replaces dataStorage routinely).
  Blueprints proven in git history (`git show cd2a5d9^:...` per §9/§12.6).

Why NOT put wingbeat/quickSwing in the thief pool:
- MORE shared-file surgery, not less: thiefAbilities.luau (2754 lines,
  server) + spellThief.luau maps (SPELL_COOLDOWN_MAP/SPELL_ICONS/
  phase tables) + SpellThiefGUI (2549 lines, client effects) +
  CharacterLoadoutGUI (1198 lines, dante slot config) — vs. 2 small blocks
  + 2 handler lines for the native path.
- The shared local slot block is UNAVOIDABLE in both designs (fiona et al.
  prove it) — the premise "pasar por alto el local" does not hold.
- Balance: pool spells are equippable by EVERY survivor; Dante's kit would
  leak to all characters.
- Rig-specific: Wingbeat (wings via Motor6D + flight velocity + wingbeat*
  animations from RBX_ANIMSAVES; DoomWings needs tag "flying") and Quick
  Swing (axe + swing1/swing2 + hit sounds) do not fit the generic proxy-
  level pool functions without special-casing inside shared files.
- Blast radius: an error inside thiefAbilities/spellThief breaks custom
  abilities for EVERYONE; an error in dante.luau breaks only Dante.

### 23.3 Part 2 recipe (for Dante AND future PursuitCore characters)

1. Server: NEW `Server/game/abilities/<char>.luau` (validated, cooldowns
   via the cooldowns module) + 2 lines in abilityHandlers.
2. Client: NEW `abilityBasics/<char>/` module with per-ability children
   (press router requires `abilityBasics[<char>][<abilityName>]`).
3. Shared minimal edits: Dante block in abilities/init.luau slot section
   (~4 lines, fiona-style), router entry in abilityBasics/init.luau (~3
   lines), dataStorage abilityIcons + abilityAnimations entries.
4. Rig-specific: wing flight via tag "flying" (DoomWings engine animates
   wings — Client/LocalScript.client.luau); wingbeat*/swing* sequences are
   already in Studio's RBX_ANIMSAVES.dante (owner must publish them and put
   the ids in dataStorage.animations.dante when we get there).
5. Icons: dante's own in dataStorage.abilityIcons (equipped pool spells
   already have icons).

Delivery pattern stays: zip with only modified/created files + docs; user
installs into the known folders (StarterGui > client for the abilityBasics
module, ServerScriptService > game > abilities for the server module).
---

## 24. SESSION 54 (2026-12-29) — S54: DANTE PART 2 — SKILLS + VALID HITBOX

Owner request (one message, `nucleo.rar` attached, golden rules
reconfirmed): Dante's info is almost complete → include his 2 skills and make
them work "tal cual como es en el juego de origen" (just translate the use
to TD), and validate the PursuitCore `Hurtbox` so TD's own damage system
accepts it as one of its hitboxes. Architecture per §23 (native slots + new
files). Repo: `git fetch` → `origin/main` = `6d45371` = HEAD (no upstream
changes while working).

### 24.1 Root causes found (why Dante could neither hit nor be hit)

- **TD hit detection is NAME-based**: ~25 sites (client
  `abilities/shortcuts.luau` `setHitbox`/`checkForTargetsInTheWay`, server
  `others.luau`, spindash, charge, homing, map mechanisms, decoyAI...) look
  for parts named `collision` or `blockHitbox` whose `Parent.Parent` is the
  character. PursuitCore detects on a part named `Hurtbox`
  (`Client/LocalHitboxHandler`: GetPartsInPart + Name == "Hurtbox" +
  Humanoid parent + Stats.IFrames). Dante's proxy carried NO `collision`
  part → every EXE hit passed through him.
- No ability code existed for him (§9, §12.6).
- A NEW framework hang for Dante (details in 24.9): the client ability
  builder waited forever for parts that PursuitCore rigs do not have.

### 24.2 Source moveset as ported (verified in the dump this session)

`StarterGui/CharacterMovesets/Users/Dante/Quick Swing.luau` + `Wingbeat/init.luau`
- **Quick Swing (E)**: only while `WingbeatReady == false`; IFrames 0.8 +
  cd 22 at press; 0.1 s later sound Swing<n> + UpperFire/UpperTrail 0.2 s,
  box 4x5x6 @(0,0,-2) for 15 frames; on hit: Hit sound, stun 1 - 0.1*(stacks-1)
  → 2 if ≤1 Users, cd 22 (÷2 if the victim is a Zombie), knockback 25 away
  from Dante's HRP. The dump TOGGLES the swing counter BEFORE playing → the
  FIRST press is Swing2, then it alternates (the port keeps this).
- **`WingbeatReady` semantics (re-verified — do NOT read it as "wingbeat in
  progress")**: false at spawn; TRUE at the Q press (server); FALSE again
  when the client's Jump/Cancel message arrives (and at flight end). So it
  blocks Quick Swing ONLY while the aim is open. During the flight the engine
  pins Quick Swing's cd to ≥4 every loop → no Quick Swing mid-flight either.
  Port: server `wingbeatState[player]` (aim phase) + the same cd pin = equivalent.
- **Wingbeat (Q)**: cd 30 + Indicator sound + magenta Highlight (0.5 s) +
  Sprinting/CanSprintToggle off at press; AIM up to 666 frames (0.004166 s
  each) rotating the proxy to the camera centre (looking down →
  Direction.Y = 0.2), JumpPower 0, WingbeatPrepare anim, ClickPrompt;
  confirm = MouseButton1 / R2 / mobile tap after a 0.5 s grace; ends on
  health drop or StunTime > 0 → `MightAswellJump:FireServer(false,"Cancel")`
  (cd 10). Confirmed: WingbeatLeap anim (stopped at 5 s), BodyVelocity =
  Direction*80 + (0,20,0), MaxForce 50000, AutoRotate off, `FireServer(true)`,
  **`task.wait(0.1)`** (the body rises ~2 studs with the +20 intact), THEN the
  flight loop (0.05 s): velocity Y -= 15; ends when the ground ray
  (-(1+HipHeight), excludes characters) hits or FloorMaterial ≠ Air for 15
  frames (sticky flag, exactly as in the dump); 0.5 s grace after a hit;
  box 7.5x7x7.5 @(0,-0.5,0) from 0.2 s; landing → AutoRotate on, destroy BV,
  `FireServer(false)`.
- **Server side (dump)**: on Jump → cd 30, Leap sound, wait 0.2 s, loop:
  IFrames = 0.5, Quick Swing cd ≥ 4, hitbox; on hit: `MightAswellJump:
  FireClient(ATTACKER, victimModel)` (NOT to the victim), UpperFire/Trail
  0.1 s, Hit + shriek sounds, stun 1.5 (3 solo) with origin =
  HRP.Position + HRP.Velocity, cd 20 (÷2 vs Zombies); after the flight:
  Quick Swing cd → 0 if a hit landed, sprint flags back, WingbeatReady false.
- **`DamageModule.Stun(victim, d, 25, origin, attacker)`** = victim faces the
  origin, LinearVelocity `LookVector*-25`, MaxAxesForce (150000,0,150000),
  tween to 0 in 1 s. TD's engine (`stunning.ApplyStun`) pivots the victim
  toward the SOURCE and applies `knockbackInfo` — same 25 and direction, but
  the victim flies facing forward instead of backwards (cosmetic, engine-owned).

### 24.3 NEW files (4)

| file | type | lines | role |
|---|---|---|---|
| `Server/game/abilities/dante.luau` | [m] | 523 | server: cooldowns, validation of client hits (box + `"weapon"` source), stuns via `stunning.ApplyStun`, iframes, flight watchdog, server→client messages |
| `StarterGui/client/abilities/abilityBasics/dante/init.luau` | [m] | 82 | `setDanteVariables(hud, displayPlayers, character, stats, humanoid, hrp, _, shortcuts, _, collectionService)`: buttons, `cooldownPairs`, `shared.wingbeatActive`, `require(script.quickSwing)` / `require(script.wingbeat)`, `setAbilityCooldowns(..., script, nil)` — children resolve from the module's OWN `script` (FIX 1, 24.9-7); position 10 is ignored |
| `.../dante/quickSwing.luau` | [m] | 186 | E press → `danteQuickSwing`(n) + 15-frame box scan → `danteQuickSwingHit`(target[, "weapon"]); the rig's WEAPON also scans (ARMA-HITBOX); `cancelQuickSwing` |
| `.../dante/wingbeat.luau` | [m] | 411 | Q press → aim loop → `danteWingbeatJump` → BodyVelocity flight + box reports → `danteWingbeatLand`; listens `danteWingbeatHit`/`danteWingbeatEnd`; `cancelWingbeat`, `getPhase` |

### 24.4 Shared files modified (minimal edits; 9 tracked files, +395/−29)

- `Server/game/abilities/init.luau`: 37-39 `danteOk, danteModule = pcall(require
  script.dante)`; 579-598 six `abilityHandlers` entries (`danteQuickSwing`,
  `danteQuickSwingHit`, `danteWingbeatStart`, `danteWingbeatJump`,
  `danteWingbeatHit`, `danteWingbeatLand`), each `if danteOk and danteModule
  then danteModule.<fn>(player, ...)` — a failure in the new module can never
  take the dispatcher down.
- `StarterGui/client/abilities/init.luau`: 25-45 parts table — `if dante …`
  branch with `arm1/arm2/head/torso = nil` and only `leg1/leg2` (the four
  `WaitForChild` hung FOREVER on PursuitCore rigs); other characters keep the
  original table under `else` (only re-indented). 548-551
  `COOLDOWN_TO_ABILITY` += `danteQuickSwingCooldown = "quickSwing"`,
  `danteWingbeatCooldown = "wingbeat"`. 740-745 slots
  `setupAbilitySlot("dante","Slot1","quickSwing","E","ButtonX","danteQuickSwing")`
  / `("dante","Slot2","wingbeat","Q","ButtonB","danteWingbeat")` (keys of the
  original; the L panel can personalise on top, §23).
- `StarterGui/client/abilities/abilityBasics/init.luau`: 39-47 router branch
  `if v4 == "dante"` → `shortcuts.setShortcuts(..., nil torso, ...)` (its 6th
  and 12th params are `_`, torso unused) + `require(script.dante).
  setDanteVariables(v25, v1, v6, v2, v7, v8, v24, v10, shortcuts, script.dante,
  v20)` then `return` — BEFORE `v9.torso:WaitForChild("torso")` (nil → error
  on Dante). Position 10 is now `script.dante` (the module ignores it and uses
  its own `script`; FIX 1). Arguments verified against the real chain
  `init.client.luau → setAbilities(v1..v42) → setAbilityBasics(...)`:
  HUD / displayPlayers / character / stats / Humanoid / HRP / abilities remote /
  dataStorage / shortcuts / script / CollectionService.
- `Server/game/morphs.server.luau` (8-space file): 37
  `workspace:SetAttribute("DanteMorphsBuild","S54")`; 243-281
  `validatePursuitCoreHurtbox` (see 24.8); 711-717 call site after the
  Hurtbox weld + `currentCharacter:SetAttribute("DanteHitbox", "collision" |
  "sin-hitbox")` + `[MORPHS][DANTE] [S54] …` print/warn; 779 attach log text.
- `Server/game/misc/DanteDebug.server.luau`: `SCRIPT_BUILD = "S54"`, tolerant
  cross-check (`morphsNum == nil or < 45` → alert; S45+ accepted), banner text.
- `StarterGui/client/DanteAnimator.client.luau` (S50 → S54, 1243 lines): see 24.7.
- `StarterGui/client/healthbars/shortcuts.luau`: `dante = {"danteQuickSwing",
  "danteWingbeat", nil, UDim2.new(-0.03,0,0,0)}` (67).
- `StarterGui/client/CharacterLoadoutGUI.client.luau`: 360
  `ALLOWED_SKILLS_PER_CHARACTER.dante = {"punch","block","speedBoost"}` (owner
  may change), 386 `NATIVE_SKILLS_MAP.dante = {"quickSwing","wingbeat"}`,
  529-533 `CHARACTER_SLOTS_CONFIG.dante` ("Golpe Rapido [E]" Slot1, "Golpe de
  Alas [Q]" Slot2).
- `StarterGui/client/dataStorage.luau`: 15 `DANTE_DATASTORAGE_VERSION =
  "S41-v4 (S54)"`; 899-900 `abilityIcons.danteQuickSwing = 93128054651045`,
  `danteWingbeat = 13456497554` (the ORIGINAL PursuitCore icons — may be
  private: replace if they do not render); 1448-1452 `animations.dante` +=
  `swing1, swing2, wingbeatPrepare, wingbeatLeap, wingbeatHit = { 0 }` (0 =
  unpublished → the sibling animation plays, never T-pose); 1646 report of
  pending keys.

### 24.5 Translation dictionary PursuitCore → TD (final)

| PursuitCore | TD (this port) |
|---|---|
| `Stats.IFrames.Value = X` | tags `iframes` + `invincibility` on the character, ownership-tracked (`iframeWindows[model]`) so a pre-existing hitReg window is respected; refreshed 0.5 s each 0.1 s in flight |
| `Stats.Cooldowns["Quick Swing"] / .Wingbeat` | cooldowns module values `danteQuickSwingCooldown` / `danteWingbeatCooldown` (10 Hz tick of the TD) |
| `Stats.Variables.WingbeatReady` | `wingbeatState[player].phase == "aim"` (server) / `shared.wingbeatActive` (client) |
| `DamageModule.Stun` | `stunning.ApplyStun(player or model, dur, character, {vector, duration, power}, "DanteStun")` |
| damage key | `stunning.DAMAGE_VALUES.DanteStun = 0` registered by the module (dante.luau 119): the PursuitCore stun deals no damage; without it the DECOY branch of ApplyStun uses `floor(duration)` (1–3 HP) — the player branch already gives 0 |
| `Humanoid.JumpPower = 0 / 60` | `stats.canJump` false/true on the CLIENT (default.luau disables the Jumping state) |
| `Stats.Sprinting` / `CanSprintToggle` | `stats.canRun` (+ `isRunning=false`) on the client AND `gui.changePlayerStats(player,{canRun=…})` on the server |
| `workspace.Players.Zombies` | decoy/minion of the EXE team (`isSupportUnit`): cd ÷2 |
| `#Teams.Users:GetPlayers() <= 1` | `soloSurvivor()`: ≤1 character tagged `alive` (EXEs are never tagged `alive`, morphs 1189) |
| `hitboxmodule.createHitbox` / `LocalHitboxHandler` | client box scan (`Workspace:GetPartBoundsInBox`, OverlapParams excludes self) on parts `collision`/`blockHitbox` whose `Parent.Parent` is an `exe`/`decoy` model without iframes/stun; server validates range/cone/window |
| `script.MightAswellJump` (own remote) | the shared `remotes.abilities` (see 24.6) |
| `animmodule.LoadAnimation(Character.Humanoid, script.SwingN)` | rig attributes read by DanteAnimator (24.7) |
| `statusmodule.AddStatusEffectIndicator` | ability button attribute `active` while the move lasts |
| `AwardPointsAndXP` | nothing (TD has no points for this) |

### 24.6 Message schema (remote `abilities`; dispatcher passes `(player, third, fourth)`)

CLIENT → SERVER (first arg = action):
- `danteQuickSwing(swingNumber)` → `dante.quickSwing(player, n)` — iframes 0.8 + cd 22; opens a 0.5 s hit window.
- `danteQuickSwingHit(targetModel)` → `dante.quickSwingHit` — window, range 15 (HRP→HRP), cone dot ≥ −0.35; stun 2 (solo) / 1; cd ÷2 vs support unit.
- `danteWingbeatStart()` → `dante.wingbeatStart` — state "aim", Indicator, highlight, cd 30, canRun false, watchdog (3.5 s → cancel, cd 10, `danteWingbeatEnd "cancel"`).
- `danteWingbeatJump(confirmed, reason)` → `dante.wingbeatJump` — `(false,"Cancel")` → cd 10; `(true)` → phase "jump", cd 30, tag `flying`, Leap, loop (iframes, cd pin ≥4, watchdog 5 s → `danteWingbeatEnd "flight-limit"`, stun/death → `"interrupted"`).
- `danteWingbeatHit(targetModel)` → `dante.wingbeatHit` — range 20; stun 3 (solo) / 1.5; cd 20 (10 vs support); `FireClient(player,"danteWingbeatHit",victimPos)`; closes the flight (`hitDone` → Quick Swing cd 0).
- `danteWingbeatLand()` → `dante.wingbeatLand` — closes the flight ("land").
SERVER → CLIENT (only to the attacker; other abilities' listeners filter by their own action names, verified: no collision):
- `danteWingbeatHit(victimPos)` → bounce (velocity*(0.5,0,0.5)+(0,100,0)), face the victim, WingbeatHit anim if airborne. [S58: the client now bounces AT ONCE when its box touches a victim; this echo only bounces if it had not; new `danteWingbeatMiss` when the server rejects — §28.7]
- `danteWingbeatEnd(how)` → the client drops the session (nothing sent back).

### 24.7 Animation ownership (single animator: DanteAnimator, S54)

Ability modules never touch tracks. They write rig attributes:
- `rig.DanteAnimOverride = "wingbeatPrepare" | "wingbeatLeap" | "wingbeatHit"` (full body; nil = release). Death/downed/stun/grab still win over it.
- `rig.DanteAnimOverlay = "swing1" | "swing2"` (one-shot layer, priority Action4; the animator resets the attribute to nil to re-arm).
- Ids: `dataStorage.animations.dante` with the SAME key names (dataStorage.luau 1448-1452). No live id → live sibling: wingbeatLeap → `jump`, the others → `idle` (never T-pose). [FIX 4] a state whose track is dead (Length 0: still downloading or truly dead id) resolves its sibling DYNAMICALLY at every ask (`resolveAbilityState`); when the asset finishes loading, the NEXT ask uses the own track (the original loads its ability animations exactly at use time; a permanent borrow is the port's own bug). A borrow diagnostic warns once per state per session naming the state + fallback.
- Animator rules (after FIX 2 + FIX 4 + FIX 6): ability tracks get their
  priority ONLY when they are EXCLUSIVE to their state
  (`session.exclusive[state]`, computed by `refreshAbilityTracks` after every
  `pickTracks`/`validateTracks`); a shared track is never touched, never
  overlaid. `track.Looped = true` IS written on exclusive SUSTAINED tracks
  (`ABILITY_SUSTAINED`: prepare, leap, hit — her assets are 1-frame looped
  POSES whose loop flag can be lost at publish; the engine-side loop holds the
  pose no matter what). NEVER on a shared track (a normal jump must stay
  one-shot) and never on the one-shot swing layers. Downed/dead/stunned/
  grabbed still outrank any held pose (setCurrentState exemption list). S50
  never touched `Looped` for normal states — unchanged.
- Animator line index: 88 BUILD "S54"; 125 `ABILITY_STATES`; 134
  `ABILITY_SUSTAINED` (prepare, leap, hit — heartbeat re-play net); 348
  `ABILITY_STATE_SET`; 356 `applyTrackSettings` (priority, NORMAL states only);
  375 `refreshAbilityTracks` (priority only, NEVER Looped); 416 `pickTracks`;
  452 `validateTracks` (ability states are NOT sibling-borrowed here — FIX 4);
  587 `setCurrentState` (override guard + overlay cut on
  die/downed/crawl/stunned/grabbed); 854 heartbeat re-plays sustained override
  tracks; 867 `resolveAbilityState` (dynamic own-track/sibling resolution);
  884 `playOverlay` (exclusive tracks only); 913 `onOverrideAttribute` (934
  borrow diagnostic, once per state per session); 1024 session field
  `exclusive`; 1108/1114 attribute listeners (cleaned in `stopSession` via
  `attrConns`).

### 24.8 Hurtbox → TD hitbox (`validatePursuitCoreHurtbox`, morphs 243-281)

- Finds `DanteRig.Hurtbox` (or, on a second pass, the `collision` with
  attribute `PursuitCoreName == "Hurtbox"` — idempotent). Defensive
  `WeldConstraint "HurtboxWeld"` (rigRoot ↔ hurtbox) if nothing (Weld/
  WeldConstraint/Motor6D) already holds it (morph block [3] un-anchors rig
  parts). Then: `Name = "collision"`, attribute `PursuitCoreName = "Hurtbox"`,
  Transparency 1, CanCollide false, CanQuery true, CanTouch false, Massless,
  Anchored false. Returns the part (or nil → warn + attribute `sin-hitbox`).
- Result: `Hurtbox.Parent.Parent` = the character and its name matches the
  TD convention → M1 of EXEs, abilities, map mechanisms, AND Dante's own
  client scans treat it as a valid hitbox. Dante's own scans skip it as self.
- Reusable for the next PursuitCore character (same rig convention).

### 24.9 Issues found & fixed during verification (the bench paid off)

1. **Client framework hang on Dante**: `abilities/init.luau` parts table did
   `v3:WaitForChild("arm1"/"arm2"/"head"/"torso")` → never returned for a
   PursuitCore rig → `createAbility` was never defined; the router then
   crashed on `v9.torso:WaitForChild`. Fixed with the dante branch in both
   files (24.4) WITHOUT creating compat parts (no side effects on "head"/
   "torso" consumers).
2. **Validator not idempotent**: a second call found no `Hurtbox` (it had
   renamed it) → returns nil. Fixed (24.8).
3. **Swing layer over death**: the one-shot `swing` layer kept playing over
   the die/downed/stunned animation if Dante died mid-swing → `setCurrentState`
   now cuts the layer on those states.
4. **Decoy damage**: unregistered key → `floor(duration)` damage on decoys
   (engine fallback) → `DAMAGE_VALUES.DanteStun = 0` (24.5).
5. Comment inaccuracies fixed (FireClient goes to the attacker; DoomWings
   does NOT animate Dante — §5.5, §9 flight note, §12.6 corrected).
6. Unused locals/constants removed; `luau-analyze` clean apart from Roblox
   type noise (no Roblox definitions in the CLI).
7. **DEAD WIRING SHIPPED IN THE FIRST S54 ZIP (found by the owner's Output
   screenshot: `[Abilities] Nativa sin cablear: quickSwing / wingbeat` on every
   press and nothing answered)**. Cause: `dante/init.luau` resolved its
   children from its 10th argument, but the router passes ITS OWN `script`
   there (`abilityBasics`, which has no `quickSwing`/`wingbeat` children) →
   `require(nil)` raised at morph time (red "Unable to cast value to
   Object") → `setQuickSwing`/`setWingbeat` never ran → the activation
   functions were never registered → the dispatcher's diagnostic
   (`abilities/init.luau` 297-307: `require(module)[ability]` is not a
   function) fired on every key press. Why the bench missed it: groups A–F
   executed the LEAF modules with hand-written arguments and group G only
   checked strings — the WIRING module was never executed with the real router
   contract. Fix: `require(script.quickSwing)`, `require(script.wingbeat)` and
   `setAbilityCooldowns(..., script, nil)` — the module's OWN `script`, the
   convention every other character uses (knuckles: `require(script.punch)`);
   the router now passes `script.dante` in position 10 (ignored, explicit).
   New group H executes the REAL router + REAL shortcuts (`setShortcuts`,
   `setAbilityCooldowns`) + REAL dante/init + REAL leaves, the dispatcher's
   press path, the framework cancel on stun/disable and the cooldown icon
   flow; it also proves the fix works with the OLD router argument.
8. **POSE T ONCE THE IDLE CYCLE ENDED (owner's second report).** Cause: S54
   had added three `Looped` writes to DanteAnimator (S50 had none). When an
   ability state has no live id (unpublished, still loading at tick 25/60, or
   dead) `validateTracks` lends a live sibling (`swing1 → idle`,
   `wingbeatPrepare → idle`, `wingbeatLeap → jump`); the override release and
   the swing overlay then set `Looped = false` on whatever track was sounding
   — the IDLE track → the idle played once and the body stayed in T-pose
   forever. Fix (24.7 rules): `refreshAbilityTracks` = exclusivity gate; only
   exclusive ability tracks are configured; shared ones are never touched or
   overlaid; loop flags are never reset. Regressions: bench F16–F18 (fail on
   the old animator).
9. **WINGBEAT DIED IN ~0.07 s (owner: "acaba muy rápido").** Cause: the dump
   waits `task.wait(0.1)` between `MightAswellJump:FireServer(true)` and the
   flight loop; the port started the loop at once → the first `-15` cut
   (20 → 5) happened while still on the ground → the body never rose → the
   ground ray / FloorMaterial ended the flight in its first iterations. With
   the hold the body rises ~2 studs in 0.1 s (apex ~2.3) and stays airborne
   ~0.27 s (~22 studs) from flat ground — the original physics (longer from a
   height; +100 bounce and 0.5 s grace after a hit). Fix: `LAUNCH_HOLD = 0.1`
   (wingbeat.luau 53/279, session re-checked after it) and `hitScanStart`
   measured from the jump message (original server 0.2 s). Why the bench
   missed it: the mock workspace had NO ground (`Raycast` → nil), so the
   flight never "landed"; D1 now integrates the logged velocities and
   asserts apex/air time. Server side was already right: while the flight is
   open the iframes loop + Quick Swing pin run until Land/Hit (the dump's
   `WingbeatJump == true` until ground or hit).
10. **Owner's upstream commit `28c8a9a`** = the FIRST zip verbatim + her
    published animation ids (byte-compared file by file before integrating
    with `git reset --mixed origin/main`; her `dataStorage.luau` kept). The
    movement anticheat was checked for the flight: limits 160 horizontal /
    150 ascent / 100 studs per sample — Wingbeat (80 / +20 / +100) never trips
    it, even before the `flying` tag replicates.
11. **THE 3 WINGBEAT ANIMATION STATES SHOWED WRONG (owner's third report:
    "wingbeatPrepare no se reproduce", "no hace la animacion wingbeatHit ni
    se mantiene hasta tocar el suelo"; leap was fine).** Two independent
    defects, both verified against the dump's
    `CharacterMovesets/Users/Dante/Wingbeat/init.luau` + `GameModules/AnimHandler`:
    (a) `AnimationTrack.Length` is ASYNC (0 until the content downloads);
    `validateTracks` ran at ticks 25/60 (2.5 s / 6 s after morph) and lent the
    ability states a sibling — PERMANENTLY, even after the own track went live
    — so prepare/hit rendered as idle while swing1/swing2/leap had loaded in
    time. The original never has this problem: it loads each ability
    animation exactly AT USE TIME (v3 at aim start, v2/v4 at launch). Fix:
    ability states are never sibling-borrowed by validateTracks;
    `resolveAbilityState` re-resolves on EVERY ask (own track first, sibling
    only if still dead) + a once-per-session diagnostic naming the state.
    (b) `refreshAbilityTracks` forced `Looped = (ABILITY_LOOPED[state] ==
    true)` — for wingbeatHit that is `false`, so the hit track played ONE pass
    and froze, while the original relies on the ASSET's own loop (AnimHandler
    only calls LoadAnimation; the hit asset loops, and the original's
    `v4:Stop()` sits in the ground-ray branch — that IS "se mantiene hasta
    tocar el suelo"). Fix: Looped is never written on ability tracks;
    `ABILITY_SUSTAINED` (prepare/leap/hit) feeds only the heartbeat re-play
    "se mantiene hasta tocar el suelo"). Fix: Looped is never written on ability
    tracks; `ABILITY_SUSTAINED` (prepare/leap/hit) feeds only the heartbeat re-play
    net for non-looped assets. Regressions F19/F20 (fail on ccfd53e).
12. **ARMA-HITBOX (owner's 4th request): "la hitbox del quick ahora tomara
    de hitbox su arma tambien".** The original's Quick Swing hitbox is the
    client-side 4x5x6 box (LocalHitboxHandler scans `Hurtbox` parts); the
    weapon is NOT part of it in PursuitCore — this is an owner-requested
    extension, so BOTH hitboxes run: the box scan (unchanged, faithful) and,
    every frame of the same 15-frame window, a scan of every BasePart of
    `DanteRig.Weapon` (cap 24 parts) via `workspace:GetPartsInPart` (the TD's
    own convention — thiefAbilities/blaze use it). The axe is Motor6D-driven,
    so it connects WHERE THE AXE PASSES mid-swing; the weapon itself is
    excluded by the character filter. Weapon reports carry a third remote
    argument `"weapon"`; the server (`quickSwingHit(player, target, source)`)
    exempts them from the BODY cone (the arc sweeps past 110°; the geometry
    overlap IS the validation) but keeps the HRP-to-HRP RANGE bound as the
    anticheat limit. Regressions A5 + C9 (4 failures on b5bb63d).
13. **1-FRAME POSES DID NOT HOLD (owner's 5th report, anticipated by her rig
    card: "wingbeatprepare dura 1 frame y esta en loop", "el Hit tambien dura
    1frame").** Her prepare/hit assets are 1-keyframe looped POSES. Two
    consequences my animator got wrong: (a) a 1-keyframe animation has
    `AnimationTrack.Length == 0`, and my `stateHasLiveTrack` demanded
    `Length > 0` → `resolveAbilityState` lent those states the idle sibling →
    prepare showed as IDLE during the (grounded) aim ("no hace esa animacion
    cuando esta en el suelo"); (b) if the pose track did resolve, its loop
    flag — which the ORIGINAL relies on the ASSET carrying — can be lost when
    publishing the KeyframeSequence, so the 1-frame track played once and
    faded ("dura 1 frame"), with my heartbeat re-play at 0.1 s far too slow
    to hold a 0.03 s pose. Fix: `resolveAbilityState` returns the OWN track
    whenever it exists (even Length 0; sibling only with NO own track) and
    `refreshAbilityTracks` forces `Looped = true` on EXCLUSIVE sustained
    tracks (never shared, never the swing layers). reportSummary's `MUERTA`
    tag became `LEN0` (a Length-0 track is a pose or unloaded content — not
    necessarily dead). Regressions F7/F9/F13/F18/F19/F20/F21 (16 failures on
    b5bb63d; the downed/death priority cut F21 was already right).

### 24.10 Verification performed (rule 6)

- **Behaviour bench on the REAL sources** (`scripts/run_s54_tests.py` in the
  session workspace; bundles harness `scripts/tests/s54_harness.luau` + the
  repo files + `scripts/tests/s54_tests.luau` because the Luau CLI has no
  `io`): **401 checks, 0 failed, 0 runtime errors** (321 before FIX 1 + group H
  = 30 + FIX 2/3 regressions = 18 + FIX 4 regressions = 17 + FIX 5 weapon
  regressions = 8 + FIX 6 pose regressions = 7). Groups: H REAL
  wiring (see 24.9-7), A server Quick
  Swing (cooldowns, gates, hit validation, solo/support, iframes ownership),
  B server Wingbeat (start/cancel/flight/hit/land/interrupt/aim watchdog/
  flight limit/leave), C client quickSwing (scan box 4x5x6 @(0,0,−2), 15
  frames, alternation, gates, cancel, self-hit guard), D client wingbeat
  (aim grace 0.5 s, confirm mouse/R2/touch, launch (80,20,0)→ direction,
  decay 15 per loop, reports + repeat 0.3 s, bounce, landing by floor/ by
  ray, framework cancel, server end, 666-frame timeout), E Hurtbox validator
  (rename, weld, flags, idempotent, no-duplicate weld, nil cases), F
  DanteAnimator (override/siblings/looped re-play/death priority/overlay/
  dead ids/no dataStorage), G static integration markers, H real wiring.
  Harness additions for H: children indexed by name (`inst.ChildName`),
  `ChildAdded`/`ChildRemoved`/`AttributeChanged` signals, engine defaults of
  the Value classes (a NumberValue is 0 before parenting), `UDim2`, more
  `Enum` groups; modules get `script` through `H.loadModule(path, { script =
  <ModuleScript mock> })` and `require` returns the child's `stubValue`.
- **The bench is PROVEN against the previous code** (`S54_REPO=<tree>
  python3 scripts/run_s54_tests.py`): on `origin/main` (28c8a9a) it crashes in
  group H at the dead wiring (`require(nil)`, like the game); with the FIX 1
  wiring but the old wingbeat/animator, 8 checks fail at the exact sites
  (D1 "first cut at +0.000 s / body clears 0.00 studs", F16–F18 "the idle track
  KEEPS its loop"). On her ccfd53e (= my v3) the 9 FIX 4 regressions failed at
  the exact sites; on her CURRENT b5bb63d (= my v4, installed and played: the
  animation states worked) the 4 FIX 5 weapon regressions fail at the exact
  the exact sites: A5 the weapon-reported hit behind Dante rejected by the body cone,
  C9×3 the weapon never scanned / never reported / no "weapon" marker. On
  b5bb63d + the FIX 6 animator regressions: 16 failures at the exact sites of
  her 5th report (F7/F9/F18/F20 "held in loop", F13/F19/F21 "resolves as
  ITSELF on the ground"). D1, F16–F17 and the priority cuts all PASS there
  (every earlier fix is intact in her tree).
- Mocks mirror the real TD APIs that were read this session: `cooldowns`
  (10 Hz, existing → value update), `stunning.ApplyStun(target, dur, source,
  kb, key)` → `true` / `false[, "iframe"]`, `gui.changePlayerStats(player,
  tbl)`, `shortcuts.checkForCooldowns/secureLocalCooldowns` (local guard
  self-destructs after 1 s).
- `luau-compile` (official Luau 0.680) on the 13 shipped .luau files: OK.
  `git diff -w`: only the intentionally re-indented `else` branch of the
  parts table. Tabs preserved on tab-indented decompiled files.
- `git fetch`: `origin/main` unchanged (`6d45371`).

### 24.11 Studio TODOs for the owner / open items

1. ~~Publish the 5 animations~~ DONE by the owner (upstream `28c8a9a`,
   `dataStorage.animations.dante`: swing1 125614243837947, swing2
   102831718121320, wingbeatPrepare 82676677816660, wingbeatLeap 73677989351581,
   wingbeatHit 83182412049801). That file is HERS now: never ship it again.
   If an id does not load (or loads slowly), the animator uses a live sibling
   for that ask and warns ONCE in Output naming the state ("La animacion de
   'wingbeatHit' todavia no esta disponible…") — from the next ask it uses the
   own track once its content arrives (never T-pose since FIX 2; never a
   permanent borrow since FIX 4).
2. Icons `93128054651045` / `13456497554` are PursuitCore's own: if they do
   not render (private assets) upload your own and change them.
3. `ALLOWED_SKILLS_PER_CHARACTER.dante = {"punch","block","speedBoost"}` is a
   default I chose — edit in CharacterLoadoutGUI.
4. Not verifiable in the sandbox (needs a live server): replication timing of
   cooldown NumberValues to the client icons, actual hit feel vs moving EXEs,
   BodyVelocity flight vs the TD movement scripts, sounds of the rig
   (Swing1/Swing2/Hit/shriek/Indicator/Leap must exist in the rig — they do
   in the Studio dump card §20).
5. If the Output shows `[Abilities] Nativa sin cablear: quickSwing|wingbeat`
   on every press, the OLD `abilityBasics/dante/init` is installed (FIX 1):
   re-paste `dante/init.luau` and `abilityBasics/init.luau`.
6. Console lines to expect: `[DANTE-ABILITIES-SV] S54 …` (server),
   `[DANTE-ABILITIES] … S54` (client), `[MORPHS][DANTE] [S54] Hurtbox …
   validada …` (server, each morph), `[DANTE-ANIMATOR] S54 externo activo`.

### 24.12 Line index (S54)

- `Server/game/abilities/dante.luau` (523 lines): 119 damage key; 129
  `getDanteCharacter`; 142 `isFrozen`; 148 `isSupportUnit`; 153 `soloSurvivor`;
  173 `getTargetInfo`; 186 `playRigSound`; 197 `setWeaponFx`; 210 `pulseWeaponFx`;
  221 `grantIframes`; 249 `releaseIframes`; 255 `magentaHighlight`; 274
  `stunTarget`; 292 `finishWingbeat`; 311 `endWingbeatFromServer`; 323
  `quickSwing`; 352 `quickSwingHit` (365 `weaponHit` cone exemption); 387
  `wingbeatStart`; 418 `wingbeatJump`; 473 `wingbeatHit`; 503 `wingbeatLand`;
  510 `PlayerRemoving`; 518 boot print.
- `abilityBasics/dante/init.luau` (82 lines): 36 `setDanteVariables` (signature
  ignores positions 7, 9 and 10); 42-51 buttons; 54-57 `cooldownPairs`; 60-61
  display folder + cooldowns; 69 `require(script.quickSwing)`; 70
  `require(script.wingbeat)`; 72-73 leaf setup; 77 `setAbilityCooldowns(...,
  script, nil)`; 79 wiring print.
- `abilityBasics/dante/wingbeat.luau` (411 lines): 53 `LAUNCH_HOLD`; 66
  `setWingbeat`; 88 `restoreControls`; 97 `cleanup`; 119 `onHitConfirm`; 143
  `reportHits`; 162 `runWingbeat` (164 remote listener, 185 InputBegan, 206 aim
  loop, 251 `hitScanStart`, 262 BodyVelocity, 279 launch hold, 297-303 flight
  loop); 362 `v0.wingbeat`; 370 `callWingbeat`; 391 `cancelWingbeat`; 406
  `getPhase`.
- `abilityBasics/dante/quickSwing.luau` (186 lines): 37 `WEAPON_NAME`/
  `WEAPON_MAX_PARTS`; 59 `validVictim` (shared by both hitboxes); 73
  `findTargetInBox`; 93 `findTargetWithWeapon` (ARMA-HITBOX: every BasePart of
  rig.Weapon via `GetPartsInPart`); 129 `scan` (box first, then the weapon,
  `"weapon"` marker); 155 `v0.quickSwing`; 170 `callQuickSwing`; 180
  `cancelQuickSwing`.

### 24.13 Rig card cross-check vs ARMA-HITBOX (owner re-sent §20's card)

After ARMA-HITBOX the owner re-sent the full `Workspace.characters.dante`
card (same data as §20 + KeyframeSequence lengths). Cross-check, NO code
change needed:
- **Weapon structure**: `Weapon` is a Part **0.23 × 3.80 × 0.23** (thin
  handle, CanCollide false, Motor6D `Weapon` from RightHand) containing a
  Model with the MeshParts `axe2..axe11`, `HerosbladeGuitar` (1.1×3.1×0.1)
  and `Blade` (1.1×2.6×**0.0** — zero depth, degenerate for spatial queries).
  `findTargetWithWeapon` scans the Weapon part + ALL descendant BaseParts
  (MeshParts are BaseParts; ~13 parts < cap 24) → the AXE'S REAL SHAPE is
  the hitbox, not just the 0.23-thick handle; the zero-depth Blade is
  covered by the axe meshes. The weapon sweeps with the swing (RightHand
  Motor6D), so the per-frame scan catches mid-sweep positions.
- **Sounds** (all found by `playRigSound`, FindFirstChild recursive):
  Weapon.Swing1/Swing2, Weapon.Hit (×2), Weapon.shriek, HRP.Leap,
  HRP.Indicator ✓ — Quick Swing and Wingbeat sound with this rig as-is.
- **Empty `Animate` script**: the card's "T-pose cause" (§20 already
  recorded it) is exactly what the S47 external DanteAnimator replaces in
  TD — nothing to recreate; the ids in dataStorage ARE the "assign them"
  step, already published by the owner.
- **Stats folder / Anchored HRP / Hurtbox 3×6×3**: all already handled (§20,
  §24.8: morph un-anchors, Hurtbox → `collision`, rig Stats inert in TD).
- KeyframeSequence lengths (context): wingbeatprepare 16, wingbeatleap 50,
  wingbeathit 19, swing1 595, swing2 956, dante_DIE 195, dante_idle 7028,
  dante_downidle 68 (still unpublished → `downed`), 507765644_Climb 3049
  (no climb ability in TD — unused).

## 25. SESSION 55 (2026-12-29) — S55: DANTE FIX 5 (1-frame poses) + LMS BUFF + "VOID GLASS" GUIs

Owner request (one message, golden rules reconfirmed): (1) buff Dante's LMS
passive; (2) fix the Wingbeat prepare / hit animations that STILL do not show
(her 4th report HERE) — new clue: "la de preparacion dura 1 frame y esta en
loop"; (3) fix all Trophy Control errors and make it modern; (4) modernise the
options pill (GUIHub) and the skin selector GUIs. Repo: fresh clone,
`origin/main` = `b5bb63d` at the start.

**PARALLEL CHAT (read before touching Dante)**: while S55 ran, another chat
worked on the same reports (its docs landed as `687a7b5` + `7d453dd`, code
NOT in the repo): FIX 5 "ARMA-HITBOX" (Quick Swing also hits with
`DanteRig.Weapon`; client `quickSwing.luau` reports
`danteQuickSwingHit(target, "weapon")`) and FIX 6 (own track wins at Length 0
+ `Looped = true` on exclusive sustained tracks). S55 is a SUPERSET of FIX 6
(no Length gate at all + layer + per-frame re-play + engine loop hold) and
is server-compatible with FIX 5 (§25.3). Install order for the owner: the
other chat's `quickSwing.luau` may be installed, but `DanteAnimator` and
`Server/game/abilities/dante.luau` must be the S55 ones (installed LAST).

### 25.1 ROOT CAUSE of the 4th animation report (verified, not guessed)

- `AnimationTrack.Length` is **0 for a ONE-KEYFRAME animation** (a static pose
  published with Loop on) — the same value Roblox reports for a track whose
  content has not downloaded. The owner's `wingbeatPrepare` and `wingbeatHit`
  are exactly that: one frame, looped.
- Every previous fix (FIX 2, 3, 4) kept `Length > 0` as the proof of life for
  ability states — only moved the moment of the check (boot → ask → every
  ask). A 0-length pose therefore always "lost" to the borrowed `idle` track:
  prepare and hit rendered as idle ("no se ve"), while swing1/2 and the leap
  (multi-frame, Length > 0) worked. The bench reproduces the exact Output line
  she would see on the old code: `La animacion de 'wingbeatPrepare' todavia no
  esta disponible … esta vez se ve la de 'idle'`.
- **Lesson**: never gate behaviour on an input that cannot distinguish the
  states you care about. Here the two cases (1-frame pose vs. downloading)
  are indistinguishable by Length — so the design must not need to tell them
  apart (see 25.2).

### 25.2 The S55 design — ability animation as a LAYER (DanteAnimator S55)

- `startOverrideLayer(session, requested)`: plays the state's OWN track on
  top of the base track (priority Action > Core). The base locomotion track
  is **never stopped** while an ability layer is active.
  - 1-frame pose → shows (Length is irrelevant).
  - asset still downloading → idle keeps animating, the pose appears when
    the content arrives (no re-ask needed).
  - dead id → the body keeps animating the base: **never T-pose**; a
    once-per-state diagnostic names it.
- `setBaseState(session, state)` replaces the old `setCurrentState`: it
  always follows the PHYSICAL state of the proxy (die/downed/crawl/stunned/
  grabbed/jump/fall/walk/run/idle); it no longer knows about overrides.
- `PREEMPT_STATES` (die, downed, crawl, stunned, grabbed) cut the ability
  layer **in the same frame** (checked every Heartbeat while a layer is
  active, not only at the 10 Hz tick): those states are Action priority
  too and must not blend with the layer.
- Sustained states (`ABILITY_SUSTAINED`: prepare, leap, hit) are re-played
  with `Play(0)` **every frame** when their track is not playing (asset
  without its own loop, or an engine that ends zero-length tracks at once).
  `track.Looped` is never written on ability tracks (asset-owned).
- Engine loop hold (idea adopted from the parallel chat's FIX 6): an
  EXCLUSIVE track of a SUSTAINED state gets `Looped = true` in
  `startOverrideLayer`, so the pose holds even if the asset lost its loop
  flag at publish time. Never on shared tracks, never on the swing layers.
- `onOverrideAttribute`: no sibling borrowing, no `resolveAbilityState`.
  Unknown state → warn + ignore. Missing track → warn once per state.
  Length 0 → informational print once per state ("pose de 1 fotograma o
  descarga en curso").
- `playOverlay` (swing1/2): the Length gate is gone too; a track shared with
  another state (same id) is still never touched (`session.exclusive`).
- Session fields renamed: `currentTrack/currentState` → `baseTrack/
  baseState`; new `overrideTrack`, `missingWarned`, `zeroNoted`.
  `DanteAnimState` attribute = override if any, else base (debug panel).
- `FALLBACK_STATE` no longer has ability entries (normal states keep their
  sibling fallback; `stateHasLiveTrack` is still used for THEM).

### 25.3 LMS buff (Server/game/abilities/dante.luau S55) [S58: the stuns stay; DAMAGE was added in S58 — §28.5]

- Source card: "LMS Ability · Passive · During Last Man Standing, all stuns
  Dante inflicts last twice as long". Owner's numbers: Quick Swing **2.5 s**
  and Wingbeat **4.5 s** during LMS (table `LMS_STUN`, top of the module —
  edit there). Outside LMS the original values stay (1 s / 1.5 s).
- `isLastManStanding()`: `ReplicatedStorage:GetAttribute("LMSActive") ==
  true` (the same signal Sonic's LMS passive and the LMS damage reduction
  use) OR (`soloSurvivor()` — exactly ONE `alive` character — and the LMS
  mode is not switched off by `workspace.DisableLMS`, the Amy skins toggle).
  With `LMSActive` on, the flag wins even if `DisableLMS` was set later.
  In Studio `DisableLMS` is true by default: the buff shows up only when the
  LMS toggle is ON (tell the owner).
- The old `STUN_SOLO` (2 / 3) constants are gone; `soloSurvivor()` now
  returns `alive == 1` (not `<= 1`).
- ARMA-HITBOX compatibility: `dante.quickSwingHit(player, targetModel,
  source)` — a report with `source == "weapon"` (the parallel chat's client
  module) skips the BODY cone and keeps the HRP→HRP range; without the third
  argument it behaves exactly as before.

### 25.4 Verification performed (rule 6) — Dante

- **Mock harness rebuilt for this session** (`scripts/harness/` in the
  session workspace: scheduler, datatypes, strict Instance, services, lazy
  layout engine, test kit, animation engine). Strictness: unknown property /
  signal / method names raise "is not a valid member" (catches typos).
- `tests/dante_animator.luau` — the REAL animator: **97/97** on S55,
  **23 failures on `b5bb63d`** (A: prepare/hit show idle; loop flags; the
  hold checks). Covers: 1-frame looped poses, a pose whose asset lost its
  loop flag (engine loop hold), dead id (base keeps animating, never
  T-pose), late download, pessimistic engine (`zeroLengthLoopEnds`), swing
  overlay, shared tracks never mutated, ticks 25/60 rebuild passes.
- `tests/dante_wingbeat_flow.luau` — the REAL `wingbeat.luau`
  driving the REAL animator with a physics emulation (BodyVelocity
  integration + ground ray): **38/38** on S55, **5 failures on b5bb63d**
  (aim → idle, hit → idle). Phases: aim (prepare pose, canJump false,
  AutoRotate off, grace period), confirm (leap pose, Jump(true), BodyVelocity),
  validated hit (hit pose, bounce), landing (override cleared, Land sent,
  BodyVelocity destroyed, controls restored), cancel during aim.
- `tests/dante_server_lms.luau` — the REAL server module with mocked TD
  engines: **25/25** on S55, **7 failures on `b5bb63d`**. LMS on → 2.5 / 4.5;
  LMS off → 1 / 1.5; backup count; DisableLMS; support-unit cooldown halving;
  range / cone / frozen guards; "weapon" report accepted behind Dante but
  rejected out of range; flying tag; client echo.
- `luau-compile` OK and `luau-analyze` clean (Roblox-global noise only) on
  both files.

### 25.5 Line index (S55)

- `DanteAnimator.client.luau` (S55, 1290 lines): 105 BUILD; 151
  `ABILITY_SUSTAINED`; 166 `FALLBACK_STATE` (no ability entries); 464
  `validateTracks` (ability states skip both passes); 537 `reportSummary`;
  605 `PREEMPT_STATES`; 608 `updateAnimStateAttribute`; 615
  `stopOverrideLayer`; 623 `startOverrideLayer`; 642 `setBaseState`; 685
  `computeState` (no override branch); 777 `refreshCurrentTrack`; 794
  `onProxyStateChanged`; 836 Heartbeat (per-frame layer net before the
  accumulator, sustained re-play after the tick); 927 `playOverlay`; 956
  `onOverrideAttribute`; 1006 `stopSession` (stops base + layer); 1043
  `startSession` (calls `setBaseState(session, "idle")`).
- `Server/game/abilities/dante.luau` (S55): 77 BUILD; 97 `LMS_STUN`;
  169 `soloSurvivor`; 187 `isLastManStanding`; `quickSwingHit(player,
  targetModel, source)` with the "weapon" cone exemption; the two stun picks
  (`isLastManStanding() and LMS_STUN.X or X.STUN`) in the Quick Swing and
  Wingbeat hit handlers.

### 25.6 GUIs — "Void Glass" design system (Trophy Control · GUIHub · 6 skin selectors)

- **Design system**: `tools/s55_harness/GUI_DESIGN_SYSTEM.md` (rules + palette)
  and `tools/s55_harness/gui_kit.luau` (reference helper block). Every GUI
  script embeds its OWN copy of the kit (self-contained files: the repo ships
  scripts only, no shared ModuleScript to install). Kit: `new/corner/stroke/
  gradient/padding/tween/button/interactive/iconButton/section/toast/
  clampToScreen/makeDraggable/windowAnimator`. Palette Bg (20,18,27), Card
  (31,28,41), Border (74,68,100), Accent (167,139,250)→(124,92,255), Pink
  (244,114,182)→(236,72,153); GothamBold / GothamMedium; radii 16/12/10.
  Kit bugs found by the agents and fixed in the reference too: `button()`
  must drop the `Radius` key before `Instance.new` (not a TextButton
  property) and gradient buttons must restore `BackgroundColor3` on leave.
- **Trophy Control — `StarterGui/client/GrabClient.client.luau` V3.0 · S55**
  (1123 lines). Same contract (GUI names `GrabTrophyGui` / `GrabGuideGui`,
  owner gate, every `GrabEvent` action + payload, cloud keys `GrabGui_*`,
  server events Equipped/ForceRelease/Blocked/NoTargets/RoundState/Status,
  lobby detection, AGARRAR ≤ 8 studs, MarketplaceService identification,
  auto-open in the lobby). Ten fixes: (1) saved position clamped on load and
  on viewport change; (2) no `LockChip` over the title; (3) the opaque
  `LockOverlay` is gone — a `LockBanner` row + greyed, inert action buttons
  while the three status cards keep updating; (4) legends `TextWrapped` +
  `AutomaticSize.Y`; (5) one feedback path (the kit), a single
  `grabEvent:FireServer` site; (6) every action goes through `requireLobby` /
  `sendAction`; (7) responsive window clamp(300, 30 % vw, 380) ×
  clamp(360, vh−120, 560); (8) identify = latest request wins (token only);
  (9) `isHolding` removed; (10) toast bottom-right above the bubble. The
  bubble stays visible in a round and shows 🔒 (Liberar stays reachable).
  Hub bridge: listens `GUIHub_Toggle` `("trofeos", estado)` →
  `setMenuOpen(estado ~= false)`; `setMenuOpen` is idempotent and echoes
  the new state on the bridge (`notifyHub`); the initial open honours the
  cloud key `GUIHub_On_trofeos ~= false`.
- **Options pill — `Client/GUIHub.client.luau` v5.0 · S55** (1271 lines).
  Pill `Pildora` = round accent-gradient "☰" TextButton (same drag / 12 px
  threshold / `.Activated` logic); panel `PanelMenu` with Void Glass rows
  (glyph badge, GothamBold label, ON/OFF chip for Bajos Recursos, gold
  border on owner rows), clamped into the viewport; `Nombres` diagnostic
  window restyled. Frozen and verified identical to `b5bb63d`: the Bajos
  Recursos engine (`aplicarBajos` / `revertirBajos`), the GUI resolver
  (`buscarInstancia` / `aplicarEstadoA`), the cloud load, the pill drag,
  the respawn re-apply. NEW option `{ id = "trofeos", …, esPuerto = true }`
  (first, owner-only): a click fires `puente:Fire("trofeos", not
  estadoDeseado.trofeos)`, saves `GUIHub_On_trofeos`, toasts. The hub seeds
  `estadoDeseado.trofeos = true` (the menu opens itself) and the cloud value
  overrides it at load. `reaplicarEstados` SKIPS port options (see 25.7).
  A bridge listener (`onPuente`, hub line ~412) tracks the menu's own
  open/close and saves it, so the next click inverts the real state.
- **Skin selectors — `StarterGui/client/{Amy,Manuel,Rouge,Sally,Sonic,
  Shady}VariantGUI.client.luau` · S55** (~960 lines each). One CONFIG-driven
  skeleton (byte-identical from the kit header on; only the header comment
  and `CONFIG` differ): Owner, GuiName, Title, Accent/Accent2, CloudKey,
  VariantRemote, GetVariantsRemote, MorphTarget, LogPrefix, LoadOnce,
  ReloadOnRespawn, Specials, Extras. Window clamp(260, 28 % vw, 330) ×
  clamp(300, vh−140, 520), accent-gradient title bar, `—` / `✕`
  (`iconButton`), closing leaves a round `ReopenBubble`; `section("SKINS")`
  + 2-column `UIGridLayout` of 44 px cards (accent bar, name, selected =
  accent border + ✓, Default selected first); Amy's extras
  (FEAR METER test, MATAR EXES, victory music, LMS toggle) as `Extras`
  rows with the same payloads. Position (offset px) + minimised persist
  under `<CloudKey>_X / _Y / _Minimized` (Amy also reads the legacy
  `AmySkinGui_X` scale + `_X_Off`); the window is clamped on load and on
  viewport change (camera `ViewportSize` + ScreenGui `AbsoluteSize`).
  Special-entry remote lookup = `FindFirstChild` → `WaitForChild(name, 5)`
  → fallback + warn (an infinite `WaitForChild` hung the whole menu when
  the remote was missing). Shady keeps its 1 s respawn reload
  (`task.delay`, not `task.wait` inside the signal handler).
  Facts corrected against the old brief: Manuel had NO respawn reload
  (`LoadOnce` guard only); the "keep old position on re-run" logic was in
  Shady's file — now shared by all six.

### 25.7 Integration contract hub ↔ Trophy Control (and the bug the integration test found)

- States: the Trophy menu owns its open/closed state; the hub mirrors it in
  `estadoDeseado.trofeos` and the cloud key `GUIHub_On_trofeos`.
- Events on `ReplicatedStorage.GUIHub_Toggle` (BindableEvent, created by
  whichever script starts first): `("trofeos", bool)` from either side;
  every other option id is fired with ONE argument (older listeners ignore
  the second).
- **BUG FOUND ONLY BY THE INTEGRATION TEST** (`tests/gui_integration.luau`):
  the hub's periodic / on-ChildAdded `reaplicarEstados` re-fired
  `("trofeos", true)` every 0.5 s (first 20 s) and on every respawn → a
  menu closed with its own ✕ or bubble re-opened by itself. Fix: port
  options are never re-applied (the Trophy menu is not re-created on
  respawn); the menu echoes its own changes so the hub stays in sync.
  Lesson: a "re-apply saved state" loop is only safe for GUIs that are
  re-created from scratch — never push state into a persistent object that
  owns it.

### 25.8 Verification performed (rule 6) — GUIs

All on the REAL sources with the in-repo harness
(`tools/s55_harness/run_all.sh`; run it at the start of the next session
to prove the tree is still green):

| suite (`tools/s55_harness/tests/`) | checks | covers |
|---|---|---|
| `trophy_control.luau` | 262 | the 10 fixes, every button's action + payload, round locking, bridge open/close, 3 viewports (lobby + round), stale identify results |
| `guihub.luau` | 165 | pill open + ESC, non-owner rows only, ScreenGui toggle by name + cloud save, Trofeos click fires (id, state) and saves, Bajos toggles Lighting + attribute, drag saves and stays on screen, Nombres window, 3 viewports, no Trofeos re-apply |
| `variant_gui.luau` | 479 | six owners × (gate, build, server list, every card's remote + morph, specials, extras, LMS button, minimise/close/reopen, drag + clamp, saved x=5000 clamped, 3 viewports) |
| `variant_resize.luau` | 54 | the six windows resized WHILE OPEN (667×375 → 1280×720 → 1920×1080 → 667×375) + drag off-screen clamped |
| `gui_integration.luau` | 27 | the real hub + real Trophy menu + real Amy skins in one PlayerGui: one shared bridge, Trofeos closes/reopens, cloud state, Skins toggle by name, bubble ↔ hub agreement, skin click payload, 3 GUIs fit 667×375 |
| Dante (25.4) | 160 | animator bench 97 + Wingbeat flow 38 + server LMS 25 |

Total **1 147 checks, 0 failed, 0 runtime errors** (re-count with
`tools/s55_harness/run_all.sh`). `luau-compile` OK on the
10 code files; `luau-analyze` clean apart from Roblox-type noise.

### 25.9 Line index (S55 GUIs)

- `GrabClient.client.luau`: 398 `makeDraggable`; 494 `requireLobby`; 500
  `sendAction`; 640 `LockBanner`; 780 `identifyPose`; 950 `applyWindowSize`;
  1009 `setMenuOpen` (idempotent + echo); 1037 `applyLobbyUI`; 1080 initial
  open honours `GUIHub_On_trofeos`; 1103 `notifyHub`.
- `GUIHub.client.luau`: 64 `OPCIONES` (trofeos first, `esPuerto`); ~387 seed
  `estadoDeseado.trofeos = true`; 412 `onPuente` listener; 504
  `buscarInstancia`; 534 `aplicarEstadoA`; 550 `reaplicarEstados` (skips
  ports); 619 `aplicarBajos`; 715 `revertirBajos`; 818 `crearBotonOpcion`;
  858 `activarOpcion` (port branch first); 1049 `alternarPanel`.
- `<X>VariantGUI.client.luau`: 38 `CONFIG`; 361 `makeDraggable`; 662
  `makeCard` (special remote lookup with 5 s cap); 740 `rebuildCards`; 806
  `buildExtras`; 893 `savePosition`; 902 `fitToViewport`; 945
  `onViewportChanged`.

### 25.10 Studio TODOs / open items (S55)

1. Install the 10 code files of `GUIA_INSTALACION_S55.md` (complete files).
   `tools/s55_harness/`, `CACHE.md`, `LEARNING.md` and the guide are NOT
   pasted into Studio.
2. LMS buff test in Studio needs the LMS switch ON (Amy skins menu) —
   `DisableLMS` is true by default there.
3. Not verifiable in the sandbox: real rendering (fonts, emoji widths,
   gradients, `Back` easing), real DataStore round-trips, touch input, the
   live `GrabEvent` / `<X>VariantChange` server handlers (payloads were
   checked against the previous client code, which was left untouched).
4. `PlayerHammerGUI` (Martillo) already had its own "v2" redesign and was
   left untouched; `AmyExpressionsGUI` (Control de cara) and
   `CharacterLoadoutGUI` (Habilidades) were out of scope.

---

## 26. SESSION 56 (2026-12-29) — S56: DANTE ARMS · STILL CAMERA v6 · TROPHY V2.5 · LOBBY NO-COLLIDE

Owner request (one message, golden rules reconfirmed, repo `1a30437` = HEAD =
origin/main before and after the session): (1) the camera "trembles again"
for Dante although she had asked for a still camera; (2) in Idle the ARM
moves / lowers during the Wingbeat preparation and the arms look different in
the launch — only the Hit is fine; expected: prepare animation → ends →
launch animation; (3) Trophy Control "many functions broken": no more than 2
minis, saved trophies never appear to be selected/taken out, animations
cannot be ordered for statues or minis, the searcher and others fail, minis
cannot be moved left/right; a grabbed trophy's weight makes her character
fly (it should have no weight and not collide with her); in the lobby
characters must not collide with each other.

### 26.1 Dante arms — root cause (verified in code, reproduced by the bench)

- `dataStorage.animations.dante.stunned = { 114242084724321 }` = the **idle
  id**. `pickTracks` therefore assigns ONE track to both states and the old
  `applyTrackSettings` wrote the priority of the LAST state that touched the
  shared track → the idle track ran at **Action** (stunned), not Core.
- S55 plays ability poses as a LAYER over the never-stopped base; the layer
  was **Action** too → same priority → Roblox does not guarantee which track
  wins (staff: "Using Enum.AnimationPriority is the only means by which we
  guarantee that one track will override the influence of another",
  devforum 1068853) → the idle arm blended into the prepare pose. The Hit
  looked fine because its base is fall/jump (own ids = Core).
- The launch looked different because S55 forced `Looped = true` on the leap
  (a multi-frame animation) and re-played it: it REPEATED during the flight;
  the original plays it once (`v2:Play()`).

Fix (`DanteAnimator.client.luau` BUILD "S56"): `applyTrackPriorities` — a
track shared by several NORMAL states gets the LOWEST priority among them
(idle stays Core); sustained layers (prepare/leap/hit) at **Action2** (above
die/grabbed = Action, which still cut the layer every frame); `ABILITY_POSE_HOLD
= {wingbeatPrepare, wingbeatHit}` = engine loop hold + per-frame re-play ONLY
for the 1-frame poses; the leap is played once, its loop flag is the asset's.

### 26.2 Still camera v6 (`Client/Camara de OM.client.luau`)

- The repo file still carried the S51 rule (orbit from the root for tag
  `dante` / attribute `PCStillCamera`); nothing since S51 touched it. With the
  orbit on the root, only the root can move the camera, so v6 adds a height
  stabiliser for still-camera characters (`stillCameraHeight`): grounded →
  dead band 0.06 studs (micro bounce ignored), small changes smoothed (0.25),
  ≥ 0.5 studs snap; airborne → direct follow. TD characters unchanged.
- Verification prints: load `"[OM-CAM] Camara de OM v6 (S56) cargada"`, once
  per character `"[OM-CAM] camara QUIETA para <name>"`. If the tremble
  persists the owner must say when (idle/walk, OM map or not) — the cause
  would then be the proxy root itself, not the camera.
- NOTE for future sessions: the S51 "head = proxy head bobbing" explanation
  covered the head-follow; a root jitter was never measured. The stabiliser
  masks small root jitter; the DanteMovementDebug panel would show it.

### 26.3 Trophy V2.5 — server (`Server/game/misc/GrabServer.server.luau`)

Session shape is now `{ Hand, Minis = {v...}, Trophies = {v...}, PoseIndex }`
(`Left`/`Right` = Minis[1]/[2] in payloads; action modes "Left"/"Right" are
accepted as Mini 1/2). Root causes found:

| Owner report | Cause in code | Fix |
|---|---|---|
| weight makes her fly | `setCharacterVisuals` set `Massless = not isVisible` and `CanCollide = isVisible and scale == 1` → hand/minis trophies HAD mass and COLLIDED with her | 4th arg `carried`: every carried mode (Hand/Mini/Side/Backpack) and statues are `Massless = true`, `CanCollide = false` (HRP included); release passes `false` |
| only 2 minis | two slots (`Left`/`Right`); when both were full ToggleMini did NOTHING silently | `CONFIG.MAX_MINIS = 6`, `CONFIG.MINI_SLOTS` (shoulders, above shoulders, above the head); full → `FireClient("MiniLimit", 6)` |
| cannot move minis | no such action | `SwapMinis` (1↔2) and `RotateMinis` (last → first); `reWeldMinis` re-welds every mini |
| statues get no animations | `ToggleTrophy` removed the victim from every slot | statues tracked in `session.Trophies`; `listHeld(session, true)` feeds PlayAllEmote / PlayEmote(Side="Trophies") / Pause / Resume / Stop / ShowEmoji / ClearEmoji / ReleaseAll / attacker death release |
| saved cards never appear | `StarterGui/client/default.luau` line 18 hides the Roblox backpack (`SetCoreGuiEnabled(Backpack, false)`) and the cards are Tools in that backpack; the game has NO custom hotbar and no other Tool | new actions `EquipCard {Name}` (server `Humanoid:EquipTool` → Equipped → Hand), `SummonTrophy {Name}` (statue with the current hand pose, card destroyed), `ReleaseCard {Name}` (card destroyed + victim freed); `Status` now carries `Minis`, `Trophies`, `Cards` (Backpack only, sorted) |

`PlayEmote` payload: `{ ID, Side = "Hand"(default) | "Left" | "Right" | "Minis" | "Trophies" }`.
`Grab` of a statue is allowed again (legacy) and removes it from `Trophies`.
`applyWeld(..., "Statue")` anchors WITHOUT creating a GrabWeld (a weld to an
anchored part would tie the owner to the statue). `createCard` pushes Status
(the GUI lists cards). "Searcher" (pose identify via MarketplaceService) has
the same code as the version the owner used before; no defect found — ask
for the id + the card text if it still fails.

### 26.4 Trophy V3.1 — client (`StarterGui/client/GrabClient.client.luau`)

Same Void Glass kit. Changes: status cards **MANO / MINIS / TROFEOS** (all
names; `Minis` built from `Left`/`Right` when an old server sends only those);
new section **Guardados (cartas)** rendered from `Status.Cards` and refreshed
from the local `Backpack` (`ChildAdded/ChildRemoved`; the layout instance is
kept across re-renders); per card `Trofeo` → SummonTrophy, `Mano` → EquipCard,
`Liberar` → ReleaseCard; pose row `Todos / Mano / Minis / Trofeos` + row
`Solo hombro izq. / der.`; action grid += `⇄ Minis` (SwapMinis), `⟳ Rotar`
(RotateMinis); `MiniLimit` → toast. All new buttons are lobby-gated.

### 26.5 Lobby no-collide (`Server/other/collisions.server.luau` rewritten)

Old: group `R6PlayersNoCollide` applied ONLY to `RigType == R6` and only once
at `CharacterAdded` (parts added later never entered; the owner is R15). New:
group `PlayersNoCollide` (legacy group still registered, not collidable with
the new one), applied to every character in the LOBBY = no tags `in-game` /
`morphed` / `selecting` (same criterion as GrabServer's lobby), with a
`DescendantAdded` watcher that only acts while the character is in the lobby
(morphs.server.luau sets `CollisionGroup = 'Player'` on morph parts in
rounds — never overwritten). Existing players at boot also get the
`CharacterAdded` connection (the old script never connected it for them).

### 26.6 Verification (rule 6)

- Mock harness rebuilt this session (`scripts/harness.luau` + `run.py` in the
  session workspace; NOT in the repo — the S55 `tools/s55_harness` was never
  committed by the owner). Runs the REAL sources through `loadstring` with a
  virtual scheduler, strict Instance catalogue (unknown members error), child
  indexer fallback, Animator/AnimationTrack, GUI defaults, remotes log.
- Benches (`scripts/tests/*.luau`), all green on S56 and failing on the
  previous code at the exact report sites: `dante_animator` 38 (old: idle
  400/Action, layer tie, leap looped/re-played), `camera_still` 59 (the real
  `stillCameraHeight` extracted from the source), `grab_server` 87 (old:
  massless/collide fail then runtime error on the new actions),
  `grab_client` 54, `collisions` 7. Total 245.
- `luau-compile` OK on the 5 code files; `luau-analyze` no new diagnostics
  (the unused `ABILITY_SUSTAINED` was removed).
- Mock lessons (each produced a false failure): `H.allInstances` must exclude
  services (a service's own `HasTag` helper shadowed the tag scan); dot-access
  child cache must be invalidated on BOTH parents when a child moves (a
  destroyed weld stayed "found"); `GetChildren()` must return a snapshot
  (destroy-while-iterating skipped every other card row); CFrame/Vector2/Vector3
  arithmetic metamethods must live on the INSTANCE metatable; the animator's
  `print/warn` go to the captured output (dump `H.output` to debug).
- Not verifiable here: real rendering of the minis above the head, the camera
  feel, victims whose own client keeps animating them.

### 26.7 Line index (S56 — every number machine-checked with grep -n)

- `StarterGui/client/DanteAnimator.client.luau`: 125 BUILD; 175
  `ABILITY_POSE_HOLD`; 203 `TRACK_PRIORITY` (layers Action2); 400
  `applyTrackPriorities`; 469 `pickTracks`; 505 `validateTracks`; 664
  `startOverrideLayer` (pose hold only); 967 heartbeat re-play (pose hold only).
- `Client/Camara de OM.client.luau`: 105 `SETTINGS.StillDeadBand` (Dead band /
  Smooth / Snap); 245 `STILL_CAMERA_TAGS`; 249 `isStillCameraCharacter`; 265
  `stillCameraHeight`; 286 render-step still branch (stabiliser + once-per-
  character print); 689 respawn reset; 703 load print.
- `Server/game/misc/GrabServer.server.luau`: 70 `CONFIG` (MAX_MINIS,
  MINI_SLOTS); 100 `getSession`; 152 `setCharacterVisuals(carried)`; 281
  `applyWeld(mode, slot)` (Statue branch); 369 `nameOf`; 394 `pushStatus`;
  408 `eachTrophy` / `listHeld` / `removeFromList`; 428 `reWeldMinis`; 686
  `Grab`; 704 `ToggleTrophy`; 733 `ToggleMini`; 763 `SwapMinis`; 771
  `RotateMinis`; 782 `PlayEmote`; 807 `PlayAllEmote`; 841 `ReleaseAll`; 846
  cards block (EquipCard / SummonTrophy / ReleaseCard).
- `StarterGui/client/GrabClient.client.luau`: 571 status cards (MANO /
  MINIS / TROFEOS); 739-744 pose rows; 942 actions (⇄ Minis / ⟳ Rotar); 956
  "Guardados" section; 967 `localCardNames`; 981 `renderCards`; 1218
  `MiniLimit`; 1224 `Status`.
- `Server/other/collisions.server.luau`: 42 `isInLobby`; 56
  `applyToCharacter`; 63 `setupCharacter` (+ DescendantAdded); 89 boot loop
  through `onPlayerAdded`.

## 27. SESSION 57 (2026-12-30) — S57: DANTE STUCK ON SMALL STEPS + WEIRD MOVEMENT

Owner's report (video `bandicam 2026-12-29 11-47-42-147.mp4`, 336x280, 19 s;
the first 15 s are a Windows file-properties flyout, the game is visible from
~14.7 s): "otra vez tiene el error que habíamos solucionado: se atasca con
cosas pequeñas y empieza a moverse rara, es como si el tamaño de las piernas
no fuera suficiente o el hip". The video shows Dante (Studio, grayscale
lighting) walking up to a low checkered platform and staying frozen at its
foot for ~3.5 s, slightly tilted. Same picture as the S49 report (§19) — so
the S49 fix did NOT solve it.

### 27.1 Root causes (verified against Roblox documentation + devforum, not guessed)

1. **The engine forces `CanCollide = true` every frame** on the
   HumanoidRootPart, Torso (UpperTorso/LowerTorso) and Head of EVERY Humanoid,
   and sets the limbs' collision on state changes (devforum: "The only parts
   that have their collisions forced on every frame are the HumanoidRootPart,
   Torso and Head"; "The only solution I think will work is CollisionGroups").
   Dante's rig carries its own Humanoid (`DanteRig.Humanoid`), so the rig's
   torso/head/root are collidable on the simulating client no matter what a
   script writes. The S49 sweep ran in `RunService.Stepped` = BEFORE the physics
   step; the engine re-applied its write inside the step. Consequence: the
   wolf's visible body collided with the world (sideways nudge per step,
   tilting/sliding on stairs).
2. **The proxy HRP's base was at 1.68 studs.** The proxy HRP is the only
   physical collider (2 x 2 x 1, centre at 2.68 = Dante's feet offset). The
   Humanoid walks over only what passes UNDER the HRP base = `HipHeight`
   (devforum "root part extension trick": lowering the HRP base disables
   step-up). With the base at 1.68, every step between 1.68 and the real hip
   (rig HipHeight 2.2) blocked Dante although his visible legs are 2.68 long.
   TD comparison: amy 1.75, sonic 1.9, knuckles 2.4, vanilla 2.5 — which is
   why "normal characters don't do it" (she compared with taller-hip
   characters). The owner's intuition ("legs/hip not enough") was literally
   right.
3. Found on the way: `validatePursuitCoreHurtbox` (S54) set `CanTouch = false`
   on the hitbox, but `mechanics.luau` detects buzzsaw/pinball through
   `hitbox.Touched` + `part.Name == "collision"` (Touched needs BOTH parts
   `CanTouch = true`) → Dante was immune to those client-side mechanics.

### 27.2 The S57 fix — 3 files (all Dante-scoped; shared TD files untouched)

`Server/game/morphs.server.luau` → build **S57**:
- `DANTE_GHOST_GROUP = "DanteBodyGhost"` + `refreshDanteGhostGroup()` at file
  scope: registers the group (server-only API), then sets it NON-collidable
  with every registered group (`GetRegisteredCollisionGroups()`), so it also
  covers groups other scripts register later (collisions.server). Called at
  boot and again at every morph. If registration fails → `warn` + the client
  falls back to the S49 sweep.
- Block **[6c]** (after the hurtbox validation): every `BasePart` of
  `DanteRigClone` EXCEPT the TD hitbox (`~= tdHitbox` and name ~= "collision")
  gets `CollisionGroup = DANTE_GHOST_GROUP`; `DescendantAdded` on the rig
  does the same for late parts. Attributes `DanteBodyGhost` (group name) and
  `DanteGhostParts` (count) tell the client what to expect.
- Block **[7]**: for an R15 proxy the HRP takes the RIG ROOT's height
  (`math.clamp(rigRoot.Size.Y, 0.5, 2)`, = 0.96 on her rig) WITHOUT moving its
  centre: `Size = (X, 0.96, Z)`. Then the existing formula
  `targetHip = feetOffset - proxyRootY/2` yields exactly the body's hip
  (2.68 - 0.48 = 2.2). Attribute `DanteRootOrigY` remembers 2.0. R6 proxies
  are untouched (their collider is the Torso).
- Friction loop (end of the morph): rig parts already in the ghost group KEEP
  it (everything else still goes to `'Player'`, hitbox included); the proxy
  HRP gets `PhysicalProperties.new(danteProxyRootDensity or 0.7, 2.0, 0, 100,
  1)` where the density is `0.7 * oldVolume / newVolume` (1.458 for 0.96) so
  the assembly mass is unchanged.
- `restoreDanteProxyRoot(character)`: a non-Dante morph on a character that
  was Dante restores the HRP height (a re-morph without respawn would
  otherwise sink the next character 0.5 studs).
- `validatePursuitCoreHurtbox`: `CanTouch = true` (and the defensive Hurtbox
  creation).
- Final print now reads: `... proxy R15 (root 0.96 de alto) -> Hip 2.20 (=
  cadera real: el proxy sube escalones de hasta 2.20 sin saltar). Cuerpo en
  grupo fantasma 'DanteBodyGhost' (N partes ...)`.

`StarterGui/client/DanteMovementDebug.client.luau` → build **S57**:
- bindRig no longer fights the engine: it classifies every rig part
  (`ghostInfo`: protectedCount / unprotected / hitbox). Protected parts get
  ZERO writes (also a perf win: the old per-part `CanCollide` listeners and
  the per-frame sweep over thousands of parts are gone). Parts WITHOUT the
  group (old morphs, failed registration) get the old S49 sweep + alert
  "CUERPO SIN GRUPO FANTASMA"; the hitbox is always kept `CanCollide = false`
  by a 1-part sweep.
- `scanObstacleAhead()` + `OBSTACLE_HEIGHTS`: when Dante is stuck with input,
  13 horizontal rays (0.2 → 4.0 studs above the feet, direction = input,
  excludes the character) measure the real step: the step is between the
  highest ray that HITS and the lowest that MISSES. The ATASCADO alert and the
  panel row "Atasco" now say e.g. "obstaculo 2.20-2.50, sube hasta 2.20" and
  classify it: taller than HipHeight = normal (jump), shorter = REAL bug (the
  body is colliding → check the group).
- Panel: new row "Cuerpo colision" = `grupo fantasma (N partes)` or `SIN
  GRUPO: barrido (N partes)` (15 rows, 324 px). Install check now requires
  morphs ≥ S57 (alert "INSTALACION INCOMPLETA (S57)" otherwise).
- Comments that said "the proxy hip is NEVER 2.2" corrected (it IS now).

`StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau`: ground ray
length = `hrp.Size.Y/2 + HipHeight` (centre → feet) instead of the
hard-coded `1 + HipHeight`; identical result before S57 (2.68), still 2.68
after the root became 0.96 (the old formula would have ended the flight
0.5 studs above the ground).

### 27.3 Decision record

- Collision groups were REJECTED in S49 ("attacks could miss the body").
  Resolved: TD hit detection only reads parts NAMED `collision`/
  `blockHitbox` (`abilities/shortcuts.luau` 425/430/573) or "any part of the
  player's model" (hazardWatchdog `playersInHitbox`, DarkFlash); the hitbox
  part stays in the normal group and the proxy HRP covers the "any part"
  case. `GetPartsInPart(weaponPart)` in Quick Swing uses the weapon as the
  QUERY shape, so its group is irrelevant. Touched events ignore collision
  groups (devforum, several threads) → springs/rings still fire from the rig.
- Why not only the group, or only the HRP? The group alone leaves the 1.68
  step limit (the owner's actual complaint); the HRP alone leaves the rig's
  forced-collidable torso/head catching on walls, rails and steps ≥ 2.0.
  Both ship.
- Why not raise `HipHeight` and offset the rig? That moves the HRP centre
  (camera, grab anchors, spawn maths). Shortening the root keeps the centre
  at 2.68: nothing else in TD sees a difference.
- R6 avatars: unchanged (the Torso is the collider there); the R6 formula
  suspicion from §19.7 stays open.
- `Server/game/misc/DanteDebug.server.luau` NOT modified: its FORMULA log
  reads the live `pRoot.Size.Y`, so it already reports 2.2 as CORRECTO.

### 27.4 Verification performed (rule 6)

- Official Luau 0.680: `luau-compile --binary` OK on the 3 files;
  `luau-analyze --mode=nonstrict` → the only new diagnostics are "Unknown
  global Enum/Vector3/game/warn" (Roblox globals unknown to the analyzer; the
  baseline has the same kind). The analyzer CAUGHT a real error in my first
  patch (FORMULA log: 9 placeholders, 10 args) — fixed before delivery.
- `scripts/test_s57.py` (29 checks + 99 behaviour checks, all green):
  compiles, 17 content markers, format-string arity of both new prints,
  `git status` = exactly the 3 edited `.luau` files, `git diff --check`, and
  the REAL code regions (`refreshDanteGhostGroup`, the validator, the restore
  helper, blocks [6c]+[7], the friction loop, the debug's bind/Stepped/
  DescendantAdded block and `scanObstacleAhead`) executed under a strict
  mock (unknown member = error): group matrix incl. late groups + failure
  path; 5 rig parts protected / hitbox excluded / late parts; HRP 2→0.96 with
  centre fixed, HipHeight 2.2, attributes, density 1.458 (mass constant);
  R6 untouched; rig root 2.5 clamped; already-short root no-op; friction loop
  keeps the group and compensates density; restore helper; validator
  CanTouch + idempotent + weld paths; client classification + fallback sweep
  (protected parts are NOT written even when the engine flips them); step
  scan for steps 1.5/2.0/2.2/2.3, wall, lip, no input, ray geometry.
- `scripts/apply_s57.py` re-applied on clean `HEAD` copies reproduces the
  working files byte-for-byte (26 edits).
- NOT verifiable here (no Roblox): the engine behaviour at runtime. The
  panel + console give the proof: "Cuerpo colision: grupo fantasma (N partes)",
  "Hip proxy: 2.200 (base 2.200)", and the ATASCADO alert now measures the
  step. Guide: `GUIA_INSTALACION_S57.md`.

### 27.5 Line index (S57 — machine-checked with grep -n)

- `Server/game/morphs.server.luau`: 37 build S57; 55 `PhysicsService`;
  56 `DANTE_GHOST_GROUP`; 58 `refreshDanteGhostGroup`; 86 boot call (+ warn
  87-89); 332 hitbox `CanTouch = true`; 341 `restoreDanteProxyRoot`; 491
  `danteProxyRootDensity` local (restore call 493-495); 794 block [6c]; 827
  block [7] S57 comment; 842 `targetRootY` (HRP resize 842-853); 1326 friction
  loop (ghost group kept; 1339 density).
- `StarterGui/client/DanteMovementDebug.client.luau`: 129 `SCRIPT_BUILD
  "S57"`; 192 `OBSTACLE_HEIGHTS`; 378 `scanObstacleAhead`; 432 install check
  S57; 527 `ghostInfo`; 617 bind classification; 644 group log; 662 Stepped
  (hitbox + fallback); 686 DescendantAdded; 719 FORMULA log; 1148 "Cuerpo
  colision" row; 1259 step diagnosis.
- `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau`: 315 ground
  ray (centre → feet).

### 27.6 RECOVERED (S58): the parallel chat's animator fix of "S57" (EnumItem comparison)

Two chats ran as "Session 57" the same day; the steps S57 (§27) replaced the
other one's text in this cache. Its CODE is in the repo (commit `7cb69d9`,
`DanteAnimator` BUILD "S57") — the knowledge is recovered here:

- **Report**: with S56 Dante animated NOTHING (player rig and selection dummy).
- **Root cause**: S56's `applyTrackPriorities` compared two **EnumItems** with
  `<` (`p < cur`). The engine rejects relational operators on EnumItems
  ("attempt to compare EnumItem < EnumItem"; DevForum 1978992, 1208990 —
  compare `.Value`). Her `dataStorage.animations.dante.stunned` = the idle id,
  so `idle` and `stunned` share ONE cached track → the comparison ran at
  SESSION START (`pickTracks` → `applyTrackPriorities`) → the startup thread
  died before `setBaseState("idle")` and before `session.ready = true` → the
  heartbeat ignored the rig forever.
- **Fix (in the current animator)**: `PRIORITY_RANK` (line ~470) orders
  priorities by NUMBER, enums are only assigned; the pass is wrapped in
  `pcall` + one `warn` (a cosmetic pass can never kill a session);
  `dataStorageSeen` is set at startup (no double track load on the first
  tick); `DanteAnimState` only reports a layer that really plays.
- **Lesson**: a mock must FORBID what the engine forbids (the S56 mock let the
  comparison pass → "245 green" on a line the engine throws on). The S58
  harness gives EnumItems `__lt/__le/__gt/__ge` that throw.

---

## 28. SESSION 58 (2026-12-30) — S58: DANTE BUFF · DAMAGE · ANIMATION TAGS · BOUNCE · WALL · SPEED PASSIVE

Owner request (one message, golden rules reconfirmed, repo `81dcf53` = HEAD =
origin/main before and after the session). Numbers and rules as she asked;
where she left a rule open I chose one and listed it under 28.9 (ASSUMPTIONS).

### 28.1 Root causes (verified in code, reproduced by the bench)

1. **"It hits the EXE but stays on the ground" (no bounce).** The port detects
   the hit on the CLIENT, the SERVER validates it and answers
   `danteWingbeatHit(pos)`, and only then did the client bounce. From flat
   ground the whole flight lasts ~0.27 s (apex ~2.3 studs) and the box scan
   starts 0.2 s after the launch → ~0.07 s for a full client→server→client
   round trip. The answer arrived after the flight loop had ended (the
   session was already cleaned) → stun applied, no bounce. The original game
   detects the hit on the SERVER (half a round trip), which is why it works
   there.
2. **"Stays glued to the wall and goes down very slowly".** `BodyVelocity`
   orders a CONSTANT horizontal velocity (direction × 80, never decays; only
   Y decays) with `MaxForce` 50000 per axis. Against a wall that order is a
   sustained force pressing the body into the wall; the contact friction
   (morphs sets friction 2.0 on the proxy parts) then holds the body up
   ("glued", slow descent) while the Y target keeps going more negative.
3. **"Forces walking instead of returning to the state".** The aim wrote
   `stats.isRunning = false` and `restoreControls` only put `canRun` back →
   `isRunning` stayed false. (A first fix tried to remember the old value and
   watch for game changes — it cannot work: the TD run mechanic writes
   `isRunning = false` on Shift-release, but the value was ALREADY false, so
   no attribute-change event fires. Dropped; see 28.4.)
4. **Speed passive**: the TD speed system is `speedsBoosts` (client
   dataStorage) = `{ speed, tag }` entries read by the guardian
   `animator/speedBoosts.luau` (max of the active tags → `runningSpeed`) PLUS
   the `movement.luau` Heartbeat clamp (`maxRun = 30` for a survivor, cut
   every frame unless the character has a tag from its hardcoded `buffTags`
   list). Two traps found by the bench: (a) without an entry the guardian
   never raises the value; (b) putting the passive tags into `buffTags` turns
   the clamp OFF for Dante for good — and the guardian NEVER lowers a value,
   so any speed left by another ability would stay (the classic "speed bug").
   Solution: entries in `speedsBoosts` + a per-character cap (`maxRun = 33`
   for `dante`) in the clamp chain, exactly like `sallytrue`.
5. **Animations**: the ability asked the animator through the attribute
   `DanteAnimOverride`. The owner wants TAGS: the animation lives while the
   tag exists. Same layer engine as S55–S57, new trigger + resume net.

### 28.2 Animation tags (DanteAnimator S58 + wingbeat S58)

Tags of CollectionService on the VISIBLE RIG (`character.DanteRig`):

| Tag | State | Hold |
|---|---|---|
| `DanteAnimPreparar` | `wingbeatPrepare` | 1-frame pose in loop |
| `DanteAnimLanzar` | `wingbeatLeap` | one pass (the asset's own loop), removed at 5 s by the ability |
| `DanteAnimHit` | `wingbeatHit` | pose in loop until the flight ends (ground) |

Rules (`DanteAnimator.client.luau`, header "[S58]"):
- A tag present = the ability layer plays ABOVE the locomotion (Action2).
  Pose states get the engine loop hold (`track.Looped = true` on the
  EXCLUSIVE track — `AnimationTrack.Looped` is **ReadWrite** in the official
  reference; the owner's new `Workspace/characters/dante/Animate.client.luau`
  says it is read-only: that is not what the docs say) and the per-frame
  re-play if the track stops anyway. Never `Length`.
- Several tags: hit > lanzar > preparar (`ABILITY_TAG_ORDER`).
- die / downed / crawl / stunned / grabbed cut the layer in the same frame
  (`cutAbilityLayer` remembers it); when the body recovers and the tag is
  still there, the layer comes back by itself (10 Hz resume).
- `DanteAnimOverride` (attribute) is still accepted as a FALLBACK for an old
  ability module; tags win over it.
- Tags added BEFORE the animator session is ready are applied at start.
- `rig.DanteAnimState` (F8 panel) shows what really plays.
- `computeState`: `canRun == false` means "not running" (the aim no longer
  writes `isRunning`, see 28.4; the body must not show the run cycle at
  walking speed).
- The ability (`wingbeat.luau`) sets ONE tag at a time (`setAnimTag`):
  preparar at the aim, lanzar at the launch, hit at the hit, none on
  landing/cancel. Tags are CLIENT-side only (the animations replicate from
  the owner's client like every TD character animation).

### 28.3 Bounce, hitbox, wall, camera impulse (wingbeat S58)

- **Bounce prediction**: the moment the box touches a valid victim the client
  applies the original bounce (`velocity × (0.5, 0, 0.5) + (0, 100, 0)`),
  faces the victim, sets the hit tag and the 0.5 s grace, and reports the
  victim. The server still validates (range, iframe, evasion) and applies
  stun + damage; if it rejects, it answers **`danteWingbeatMiss`** (new) and
  the client may report again after `REPEAT_DELAY` (0.3 s). The old
  `danteWingbeatHit(pos)` echo is kept (it only bounces if the client had not
  predicted). The hit scan now runs BEFORE the ground check of the same loop
  turn, so a bounce opens the grace in that turn (before, `done` was already
  true).
- **Hitbox**: `7.5 × 7 × 7.5 × 1.5 = 11.25 × 10.5 × 11.25` (`HITBOX_SCALE`).
  Server `HIT_RANGE` stays 20 (box corner ≈ 9.65 studs from the HRP).
- **Wall**: every loop turn a horizontal ray 1.5 studs ahead (same filter as
  the ground ray: no characters) OR the real horizontal speed below 50 % of
  the ordered one, 2 turns in a row (armed 0.1 s after the launch/bounce) →
  `MaxForce = (0, 50000, 0)` and the horizontal order is zeroed: Dante falls
  by the Y decay (gravity of the flight). A bounce re-arms the watch.
- **Camera impulse**: `impulseBoost = 1 + 0.5 × clamp(cameraAim.Y, 0, 1)`
  (aim read BEFORE the "looking down → Y = 0.2" floor), applied to the whole
  launch: horizon ×1, zenith ×1.5 (80 → 120 up, 20 → 30). One console line per
  launch: `[DANTE-ABILITIES] Wingbeat S58: despegue (impulso x1.30, camara 60%
  hacia arriba)`.
- **Aim**: time-based `AIM_MAX_TIME = 6.2` (server watchdog 6.5 s): +3 s as
  requested. Before, the client counted 666 frames (≈ 2.8 s at 240 FPS, 11 s
  at 60) and the server cut at 3.5 s.

### 28.4 Run state after Wingbeat

The ability no longer writes `stats.isRunning`. It only sets `canRun = false`
(the TD's own listener drops the speed to `walkingSpeed`) and `canRun = true`
at the end (the TD listener re-applies running/walking from the untouched
`isRunning`). Walking → walking, running → running, also when the player
presses or releases Shift during the ability. The animator uses `canRun` so
the body does not show the run cycle while the ability forces walking.

### 28.5 Damage, cooldowns, passive (Server/game/abilities/dante.luau S58)

- Damage goes to `stunning.ApplyStun(target, duration, source, kb, NUMBER)`
  — the engine's chain evasion → shield → temporal → health (and
  `MirrorDecoyDamage` for decoys). EXE iframe V2 blocks it like any ability.
  Hit particles are fired by the module (`replication.handleReplication(nil,
  "regularHitParticles", victim)`) because the engine only fires them for
  string keys. `DAMAGE_VALUES.DanteStun` is no longer registered (unused).
- **Quick Swing [E]**: 35 at point blank → 13 at `DAMAGE_FAR = 8` studs
  (horizontal HRP→HRP), linear; **40 flat in LMS**.
- **Wingbeat [Q]**: `21..47` = 50 % flight distance (`DIST_FULL = 60` studs
  from the server-side launch position) + 50 % height of Dante over the
  victim at the hit (`HEIGHT_FULL = 8` studs); **40..85 in LMS**.
- Cooldowns: `QS_CD_SCALE = 0.70` (22 → 15.4; support unit 11 → 7.7),
  `WB_CD_SCALE = 0.75` (30 → 22.5 start and launch, cancel 10 → 7.5, hit
  20 → 15, support 10 → 7.5). **Refund** `WINGBEAT_HIT_REFUND = 0.25` on a
  validated hit through `cooldowns.createCooldown` (the existing-value
  rewrite used by the cancel path): 15 → 11.25 (support 5.625). The Quick
  Swing pin (≥ 4 s) and "Quick Swing → 0 after a connected flight" stay.
- Stuns: unchanged (1 s / 1.5 s; LMS 2.5 s / 4.5 s).
- **Passive speed**: the SERVER puts `dantePassive` on every character tagged
  `dante` (added/removed signals + a 0.5 s loop) and `dantePassiveLMS` while
  `isLastManStanding()`; losing the `dante` tag clears both. Client
  `dataStorage.speedsBoosts` has `dantePassiveRunningSpeed = {31.5,
  "dantePassive"}` and `dantePassiveLMSRunningSpeed = {33, "dantePassiveLMS"}`
  (+5 % / +10 % of 30). `movement.luau`: `elseif character:HasTag("dante")
  then maxRun = 33`. Walking speed is NOT boosted (the TD speedBoost system
  only governs running; the owner asked not to touch WalkSpeed).

### 28.6 Files (6 code files; the zip carries exactly these + docs)

| File | Change |
|---|---|
| `Server/game/abilities/dante.luau` | rewritten header; damage functions; numeric damage; Miss; cooldown scales + refund; `AIM_TIMEOUT 6.5`; `launchPos`; passive tags; BUILD S58 (687 lines, tabs) |
| `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau` | tags; bounce prediction; Miss/echo handling; hitbox ×1.5; wall watch; camera impulse; time-based aim; no `isRunning` write; BUILD S58 (548 lines) |
| `StarterGui/client/DanteAnimator.client.luau` | tag listeners, `applyOverrideRequest` / `refreshTagOverride`, `cutAbilityLayer`, per-frame re-play, resume after preemption, attribute fallback, `canRun` in `computeState`, BUILD S58 (1536 lines) |
| `StarterGui/client/dataStorage.luau` | +2 `speedsBoosts` entries (lines 234-235), `DANTE_DATASTORAGE_VERSION = "S41-v5 (S58)"` (line 15). HER FILE: based on HEAD `81dcf53`, only these lines added |
| `StarterGui/client/animator/movement.luau` | ONE line: `elseif character:HasTag("dante") then maxRun = 33` (line 309) |
| `StarterGui/client/abilities/abilityBasics/dante/init.luau` | wiring print says S58 (line 79) |
| `CACHE.md`, `LEARNING.md`, `GUIA_INSTALACION_S58.md` | docs (always in the zip) |

Not touched: morphs, DanteDebug, DanteMovementDebug (its "Anim" row reads
`DanteAnimState`, which the animator keeps updated), quickSwing (one-shot
overlay stays attribute-based), the abilities dispatcher (no new client→server
action), rounds, gui, stunning.

### 28.7 Message schema additions (remote `abilities`)

- SERVER → CLIENT `danteWingbeatMiss()` — the reported hit was rejected
  (invalid target, range > 20, stun not applied); the client clears
  `hitDone` so it can report again. Only sent to the attacker.
- `danteWingbeatHit(pos)` — now an echo (the client already bounced).
- Client → server messages unchanged.

### 28.8 Verification performed (rule 6)

- Official Luau 0.680: `luau-compile --binary` OK on the 6 files;
  `luau-analyze` → no new diagnostics (only the pre-existing decompiled-local
  warnings of `movement.luau` and Roblox-type noise). The analyzer CAUGHT a
  real bug before delivery: `(cond) and nil or tostring(name)` always yields
  the string → `"nil"` state (now an if-then-else).
- **Bench on the REAL sources** (`scripts/run_s58.py` + `harness_core.luau` +
  `harness_services.luau` + `tests_s58.luau` + `tests_speed.luau` in the
  Session-58 workspace; NOT in the repo): the real `wingbeat.luau`, the real
  `dante.luau` with the real `cooldowns.luau` and mocks of stunning/gui/
  replication copied from their real signatures, the real `DanteAnimator`,
  the real `speedBoosts.luau` guardian with the real `speedsBoosts` table read
  out of `dataStorage.luau`. Mock rules: unknown member = error, EnumItem
  relational comparison throws, `task.spawn` synchronous to the first yield,
  virtual time, ground/wall physics with an emulated wall friction.
  - A · server: 62 (damage formula at 2/4/8 studs, LMS 40 / 40..85, stun
    durations, knockback 25, particles, cooldowns 15.4 / 22.5 / 7.5 / 15 →
    11.25 / 5.625, aim watchdog 6.5 s, flying tag + Quick Swing pin, Miss on
    the three rejection paths, passive tags + LMS toggle + tag loss).
  - B · client Wingbeat: 82 (tags per phase, grace, launch vectors, apex
    ~2.3 + ≥ 0.2 s airborne, camera boost ×1.5 / ×1.3 / none when looking
    down, run state preserved in 3 scenarios, instant bounce + hit tag +
    report, bounce height, echo ignored, re-report after a Miss, wall cut +
    fall, victim 5 studs to the side hit, aim timeout 6.1–6.6 s, cancel in
    aim/leap, server end, lanzar removed at 5 s).
  - C · animator: 49 (tags → layer, engine loop hold, re-play net, one-pass
    leap, priority, preemption cut + resume, death, attribute fallback +
    precedence, tag before session start, unknown state ignored, no EnumItem
    comparison).
  - D · speed passive: 22 (real guardian 30 → 31.5 → 33, re-assert after an
    external write, stronger buff wins, removal; dataStorage entries; the
    clamp cap line; the passive tags are NOT in `buffTags`).
  - Total **215 checks, 0 failed**.
- **Proven against the previous code** (`--repo <git archive HEAD>`): the
  server section fails 23/62 at the exact sites (`DanteStun` key instead of
  numbers, 22 / 30 / 20 without refund, "still aiming at 5.9 s", no Miss, no
  passive), the client section fails at "preparar tag", "lanzar tag", the
  ×1.5 impulse, "isRunning NOT forced", "was running → still running" and
  **"the box touch bounced Dante at once"** (the owner's report), then stops;
  the passive bench fails at the missing `speedsBoosts` entries.
- `git diff --check` clean; `dante.luau` and `movement.luau` keep their tabs
  (tab lines 387 / 498 → the movement diff is ONE line).

### 28.9 ASSUMPTIONS the owner should confirm (easy to change)

1. **Quick Swing 13..35 rule**: she gave the rule only for Wingbeat
   ("distancia recorrida y altura"); for Quick Swing I chose the horizontal
   distance to the victim (35 point blank → 13 at 8 studs). For a random
   13..35 instead, replace `quickSwingDamage` (dante.luau 231).
2. **"Impulso mayor según la dirección de la cámara"**: implemented as "the
   more upward the camera, the bigger the impulse" (×1 horizon → ×1.5 zenith,
   `CAMERA_IMPULSE_BOOST = 0.5`, wingbeat.luau 79).
3. **"Altura"** of the Wingbeat damage = Dante's height OVER THE VICTIM at
   the hit (8 studs = maximum); "distancia recorrida" = horizontal distance
   from the launch point (60 studs = maximum).
4. **Passive** applies to RUNNING only (the TD speedBoost system does not
   touch walking; she asked not to modify WalkSpeed).
5. The 25 % refund is applied to the hit cooldown AFTER the −25 % (15 →
   11.25). The cancel cooldown (7.5) also took the −25 %.

### 28.10 Studio checklist (what to look for)

- Console: `[DANTE-ABILITIES-SV] S58 …` (server), `[DANTE-ABILITIES]
  Habilidades de Dante cableadas … S58` (client, at morph), `[DANTE-ANIMATOR]
  … S58 cargado … [S58] animaciones de habilidad por TAGS`.
- F8 panel → "Anim": `wingbeatPrepare` while aiming, `wingbeatLeap` at the
  launch, `wingbeatHit` from the hit until landing, `idle/walk/run` after.
- Panel → "Stats": `r=31.5` (33 in LMS).
- Wingbeat at ground level against an EXE: Dante bounces up the instant he
  touches it; the EXE loses health (13..35 / 21..47 …) and is stunned.
- Wingbeat into a wall: he stops pushing and falls; one console line
  `Wingbeat contra un muro`.
- Hold Shift, use Wingbeat, keep holding: Dante runs again after landing.

### 28.11 Line index (S58 — machine-checked with grep -n)

- `Server/game/abilities/dante.luau` (687): 93 BUILD; 100-101 `QS_CD_SCALE`
  / `WB_CD_SCALE`; 103 `COOLDOWNS`; 114 `WINGBEAT_HIT_REFUND`; 119 `LMS_STUN`;
  124 `QUICK_SWING` (damage fields); 136 `LMS_QUICK_SWING_DAMAGE`; 138
  `WINGBEAT` (144 `AIM_TIMEOUT = 6.5`, damage fields); 154
  `LMS_WINGBEAT_DAMAGE`; 159-160 passive tags; 231 `quickSwingDamage`; 243
  `wingbeatDamage`; 370 `stunTarget(…, damage)`; 399-423 passive tag
  functions + `dante` tag signals; 440 `finishWingbeat`; 471 `quickSwing`;
  497 `quickSwingHit`; 536 `wingbeatStart`; 567 `wingbeatJump`; 623
  `wingbeatHit` (632 / 637 / 648 `danteWingbeatMiss`); 670 `wingbeatLand`.
- `abilityBasics/dante/wingbeat.luau` (548): 70 BUILD; 73 `AIM_MAX_TIME`; 79
  `CAMERA_IMPULSE_BOOST`; 83 `HITBOX_SCALE`; 93-96 `WALL_*`; 100 `ANIM_TAGS`;
  125 `setAnimTag`; 150 `restoreControls`; 159 `cleanup`; 186 `onHitConfirm`
  (prediction); 212 `reportHits`; 234 `runWingbeat` (244 Miss handler, 307
  `session.upAim`, 357 impulse, 390-416 wall watch, 420 flight loop, 442 hit
  scan before the ground check); 488 `v0.wingbeat`; 496 `v0.callWingbeat`;
  523 `v0.cancelWingbeat`; 543 `v0.getLastImpulseBoost`.
- `DanteAnimator.client.luau` (1536): 164 BUILD; 221 `ABILITY_TAGS`; 227
  `ABILITY_TAG_ORDER`; 754 `cutAbilityLayer`; 910 `canRun` in `computeState`;
  986 Heartbeat (1011 per-frame re-play; 1079 resume after preemption); 1124
  `applyOverrideRequest`; 1154 `refreshTagOverride`; 1169
  `onOverrideAttribute` (fallback); 1393 tag listeners; 1435 tags present at
  session start.
- `dataStorage.luau`: 15 version; 234-235 passive entries.
- `animator/movement.luau`: 309 dante cap.
- `abilityBasics/dante/init.luau`: 79 wiring print.

### 28.12 Repo notes for the next session

- `Workspace/characters/dante/Animate.client.luau` (290 lines, owner commit
  `81dcf53` "e.e", header "[SESION 33] … REVIVIDO") is the rig's Animate with
  the id drawers. The morph renames it to `Animate_Drawers`, disables it and
  the external animator reads its drawers as a secondary id source
  (dataStorage first). Its own comment "AnimationTrack.Looped es de SOLO
  LECTURA" is wrong per the official reference (ReadWrite). Do not paste it
  into the rig as a running animator: the external `DanteAnimator` is the
  only animator (two animators on one rig fight).
- `Server/game/abilities/dante.luau` requires `replication` (particles) —
  present in `ServerScriptService.game` (it is the TD FX bridge).
- The S58 harness is NOT in the repo (the owner never commits `tools/`):
  rebuild it from §28.8 or copy it from the Session-58 workspace
  (`scripts/harness_core.luau`, `scripts/harness_services.luau`,
  `scripts/run_s58.py`, `scripts/tests_s58.luau`, `scripts/tests_speed.luau`).


## 29. SESSION 59 (2026-12-30) — S59: EXE IFRAME V3 (anti-stun lets damage in · real iframes) + EXE STUN CRY

### 29.1 Owner request (Spanish, one message after "todo parece marchar a la perfeccion" = S58 confirmed)

1. "Aun faltan los sonidos de stun del exe … el sonido del stun del exe no se
   oye cuando debe ser aturdido" — the EXE must play its 'stunned' cry when a
   stun lands on it (Dante stunned it and the EXE stayed silent).
2. The EXE iframe system changes from now on:
   - While the EXE has the ANTI-STUN window a **gold Highlight** appears
     around it; while it has REAL immunity iframes ("los de toda la vida") the
     Highlight is **red**.
   - The anti-stun window only protects the EXE from being STUNNED; **damage
     still gets through**.
   - The anti-stun window appears whenever the EXE **recovers from a stun**
     and makes it unstunnable for **4 s**.
   - Real iframes are **reserved for other specific abilities/functions**
     (nothing in the game grants them yet except the new API).
   - Real iframes **always have priority** over the anti-stun ("ninguna
     habilidad puede entrar con eso activo") and **REPLACE** it.
   - **Survivor iframes stay exactly the same.**

### 29.2 Root causes

- **Silent EXE**: `ApplyStun` played `soundEffects.playSound(playerToStun, 'stunned')`
  only inside `if not knockbackInfo then … end`. Almost every TD ability
  stuns WITH a knockback (Dante's Quick Swing and Wingbeat included), so the
  condition was false and the cry never played. The fix plays it on every NEW
  stun of a real EXE, with or without knockback (engine-wide: every ability
  that stuns an EXE now produces the cry — the owner's report was about
  Dante, the cause was in the engine).
- **Old iframe = one gate for everything**: `exeIframeBlocksStun` was
  consulted BEFORE the damage block and a `true` returned `false, "iframe"`
  with no damage, so the anti-stun window also blocked damage and nothing
  showed the window visually.

### 29.3 The V3 design (only `Server/game/stunning.luau`)

Two layers, checked in this order inside `ApplyStun` / `ApplyDamage` / `Ragdoll`:

| Layer | What it is | Blocks | Lets through | Highlight |
|---|---|---|---|---|
| 1 · REAL iframes | tags `iframes` and/or `invincibility` on a real EXE (tag `exe`, no `minion`/`decoy`) — put by a specific ability/function or by `stun.GrantExeIframes` | stun, knockback, ragdoll, pure damage (`ApplyDamage`), the public gate `ExeIframeBlocks` returns `true` | only system stuns (no attacker and no damage key, e.g. the admin panel) and the admin weapon `AdminChaos` (the owner's V2 correction: admins can always test/punish) | **RED** `Color3.fromRGB(255, 40, 40)` |
| 2 · ANTI-STUN | attribute `ExeIframeState` = `"kneeling"` while the stun is alive, then `"standing"` for 4 s after the recovery (`EXE_STANDING_IFRAME_SECONDS`, was 2) | the NEW stun, its knockback and the ragdoll (knockdown) | **damage** (dictionary damage of the attack, numeric damage, and pure `ApplyDamage` from turrets/zapper/Metal charge) — the evasion/shadow/health blocks run as usual | **GOLD** `Color3.fromRGB(255, 200, 40)` |

- Priority: layer 1 is checked first. If the EXE gains real iframes while in
  the anti-stun window, nothing enters and the Highlight turns red; when the
  real iframes expire, the window (if still running) paints gold again.
- The exceptions of the anti-stun layer are unchanged: kneeling — Shadow's
  `ShadowHoming`, the hammer of Amy Prime / Specter (`AmyHammer`, `AmyThrow`,
  `AmySpin`) and any other Amy's `AmySpin`; standing — any attack from Amy
  Frontier (`amyrosefrontier`) or Specter (`amyspectr`). System stuns and
  `AdminChaos` pass both layers. Exception keys do NOT pass real iframes.
- Return values of `ApplyStun`: `false, "iframe"` (real iframes), `false,
  "antistun"` (anti-stun and NOTHING landed, e.g. a 0-damage key → whiff cue
  `miss` like the evasion), `true` when damage landed through the anti-stun
  (no stun), `true` for a normal stun. Callers that only read the first value
  keep working.
- The Highlight (`ExeIframeHighlight`, one per EXE, `FillTransparency` 0.6,
  outline visible) is created/destroyed/repainted by
  `refreshExeIframeHighlight`; `watchExeIframeHighlight` connects (once per
  character, weak table) the attribute-changed signal and `Humanoid.Died`;
  two global `CollectionService` signals repaint when the tags `iframes` /
  `invincibility` are added/removed by any script. Survivors never get it
  (`isExeWithIframe` requires the `exe` tag), minions and decoys neither.
- The whiff cue (`miss`, anti-spam 0.75 s) now plays when a hit bounces off
  real iframes and when nothing lands during the anti-stun.

### 29.4 API for future abilities (real iframes)

```lua
local stun = require(game.ServerScriptService.game.stunning)
stun.GrantExeIframes(exePlayerOrCharacter, 3)  -- 3 s of TOTAL immunity, red Highlight
```

- Accepts a `Player` or the EXE `Model`; ignores anything that is not a real
  EXE and non-positive durations. Calling it again extends the window.
- Adds the tags `iframes` + `invincibility` (the universal TD tags that the
  survivors' abilities and the client hitboxes already read) and removes
  ONLY the tags it put (tags set earlier by another system are respected).
- Any script may also add those tags by itself: the red Highlight, the
  priority and the blocking react to the tags through the global signals.
- `stun.ExeIframeBlocks(target, sourceChar, attackKey)` (public gate used by
  the melee `hitReg` and the abilities) now returns `true` ONLY for real
  iframes; during the anti-stun it returns `false` on purpose so the caller
  proceeds and `ApplyStun`/`ApplyDamage` let the damage in and skip the stun.
  Callers (unchanged): `hitReg.server.luau:710`, `amy.luau` (804, 929, 996,
  1057, 1174), `DarkFlash.server.luau:127`, `blaze.luau:236`, `tails.luau:234`,
  `sonic.luau:194`, `shadow.luau` (79, 248), `sally.luau` (270, 305),
  `thiefAbilities.luau:2507`.

### 29.5 Dante against the new engine (real module, real engine, mock world)

- Quick Swing → damage 13..35 (40 in LMS) enters, the EXE is stunned, it
  **cries**, the gold Highlight appears. A second Quick Swing inside the
  window → damage enters, no new stun, no second cry.
- Wingbeat after the window → damage 21..47 (40..85 in LMS) + stun + cry.
- In the real client, Dante's Quick Swing / Wingbeat hitboxes skip targets
  tagged `stunned` / `dead` (`abilityBasics/dante/quickSwing.luau:67`,
  `wingbeat.luau:220` — the TD rule "do not hit a downed character", left as
  is). So during the stun itself the client reports nothing; the damage-in
  behaviour is seen in the 4 s standing window (and in server-side damage
  sources at any time). Tell the owner if this is not what they want.

### 29.6 Verification (official Luau CLI 0.680 + mock harness)

- `luau-compile` OK; `luau-analyze` without Roblox defs: the same diagnostics
  as the owner's committed file (128 → 144 lines, all "Unknown global/type"
  noise of the analyzer environment) and ONE REAL BUG REMOVED: the old
  `ApplyDamage` referenced an undefined global `sourceChar` (analyzer:
  "Unknown global 'sourceChar'" + 7 LocalShadow) — the old code always took
  the `sourceChar == nil` branch; now the gate is explicit.
- `tests_s59.luau` on the REAL `stunning.luau` (89 checks): E cry with
  knockback + kneeling window (damage passes, no extension, gold); F standing
  window 4 s (damage in, stun out, public gate false, pure damage in,
  zero-damage → `false,"antistun"` + whiff, ragdoll blocked, Frontier
  exception, window measured at ~3.85 s still standing / ~4.25 s over);
  G real iframes (red, blocks stun/damage/pure damage/public gate/ragdoll,
  expiry removes the tags, red replaces gold then gold returns, exceptions do
  not pass, AdminChaos + system stun pass, pre-existing tag respected);
  H survivors unchanged (no Highlight, no window, `iframes` tag stunned by
  `ApplyStun` exactly as before), death removes the Highlight, Tails Doll
  takeoff window paints gold; I Dante's real module against the real engine
  (normal numbers + LMS numbers through the module's one-survivor backup
  rule).
- Proof against the owner's committed code (`git archive 66d2900` + `--repo`):
  the bench fails at the exact sites (no cry with knockback, no Highlight,
  damage blocked in the window, 2 s window, public gate `true`).
- Regression: `tests_s58.luau` 193/193 and `tests_speed.luau` 22/22.
- Not testable here: the real look of the Highlight, the real sound, the
  replication of tags/attributes to the clients. Studio checklist below.

### 29.7 Studio checklist (owner)

1. Paste `Server/game/stunning.luau` (complete file) in
   `ServerScriptService` > `game` > `stunning`.
2. As the EXE, get stunned by Dante (Quick Swing): the EXE **cries** and a
   **gold** outline surrounds it while it is kneeling and for 4 s after it
   gets up.
3. Hit the EXE during those 4 s: the health bar goes down, the EXE is NOT
   stunned again (the whiff `miss` cue only when nothing landed).
4. Admin panel: stun the EXE during the window → it stuns (admins always pass).
5. (Optional, command bar) `require(game.ServerScriptService.game.stunning).GrantExeIframes(game.Players[<exe name>], 5)`
   → the Highlight turns **red**, nothing damages or stuns it for 5 s, then
   it goes back to gold (if the window is still running) or disappears.
6. A survivor with iframes behaves exactly as before (no Highlight).

### 29.8 Assumptions / choices made for the owner

- "4 s after recovering" = the standing window that starts when the stun
  ends (the kneeling part lasts as long as the stun itself).
- The stun cry now plays for EVERY ability that stuns an EXE (engine-wide),
  not only Dante — the cause was in the engine.
- System stuns (panel) and `AdminChaos` pass real iframes too (the owner's
  earlier correction kept). One line to change if not wanted:
  `systemOrAdmin` in `ApplyStun`.
- `GrantTakeoffIframe` (Tails Doll take-off) reuses the standing window, so
  it now paints gold and lets damage in (it only blocks stuns, as before).

### 29.9 Line index (S59 — machine-checked with grep -n, 1315 lines)

- 100 `[EXE-IFRAME]` header (V3 description); 118 V3 two-layer block;
  134 `EXE_IFRAME_STATE_ATTRIBUTE`; 135 `EXE_STANDING_IFRAME_SECONDS = 4`;
  138 `isExeWithIframe`; 153 `exeHasRealIframes`; 164-167 Highlight constants
  (`EXE_HIGHLIGHT_NAME`, `_GOLD`, `_RED`, fill transparency; 168 weak table
  of watched characters); 170
  `refreshExeIframeHighlight`; 199 `watchExeIframeHighlight`; 217
  `onExeIframeTagChanged` (+ 224-225 global tag signals); 234
  `stun.GrantExeIframes`; 304 `exeIframeBlocksStun` (exceptions); 354
  `beginExeStandingIframe`; 376 `resolveSourceCharacter`; 393-394 whiff cue;
  415 `stun.ExeIframeBlocks` (public gate, real iframes only); 442
  `stun.GrantTakeoffIframe`; 698 `stun.ApplyStun` (788-794 layer 1 with
  `systemOrAdmin`, 795 layer 2 window, 854 `damageLanded`, 866 anti-stun
  return, 904 kneeling, 938 the cry); 1017 `stun.ApplyDamage` (1070 gate);
  1256 `stun.Ragdoll` (1266 gate).

### 29.10 Repo notes for the next session

- The S59 harness is NOT in the repo (the owner never commits `tools/`):
  rebuild it from §28.8 or copy it from the Session-59 workspace
  (`scripts/harness_core.luau`, `scripts/harness_services.luau`,
  `scripts/run_s58.py` — now also bundles `Server/game/stunning.luau` —,
  `scripts/tests_s59.luau`, `scripts/apply_s59_stunning.py` +
  `scripts/apply_s59b_stunning.py` = the exact patch chain from `66d2900`).
- `GUIA_INSTALACION_S58.md` stays untracked in the owner's repo (never
  committed); `GUIA_INSTALACION_S59.md` travels in the zip only.

## 30. SESSION 60 (2026-12-30) — S60: STAND SYSTEM REWORK (panel · owner-only · The World total · KC "nota falsa" · GER counter + full rewind · Sticky Chaos v2)

### 30.1 Owner request (Spanish, one long message)

The stand system is foreign to TD (admin + whoever is assigned a power). (1) QoL
rework of the stand panels; (2) only Amy (the current owner) may control it;
(3) fix some powers, e.g. the 4th stand (Sticky Chaos portals) that may not
work well on Android and is "not very precise"; (4) The World must freeze
EVERYTHING — projectiles, sounds (not the music), effects — and the match
time; when the owner is the EXE she must not be immune by default — she
chooses in the same GUI whether she wants to be frozen; (5) King Crimson
"nota falsa": during the erased time the hits Amy receives are shown (her
bar drops even to 0, the ghost falls and stays still) but nothing real
happens, and when time returns everything is back; (6) GER stays the same
but the counter now DAMAGES (the damage the attack was going to inflict,
ignoring anti-stun and i-frames) and gains the full GER: rewinds every
action in a time window for the whole match (time, actions, effects,
cooldowns — 15 → 16 → … → 20), configurable and usable manually.

### 30.2 Answers the owner gave to my 4 questions (AskUserQuestion)

- KC: "Ilusión total, nada real" (nothing real enters; the illusion shows the opposite; at the end everything returns).
- GER full rewind by default: positions + health bars + cooldowns + stuns & projectiles (all switchable in the panel; seconds 1..10, default 5).
- GER counter damage: REFLECT the EXE's attack (minimum 15) — configurable (REFLEJO / FIJO in the panel).
- The World when the owner is the EXE: frozen by default ("Sí, congelarme"), switchable in the panel.

### 30.3 What existed (investigation)

Two parallel paths, copy-pasted freeze code: (a) the SHARED stands
(`StandShareSystem.server.luau`: TheWorld 75 s CD / 8 s, KingCrimson 60 / 8,
GER 50 / 15, StickyChaos 45 / 15; control gate `isAmy = Name == "AmyRose_Dm0"
OR char:GetAttribute("IsAmyPrime")`; a global registry DataStore +
MessagingService sync) and (b) Amy Prime's OWN powers (`TheWorldSystem` 13 s /
20 s CD with the U key and `IsTimeStopCaster`, `KingCrimsonServer` 12 s with
T / Y keys and Epitaph, `RequiemSystem` with G / H / J keys and the protected
target menu). Clients: `AmyStandManagerGUI` (K key only, fixed 450×380 px,
mouse-only drag), `SharedStandReceiver` (the stand slot, V key / tap),
`TheWorldClient` (bubble, color correction, ZaWarudo sounds), `KingCrimson.client`
(Epitaph prediction ghosts), `RequiemClient` (GER menu, anime clones).
The old time stop anchored roots, disabled LinearVelocity/BodyVelocity and
paused animation tracks — nothing else (no projectiles moved by scripts, no
sounds, no particles, no timer; the shared path did not even set
`TimeStopped` for the map mechanics). The owner was ALWAYS immune
(`plr.Name == "AmyRose_Dm0"`), even as EXE.

### 30.4 The S60 design

- **NEW `Server/game/misc/StandPowers.luau`** (ModuleScript, 825 lines) — the
  shared engine both paths call:
  - Owner + options: `isOwner` (UserId 9052988857 / AmyRose_Dm0). 15 options
    (`OPTION_META`, 55) stored as `ReplicatedStorage` attributes
    `StandOpt_<name>` (the panel reads them with no remote; every server
    agrees) and saved in the stand registry store under the key `_Options`.
  - The World (total freeze): `timeStop(caster, char, duration)` (411) sets
    `TimeStopped`, stops the match timer (`ingameTimer.StandTimeStopped`),
    samples anchored parts during the 1 s cast, then `freezeWorld` (254):
    characters (root anchored, animation tracks at speed 0, velocity objects
    off, **`TimeStopFrozen` mark**), physics projectiles (anchored), script-
    moved parts that moved during the cast second (pinned every Heartbeat),
    sounds (`Pause`, except music = `SoundService.mainSounds.*` and
    `Super_Amy_Theme` unless `StopMusic`, except ZaWarudo sounds and the
    caster's), particle emitters (disabled), stuns alive at the freeze
    (`stun.FreezeStunTimers`), plus hooks for things born during the stop.
    `resumeTime` (356) undoes everything, `ReleaseStunTimers`, and a
    generation counter makes the timers of one stop unable to cut the next.
    `isImmuneToTimeStop` (174): caster, other The World holders, Amy Prime,
    carried Amy — and the owner: survivor = immune, EXE/minion = frozen
    unless `FreezeOwnerAsExe` is off.
  - King Crimson "nota falsa": `startPhantom(player, decoy)` (558) tags the
    character `KCPhantom`; `stunning.PhantomHit` (521) is the engine hook;
    `registerHit` (501) lowers the SHOWN bar by the hit, replicates hit
    particles at the ghost and, at 0, `fallPhantom` (484) lays the decoy down
    and freezes its pose; `probePhantoms` (527) registers a phantom hit when
    an aggressive EXE (the GER tag list) attacks within 6.5 studs of the ghost
    (one per EXE per 0.6 s, 15 shown damage); `stopPhantom` (573) adds back
    exactly what the illusion subtracted.
  - GER: `counterDamage` (632) = reflect (`exeAttackDamage` 609: grab tags 25,
    boost instances 20, else 15; minimum 15) or the fixed panel number;
    `requiemStun` (625) = `ApplyStun(…, { key = "Requiem", value = dmg })` →
    pierces anti-stun and real i-frames; `rewind(seconds, config)` (737)
    restores from the recorder (0.1 s snapshots, 10 s window, 673):
    positions (`PivotTo` + `acTpGrace`), health (not for downed/dead players,
    the phantom's REAL value), stuns (`stun.RestoreStun`), cooldowns (value
    restored / re-created / removed if born after the point), unanchored
    objects (CFrames restored, objects first seen after the point destroyed),
    and fires `RequiemAction` "PlayRewind" (EXEs) + "FullRewind" (all).
- **`Server/game/stunning.luau`** (engine): `"Requiem"` key passes the
  anti-stun exceptions and the real-i-frame layer (326, 820); keyed numeric
  damage `{ key, value }`; phantom hook in `ApplyStun` / `ApplyDamage` /
  `Ragdoll` (798, 1103, 1386) → `true, "phantom"` with nothing real; a frozen
  attacker (`TimeStopFrozen`) lands nothing (816); `GetStunTimeLeft` (1206),
  `RestoreStun` (1214, no damage, no cry, no anti-stun window on removal),
  `FreezeStunTimers` / `ReleaseStunTimers` (1247 / 1267).
- **`StandShareSystem.server.luau`**: control = `StandPowers.isOwner` (471,
  986; Studio still open for the owner's tests); actions `SetOption` (555) and
  `FullRewind` (580: GER holders while `GER_Active`); The World →
  `timeStop` (615) and keeps firing the client "Stop"/"Resume" events; KC →
  `startPhantom` (695), the pose replay stops when the ghost has fallen (726),
  `stopPhantom` at the end (127); GER counter → optional rewind FIRST, then
  the reflected stun (338–342); Sticky Chaos v2 (792–832): ally → wall (a
  ray through the wall puts portal B on the other side) → A→B → random.
- **Prime path**: `TheWorldSystem` → `timeStop` / `resumeTimeNow` (its own
  frozen-data copy removed); `KingCrimsonServer` → phantom;
  `RequiemSystem` → counter through `requiemStun` (6 s) and `ManualRequiem`
  also does the full rewind when `GerFullManual` (default on).
- **Owner files (tiny)**: `rounds.luau` 395 (the timer also waits on
  `StandTimeStopped`), `cooldowns.luau` 47–51 (cooldowns do not tick while
  `TimeStopped`), `downed.server.luau` 541 (`onHealthChanged` ignores a
  `KCPhantom` character: the illusion bar can never really down or kill).
- **Clients**: `AmyStandManagerGUI` REWRITTEN (675 lines): K or the "STANDS"
  button (mobile / touch / gamepad), auto-scale, mouse + touch drag, tabs
  STANDS (players, stand cards with QUITAR / CD, recall) and OPCIONES (every
  option with a toggle / choice / stepper, driven by the attributes), GER
  "RETROCEDER AHORA" button, 0.5 s refresh only while open; `SharedStandReceiver`
  second tap on GER = `FullRewind`; `TheWorldClient` pauses client-local
  sounds during the stop (same exemptions); `RequiemClient` handles
  `FullRewind` with the "RETURN TO ZERO −N s" flash.

### 30.5 Verification

- `luau-compile` on all 13 code files; `luau-analyze` (normalized message
  sets vs the committed versions): no new diagnostics except the expected
  `ImportUnused 'stunning'` in RequiemSystem (its only use moved to the
  engine) and the 6 pre-existing `LocalShadow 'player'` in StandShareSystem
  (same count, shifted lines).
- `tests_s60.luau` (174 checks) on the REAL sources: A owner/options; B who is
  frozen; C total freeze (roots, velocities, animations, sounds, music,
  particles, pinned mover, frozen attacker, late sounds/emitters, held stun,
  resume, music option, timer option, early resume, cooldown pause); D phantom
  (engine hook, probe, falls at 0, stays still, not really downed/dead, bar
  restored, downed.server guard); E counter (reflect/fixed, pierces
  anti-stun and real i-frames) + full rewind (positions, bars, cooldowns,
  stun undone, new object destroyed, grace, config override); F the real
  StandShareSystem (owner-only control, The World, KC phantom + restore, GER
  manual rewind, Sticky Chaos wall mode); G the three Prime scripts; H the
  four client scripts (load, K opens, tab, toggle reaches the server, gate,
  client sounds pause/resume, FullRewind flash, GER second tap).
- Old tree (`fcbe43b`): the bench stops at the missing engine (proof run).
- Regression: S59 89/89, S58 193/193, speed 22/22.
- Mock additions this session: Sound methods, ParticleEmitter props +
  `Emit`, DataStoreService / MessagingService, shared `_G`, `IsAncestorOf`,
  GUI classes (permissive), GUI button signals, RenderStepped / InputChanged,
  RemoteFunction, enum fallback, `UDim2.fromOffset`, Clone fixed to
  `H.newInst`, `H.frames` for Heartbeat-driven code (`H.step` runs tasks only).

### 30.6 Studio checklist (owner)

1. Create the ModuleScript `StandPowers` under `ServerScriptService` > `game`
   > `misc` (same folder as the stand scripts) and paste the file.
2. Replace the other 12 files (guide `GUIA_INSTALACION_S60.md`).
3. K (PC) or the "STANDS" button (mobile): tabs STANDS / OPCIONES; a Prime
   status holder can no longer lend / revoke.
4. The World (U as Prime, or the slot V as the holder): EXEs and survivors
   freeze, projectiles stay, sounds pause, music continues, the round clock
   stops; as EXE you freeze too (OPCIONES → "Congelarme cuando soy EXE").
5. King Crimson: hit Amy during the erase → her bar drops on every screen,
   the ghost falls at 0 and stays still, nobody is really downed, the bar
   comes back when it ends.
6. GER: an EXE attack near Amy → the EXE is rewound, stunned and damaged even
   inside its anti-stun window; tap the slot again → the match rewinds.

### 30.7 Assumptions / limitations

- Script-moved projectiles are pinned in place; their own lifetime timers keep
  running, so some may vanish during a long stop. Tweens cannot be paused.
- Client hitboxes still skip `iframes` targets, so the phantom hits come from
  the server probe (15 shown damage) and from server damage sources (their
  real amount); the attacker's client shows the replicated particles and bar.
- The full rewind does not resurrect: dead or downed players keep their state.
- `RequiemSystem` still requires `stunning` although it no longer calls it
  (load order kept).
- The GUI mock is permissive: property typos in the panel would only surface
  in Studio.

### 30.8 Line index (machine-checked)

- `StandPowers.luau` (825): 50 `isOwner`; 55 `OPTION_META`; 116 `getOption`;
  122 `setOption`; 152 `isMusic`; 174 `isImmuneToTimeStop`; 226 `pauseSound`;
  236 `disableEmitter`; 254 `freezeWorld`; 356 `resumeTime`; 411 `timeStop`;
  450 `resumeTimeNow`; 463–466 phantom constants; 484 `fallPhantom`; 501
  `registerHit`; 521 `stunning.PhantomHit`; 527 `probePhantoms`; 558
  `startPhantom`; 573 `stopPhantom`; 597 `getCounterDamage`; 609
  `exeAttackDamage`; 625 `requiemStun`; 632 `counterDamage`; 673
  `recordHistory`; 708 `restoreCooldowns`; 737 `rewind`.
- `StandShareSystem.server.luau` (1012): 127, 338–342, 471, 555, 580, 615,
  695, 726, 792–832, 986 (see 30.4).
- `stunning.luau`: 326, 798, 816, 820, 1103, 1206, 1214, 1247, 1267, 1282, 1386.
- `rounds.luau` 395–398 · `cooldowns.luau` 47–51 · `downed.server.luau` 541.
- Harness + patches: `scripts/tests_s60.luau`, `scripts/apply_s60_stunning.py`,
  `scripts/apply_s60_share.py`, `scripts/apply_s60_prime.py {tw,kc,ger}`.

## 31. SESSION 61 (2026-12-30) — S61: STAND FIXES (4 owner reports after testing S60)

### 31.1 The owner's report (Spanish) and the root causes

1. **"El clon deberia ser creible: soltar sangre y tener iframe como la jugadora
   normal (aunque un poco mas corta)"** — the ghost's hits must look real.
   CAUSE: the phantom fired `regularHitParticles` (the FX used on EXE hits),
   not `bloodyHitParticles` (the blood FX `hitReg` uses on survivor hits), and
   no hurt sound; hits could spam every 0.6 s. FIX: every phantom hit now
   replicates `bloodyHitParticles` at the ghost + plays the ghost rig's own
   `hit` sound (random pitch), and the phantom respects a hit-iframe window
   (`PHANTOM_HIT_IFRAME = 4`, a bit shorter than the ~7 s a real hit survivor
   gets — during the window nothing is painted, exactly like a real iframed
   player). Shown damage per hit: `PHANTOM_HIT_DAMAGE = 35` (3 hits = bar 0).
2. **"El clon debe ser manejada por servidor ya que suele ir un poco lageada"** —
   the ghost looked laggy. CAUSE: both King Crimson paths (shared + Prime)
   captured the pose of EVERY part every Heartbeat and rewrote every part's
   CFrame of the decoy: 60 writes/s per part replicated to every client. FIX:
   NEW `startGhostMirror` in StandPowers — server-driven (as the owner wants)
   but at 30 Hz, painting the FULL pose once and after that ONLY the parts
   that moved (0.02 studs epsilon; a still character replicates nothing), with
   the source→decoy part pairs resolved once and cached. Both KC paths now call
   `StandPowers.startPhantom(player, decoy, delay)` (shared 1.5 s / Prime
   2.5 s) and their own pose loops + capture helpers are GONE. The mirror
   holds the pose when the ghost has fallen (`isHeld` callback) and is
   stopped by `stopPhantom`.
3. **"Cuando la vida llega a 0 en el marcador... mata a amy directamente"** —
   the illusion killed her. CAUSES: (a) the fake bar writes 0 to the SHARED
   `displayPlayers.<p>.health` NumberValue, and the only system that kills on
   0 is `downed.server.luau` (`onHealthChanged` → downed/death); the S60 guard
   existed in `onHealthChanged` but the owner's game clearly ran the OLD file
   (downed.server.luau is REQUIRED — file 5 of the guide). FIX: the guard is
   now in BOTH entry points (`onHealthChanged` 553 and `handlePlayerDeath`
   295) and the guide screams it. (b) a real accounting bug: `data.fake`
   miscalculated (subtract-then-add cancelled out) so `stopPhantom` restored
   NOTHING — the bar stayed painted at its fake value, which ALSO fed the
   death report. `data.fake` now accumulates exactly what the bar dropped.
   (c) the death cue: at fake 0 the ghost falls and bleeds (double
   `bloodyHitParticles` + one more after 0.35 s) and the rig's `hit` sound
   plays low and loud (PlaybackSpeed 0.65) — "el ruido como que si hubiera
   muerto".
4. **"El tiempo de GER no rebobina hacia atras ni los enfriamientos ni nada"** —
   the rewind did nothing. CAUSE: `cooldownModule()` used
   `ServerScriptService:WaitForChild("Server")...` but the REAL game layout is
   `ServerScriptService.modules` (that is how dante/amy/blaze require it) —
   `WaitForChild` blocked FOREVER inside the pcall, so `rewind` hung on the
   first player's cooldown restore: no cooldowns, no objects, no client FX.
   My S60 bench passed because the TEST WORLD had created the wrong folder
   (`Server/`) that matched the wrong path — a test-world artifact that hid
   the bug (the same lesson as S60-I: make the tree match the REAL layout).
   FIX: `FindFirstChild("modules")` with a fallback and a cache, never
   blocking; the test tree now uses the real layout. Also: `GerFullOnCounter`
   now defaults ON (the owner expects the Return to Zero to rewind the match),
   and the manual `FullRewind` also works for Amy Prime (her own GER), not
   only for the shared stand.

### 31.2 Files changed (S61)

- `Server/game/misc/StandPowers.luau` (993): constants 463–469;
  `phantomHitEffects` 491; `fallPhantom` 516 (death cue); `registerHit` 540
  (iframe window + accounting); mirror `GHOST_MIRROR_*` 567–619;
  `startPhantom` 712 (owns the mirror); `stopPhantom` 731;
  `cooldownModule` 801 (real path, non-blocking, cached); `rewind` 905.
- `Server/game/misc/StandShareSystem.server.luau`: `startPhantom(…, KC_DELAY)`
  654 (the old pose loop and capture helpers removed); `FullRewind` for Prime
  too 534.
- `Server/game/misc/KingCrimsonServer.server.luau`: `startPhantom(…,
  DELAY_TIME)` 220; its `capturePoseServer`/`applyPoseServer` and the pose
  loop removed.
- `Server/game/misc/downed.server.luau`: KCPhantom guard in `onHealthChanged`
  (553) AND `handlePlayerDeath` (295).
- `StarterGui/client/AmyStandManagerGUI.client.luau`: the "GER · RETROCEDER
  AHORA" button now also shows for Amy Prime.

### 31.3 Verification (S61)

- `tests_s60.luau` extended to 182 checks: the phantom section now checks the
  blood FX, the 4 s iframe window (a second hit paints nothing, like a real
  iframed player), the death cue, the double guard in downed.server, the
  accounting restore, and the ghost mirror (follows with the delay, silent when
  still, holds when fallen); section I checks the real cooldown path, the
  Prime full rewind and the counter's new default.
- Regression: S59 89/89, S58 193/193, speed 22/22. Old tree fails at the
  missing engine (proof run).
- `luau-compile` OK on every file; `luau-analyze` normalized diff vs HEAD: only
  the expected `ImportUnused`/`LocalShadow` style notes that S60 already
  introduced (documented in §30.5).
- Still not testable here: the real look of the blood on each client, the
  ghost's smoothness in a live server, the death-cue volume.

## 32. SESSION 62 (2026-12-30) — S62: THE ILLUSION DOWNS AMY ON HER OWN SCREEN (client side)

### 32.1 The owner's report and the real cause

"Amy (last survivor standing) enters the DOWNED state when the fake bar
reaches 0. It killed a CLONE, not the real Amy — her life should be safe."

The S61 install was complete and correct (her commit `85b0530` = my S61
byte-identical), so the server-side guards were in place — and the round did
not end and she did not die. What happened is the **CLIENT-side downed
system**: `StarterGui/client/downed.luau` listens to the LOCAL player's
`displayPlayers.<me>.health` and, at 0, sets `isDowned` on her own stats
folder — her own client puts her in the downed state (crawl, camera, HUD) no
matter what the server says. Server guards can never stop that.

### 32.2 The fix — the illusion mark travels with the scoreboard

- `StandPowers.startPhantom` now ALSO sets
  `displayPlayers.<player>:SetAttribute("KCPhantom", true)` — an attribute on
  the displayer folder, replicated to every client, so any listener of that
  scoreboard can tell an illusion from a real value.
- `StarterGui/client/downed.luau` (minified, one guard added at the top of its
  `checkStats`): if `health.Parent:GetAttribute("KCPhantom") == true` → return:
  **her own client never downs her while the illusion runs**. When the erase
  ends, `stopPhantom` clears the mark BEFORE restoring the bar, so the value
  change arrives as a clean normal change (and any real downed state
  recovers).
- `StarterGui/client/secondary/bloodPool.luau`: at health 0 + blood > 0 the
  client paints a blood pool under the player's REAL character — for a
  phantom that both looks wrong AND leaks where the invisible Amy really is.
  The same mark now skips the pool (the ghost already bleeds via the S61 FX).
- `Server/game/misc/downed.server.luau`: the third entry point
  (`handlePlayerDowned`) is now guarded too — all three are
  (onHealthChanged, handlePlayerDowned, handlePlayerDeath).
- Why the round never ended (verified): `rounds.luau` 334–343 marks a player
  dead only at health ≤ 0 AND blood ≤ 0; the illusion never touches blood,
  so the last-survivor check keeps her alive.

### 32.3 Files (S62) and verification

- `Server/game/misc/StandPowers.luau` (+ mark in startPhantom, order in
  stopPhantom), `StarterGui/client/downed.luau` (+guard),
  `StarterGui/client/secondary/bloodPool.luau` (+guard),
  `Server/game/misc/downed.server.luau` (+3rd guard).
- `tests_s60.luau` section J (196 checks total): the mark appears on the
  marker folder, the illusion at 0 leaves Amy without downed/dead tags and
  without isDowned/isDead on the displayer, the mark is cleared BEFORE the
  restored value reaches the clients, and the three static guards (both
  minified clients + the server) are in place. Regressions: S59 89/89,
  S58 193/193, speed 22/22.
- Not testable here: the minified clients do not run in the mock (their
  guards are static checks + careful compile); the real proof is in Studio —
  being the last survivor, take the fake bar to 0 with King Crimson: Amy must
  stay standing, the ghost fallen.

## 33. SESSION 63 (2026-12-30) — S63: THE ROUND ENDED AT THE ILLUSION'S 0 (rounds.luau)

### 33.1 The owner's report and the cause

"The round ends the moment the clone's life reaches 0 — even though I respawn
afterwards. I guess the round system thinks there are no survivors left."

EXACTLY RIGHT. `Server/game/rounds.luau` 334–343 (the round-end loop) has the
"Verificación absoluta": a player counts as dead when `health <= 0 AND
blood <= 0`, and then it TAGS the character dead — which also triggers the
respawn the owner saw. A fresh survivor's `blood` value is **0** (morphs.server
line 161: `blood.Value = 0`; blood only fills when they get downed), so the
phantom's fake health 0 + fresh blood 0 satisfied the condition: last survivor
→ `hasSurvivor = false` → round over + Amy really tagged dead. My S62 claim
"blood stays > 0 so the round cannot end" was wrong — I even had the evidence
in morphs.server and never checked the starting value.

### 33.2 The fix

One condition in `rounds.luau`: the absolute check now skips a displayer
marked as an illusion:

```lua
if hp and blood and hp.Value <= 0 and blood.Value <= 0
        and disp:GetAttribute("KCPhantom") ~= true then
```

The `KCPhantom` mark (S62) is set on `displayPlayers.<player>` while the King
Crimson illusion runs — the same mark the client downed/blood-pool systems
already honour. With it, the fake 0 never tags her dead, never ends the
round, and the character never "respawns" out of the erase.

### 33.3 Verification

- `tests_s60.luau` section K (203 checks total): reproduces the exact trap —
  a fresh phantom (blood 0) whose illusion bar reaches 0: no dead tag, the
  mark is visible to the round check, the bar restores afterwards; plus the
  static checks that `rounds.luau` guards its absolute check with the mark
  (the round script is too big to load in the mock).
- Regressions: S59 89/89, S58 193/193, speed 22/22.
- Full illusion map after S63: server downed (3 entries) + round end + client
  downed + client blood pool — all honour the mark; the displayer's
  isDowned/isDead are never set; the revive/finish prompts need the real
  `downed` tag, which is never given; the round needs health 0 AND blood 0
  and now also ignores the illusion.
## 34. SESSION 64 (2026-12-30) — S64: GER — THE SPINDASH + "ATTACKS IGNORE GER'S IMMUNE STATE"

### 34.1 The owner's report (Spanish) and what it meant

"Hay errores en el apartado de Ger el spindash y creo que algunos ataques
ignoran el estado Inmune de Ger y le hacen daño a Amy aún a pesar de tener
Ger activada y protegiéndola." Two complaints: (a) GER misbehaves against the
EXE's spindash, (b) with GER active some attacks still damage Amy (or the
player she protects). Golden rules reconfirmed in the same message.

### 34.2 Investigation (what GER is made of — verified lines at HEAD `6671702`)

- Two GER paths share one detector. **Prime path** `RequiemSystem.server.luau`
  (Amy Prime's own GER: G toggle, H manual Return to Zero, J menu, protected
  target). **Shared path** `StandShareSystem.server.luau` (the "GER" stand
  lent through the registry: 15 s window, `GER_Active`, one-shot counter).
  Both decide "aggressive EXE" with `AGGRESSIVE_TAGS = {canHit, charging,
  spindash, slashing, flying, pushing, grabbing, canGrab, canGrabPunch,
  ChargeChokeActive, chokeGrabbing}` PLUS a physics check for
  `spindashBoost/chargeBoost/slashBoost/pushBoost/attackBoost` inside the EXE's
  HumanoidRootPart, 25 studs around the protected character.
- **The spindash never reaches the server.** `StarterGui/client/abilities/
  abilityBasics/sonicexe/spindash.luau` creates the `spindashBoost`
  LinearVelocity in a LocalScript (client-only instance: the server's
  `FindFirstChild("spindashBoost")` is always nil), and NO script ever set the
  `spindash` tag (`grep AddTag("spindash")` → 0 hits in the whole repo; the
  tag was listed by GER, by `beingChased` and by `stunning.ABILITY_TAGS_TO_CANCEL`
  — all dead entries). The only server trace of a spindash is
  `others.spindash` (`isSpindashing[player]`, hitbox `CanTouch`). So a
  spindashing EXE was "aggressive" only if a previous M1 had left `canHit`
  (2 s) on him. The engine even lists `spindashBoost` in `PHYSICS_TO_DESTROY`
  — it never finds it either.
- **Immunity = two shared tags.** Both paths did `char:AddTag("iframes");
  char:AddTag("invincibility")` ONCE and removed them on end. But those tags
  are the TD's generic i-frame tags and MANY systems remove them
  unconditionally when their own window ends: `amy.luau` amyBoost (20 s,
  659-660), `cancelAmyBoost`, hammer spin end (843), counter (992), throw
  (1176-1177), ...; `hitReg.server.luau` 637-668 (the 7 s hit window);
  `downed.server.luau` 505-543; `revives.luau` 157-175; `KingCrimsonServer`
  53-54; `StandShareSystem` 90-91/142-143/245-246/710-711; `others.luau`
  2800-2801; sonic/rouge/shadow/knuckles/blaze/cream/metalsonic/thief
  abilities (their own windows). Any of them leaves Amy unprotected while the
  server still has `requiemActive = true`.
- **The engine only protects EXEs.** `stunning.ApplyStun` / `ApplyDamage` /
  `Ragdoll` check real i-frames through `exeHasRealIframes` (requires the
  `exe` tag). A survivor with the tags is protected ONLY where each ability
  handler checks the tags itself (hitReg 695 melee, others.luau spindash 729,
  chargeChoke 983, trap 2360, Kolossos charge 2635, decoyAI). Every
  `ApplyStun`/`ApplyDamage` call from an EXE ability lands on her.
- **Lifecycle holes (Prime path).** `requiemActive` survived the round
  (roundEnded only cleared the history); the new character never got the tags
  (and the client kept `isAutoActive = true`); with the owner as EXE in the
  next round the loop would rewind HER (dist 0, `canHit`); a respawn lost the
  shield; the protected target was only a tag holder; `sparedPlayer` was an
  undefined global (dead code); `ExecuteReturnToZero` was a global function;
  `require(gameFolder:WaitForChild("others"))` pointed at a module that does
  not exist (`Server/game/others.luau` is absent — the real one is
  `game/abilities/others.luau`) → the invisible-EXE branch hung forever.
- Counter loop: `exeHistory[player] = nil` after a rewind, but the history
  re-records 0.1 s later; an EXE still tagged aggressive could be re-anchored
  and re-stunned every 0.1 s.
- Reflected damage was computed AFTER stripping the attack tags → always the
  15 minimum.

### 34.3 The S64 fix (7 code files, no new instances)

- **`Server/game/misc/StandPowers.luau`** (1121 lines) — new GER shield API:
  - `GER_SHIELD_ATTRIBUTE = "GERShield"` (834).
  - `isGerShielded(entity)` (850): attribute on the character (Player or
    Model) and the character still in the DataModel.
  - `applyGerShield(entity)` (877): sets the attribute, adds `iframes` +
    `invincibility` (so client hitboxes keep filtering her) remembering which
    ones GER OWNS, and starts the **guardian**: a `GetInstanceRemovedSignal`
    listener per tag that re-adds the tag in the same instant another system
    removes it; a `character.AncestryChanged` listener disconnects everything
    when the character leaves the DataModel. Calling it again on the same
    character does not duplicate guardians.
  - `clearGerShield(entity)` (905): disconnects the guardian first, clears
    the attribute and removes ONLY the tags GER added (a tag another ability
    had before GER stays).
  - `EXE_ATTACK_DAMAGE.spindash = 20` (781) so the counter reflects the
    spindash instead of the 15 minimum.
- **`Server/game/stunning.luau`** (1481): `gerShieldBlocks(character,
  sourceChar, attackKey)` (423, exported as `stun.GerShieldBlocks` 438).
  Gates `ApplyStun` (854, reason `"ger"`), `ApplyDamage` (1146, numeric
  amounts use the synthetic key `"Damage"`), `Ragdoll` (1432). Pass through:
  system stuns (no source and no key — ability endlag), self-inflicted stuns
  (source == own character), `"Requiem"` (time rewind), `"AdminChaos"`.
  The blocked attacker hears the same "miss" cue as the EXE i-frames.
- **`Server/game/abilities/others.luau`** (3126): `others.spindash` adds the
  server tag `spindash` (661); `endSonicSpindash` (217) and the no-HRP early
  return (675) remove it — every end path (stun, cancel, block, counter) goes
  through one of them. The four direct-damage gates read `GERShield` too:
  spindash Touched 744, chargeChoke 998, Tails Doll trap scan 2377, Kolossos
  charge 2652. Side effect (intended by the original lists): `beingChased`
  now also treats a spindashing EXE as aggressive.
- **`Server/game/misc/hitReg.server.luau`** (696): the melee gate also reads
  `GERShield`.
- **`Server/game/misc/RequiemSystem.server.luau`** (344, Prime GER):
  `others()` loader (53: `game.abilities.others`, fallback `game.others`,
  cached); `isProtectable` (64: not exe/minion); `currentProtectedChar` (70:
  the chosen target or Amy Prime); `notifyOwner` (78: `UpdateStatus` to the
  client); `refreshShield` (85: moves/clears the shield through the API);
  `resetRequiem` (109: on roundEnded AND roundStarted — history, cooldowns,
  `requiemActive = false`, shield cleared, client told OFF);
  `CharacterAdded` hooks re-apply the shield on a respawn (116-140);
  `executeReturnToZero(player, manual?)` (142): never against the owner, 2.5 s
  per-EXE cooldown for the AUTOMATIC defense (the manual trigger bypasses
  it), reflected damage read BEFORE stripping the tags, the server-side
  spindash ended through `others.cancelSpindash` when the `spindash` tag was
  present, the invisible branch uses the fixed loader; the Heartbeat loop
  (238) and the remote handler (285) as before minus the dead `sparedPlayer`
  global; `SetProtected` validates the argument (a present Player whose
  character is protectable, or "Revoke"); `PlayerRemoving` (328): a leaving
  target moves the shield to Amy Prime, a leaving owner clears everything.
- **`Server/game/misc/StandShareSystem.server.luau`** (954, shared GER):
  activation 701 → `applyGerShield`; window end 715 and consumed counter 249 →
  `clearGerShield`; `RevokeStandLocal` 142 clears the shield too; the counter
  loop skips `exe == char` (229); reflected damage read before the strip (247).
- **`StarterGui/client/RequiemClient.client.luau`** (423): nil-safe
  `LocalPlayer.Character` on `PlayRewind` (could error during a respawn).

### 34.4 What the owner will see (behaviour)

- Spindash: a spindashing EXE entering the 25-stud radius of the protected
  character triggers the Return to Zero (rewind, 1 s anchor, 6 s stun, 20
  reflected damage, and the match rewind only with the shared stand or the
  manual trigger, as in S60). The EXE's spindash ends on the server; the
  client cancels the ability when the stun lands.
- Immunity: with GER on, nothing from an attacker damages, stuns, knocks down
  or grabs the protected character — not even after Amy uses her own
  abilities (boost, spin, counter) or after a hit window would have ended.
  The "miss" cue plays on the attacker side like a dodge.
- Round flow: GER turns OFF at the end/start of every round (the panel and the
  highlight follow). Respawn inside a round keeps it. A protected player who
  leaves hands the shield to Amy Prime.
- Still passing on purpose: ability endlag (system stuns), Amy's own
  self-stuns, the Requiem counter key, the admin Sticky Chaos.

### 34.5 Verification (rule 6)

- `luau-compile` OK on the 7 files. `luau-analyze` normalized diff vs HEAD:
  only "Unknown type 'Model'/'Player'/'RBXScriptConnection'" notes (Roblox
  types the CLI does not know; the files already had 21-270 of them) and the
  expected disappearance of `ImportUnused 'stunning'` in RequiemSystem.
- **NEW bench** `scripts/s64_harness/` (workspace, not in the zip, not for
  Studio): a Roblox mock for the official Luau CLI 0.680 (`mock.luau`: virtual
  clock scheduler with `task.*`, signals, Instance tree with tags/attributes/
  events, data types, services; `world.luau`: the REAL Studio layout
  `ServerScriptService.game.{stunning,abilities.others,abilities.amy,misc.*,
  modules.cooldowns}` + mock modules for replication/soundEffects/gui/rounds/
  AmyMusicManager/dataStorage; `build.py` embeds the real sources into one
  bundle because the CLI cannot read files; `tests_s64.luau`).
- `tests_s64.luau` = **121 checks on the REAL sources** (stunning,
  StandPowers, cooldowns, tortureState, others, amy, hitReg, RequiemSystem,
  StandShareSystem): A shield API (guardian, ownership, clear, destroy); B
  engine gates + what still passes + S59 EXE i-frames unchanged; C the real
  `amy.amyBoost` 20 s window no longer strips GER; D Prime GER through the
  real remotes + real hitReg melee; D2 spindash tag + Return to Zero +
  reflected 20 + no re-trigger loop; D3 respawn, protected target, round
  reset, owner never rewound, ManualRequiem, invisible branch; E shared GER
  window/counter through `StandShareRemote:UseStand`; F static checks; G
  regressions (anti-stun window, KC phantom, The World, cooldowns).
  Result: **121/121** on the new tree. **Proof run on the untouched HEAD
  (`git worktree`): 46 pass / 37 fail** — exactly the reported bugs (no
  spindash detection, tags stay stripped, Bob damaged while protected,
  owner rewound by her own GER, respawn without shield...).
- Not testable here: the real client cancel of the spindash when the stun
  lands (the EXE's LocalScript runs only in Studio), the real look/sound of
  the blocked hits, Deferred vs Immediate signal timing of the guardian (the
  engine gate covers the gap either way).

### 34.6 Studio checklist (owner)

1. Replace the 7 files (guide `GUIA_INSTALACION_S64.md`). No new instances.
2. As Amy Prime with GER ON (G): let the EXE spindash at you → Return to Zero,
   EXE rewound + stunned, your bar untouched.
3. Use Amy's boost / hammer spin / counter with GER ON → after their windows
   end you still cannot be damaged (an EXE hit shows "miss").
4. Protect another player (J menu) → that player is immune; if they leave,
   you become immune.
5. End a round with GER ON → GER is OFF next round (press G again).

### 34.7 Assumptions / decisions for the owner

- GER now resets at every round start/end (before: the state survived
  broken). If you prefer it to persist across rounds, say so — it is one line.
- The automatic counter has a 2.5 s per-EXE cooldown (anti-loop); the manual
  H trigger ignores it.
- With GER ON, Amy's recoil self-stun when the EXE blocks her counter is also
  blocked (the engine cannot tell it from an external stun). Zero damage
  either way.
- Map hazards keep their own rules (they already check the generic tags,
  which the guardian keeps in place).

### 34.8 Answer to "can all the decompiled TD client code be rewritten into readable code?"

Yes, technically — but not as one blind shot. Facts (machine-counted this
session): 414 `.luau` files / 108,310 lines; **125 files (30%) carry a
decompile header** (`-- Saved by UniversalSynSaveInstance`, `v0/v1/...`
locals, `--[[ Line: N ]]` markers) = **21,575 lines (19%)**, concentrated in
`StarterGui/client` (110 files: abilities 63, indicators 12, secondary 13,
animator 6, selection 2...), `Workspace` (11) and `ReplicatedStorage` (4);
5 of them are 2-line stubs (`Decompiling is disabled`, source lost). The
Server tree (164 files) and `Client/` (11) are already hand-written. A
faithful rewrite means: rename locals by ROLE (the
`DICCIONARIO` comments some files already carry), rebuild control flow the
decompiler flattened, and keep every remote message, attribute and tag name
byte-identical, because server and client must agree. The safe path is
incremental: one system at a time (start with the files touched most often —
the stand clients, then `abilities/shortcuts.luau`), each rewrite shipped with
a bench like the S64 one that runs the OLD and the NEW file against the same
checks, and the owner testing in Studio before the next. A single "rewrite
everything" pass would be unverifiable here (no Studio) and one wrong remote
name breaks a whole ability. Recommendation: do it system by system on
request; the harness built this session is the safety net for it.

## 35. SESSION 65 (2026-12-30) — S65: BLOCK 1 REWRITE OF THE DECOMPILED CLIENT (part 1 of 2, "15% + 15%")

> STATUS: IN PROGRESS while you read this — see §35.x "Per-file results" for what is done.
> Request: "Ok empieza con el 15% osea la parte 1. Adelante." — rewrite the hot half of the
> decompiled client into readable Luau, 1:1 behaviour-preserving, in verified chunks.

### 35.1 True scope (measured, not estimated)
- Decompiled client files (content heuristic: `local v\d+ =` / `function(v\d+` / `l_x_\d+` /
  `--[[ Line: N ]]`, ≥3 hits): **149 files / 31,923 lines** (35% of the client). 23 of them do
  NOT carry the `-- Saved by UniversalSynSaveInstance` header (so a header grep under-counts).
- Block 1 (this session) = the ability framework + the four EXE kits + the root/secondary
  modules that the EXE gameplay touches (~15.7k lines). Block 2 = the remaining kits.
- The `DICCIONARIO` comment blocks inside the decompiled kits are UNRELIABLE (router says
  "v1 = CurrentCamera" but position 15 of setAbilityBasics receives `script`; extras says
  "v15 = Mouse" but it receives hud.secondaryHud). Never map arguments by reading — map them
  at RUNTIME (the twin harness prints typeof/GetFullName of every positional argument).

### 35.2 Verification method (scripts/s64_harness, NOT for Studio — delivered separately)
1. `luau-compile` + `luau-analyze` on every rewritten file.
2. `python3 equivalence.py OLD NEW` — static equivalence: identical multisets of string
   literals, numbers, Enum chains, globals, `.name`/`:name` members; ordered protocol
   sequences (FireServer / BindActionAtPriority / task.delay / TweenInfo.new / AddItem /
   Connect) must be identical.
3. `./twin.sh <unit>` — TWIN RUN: the REAL framework chain (abilities/init → router → kit →
   its modules → real shortcuts/extras/dataStorage/mobileButtons/screenEffects) runs twice in
   separate processes with the SAME stimulus (virtual clock): OLD = git HEAD worktree,
   NEW = working tree. Every observable effect is traced (property writes, parents, calls,
   remote fires with arguments, binds, tweens, delays, debris, attributes) and diffed.
   `TWIN PASS` = byte-identical traces. The sonicexe unit produces ~6,400 trace lines and
   exercises the full server protocol of all 6 abilities (attack/cancelAttack, chargeChoke,
   invisibility/visible, decoy, teleport, spindash/cancelSpindash/playSpindashSound).
4. S64 regression suites must stay green (tests_s64 121/121, smoke 28/28).

### 35.3 Twin harness — units and commands (scripts/s64_harness)
- `TAG=<name> ./twin.sh <unit>` → `TWIN PASS` = byte-identical traces. Units: `sonicexe` (6.6k lines),
  `kolossos`, `tailsdoll`, `amy` (ability kits through the real framework), `root_downed`, `root_revive`
  (root client modules; spec file `twin/units/root_*.luau` carries `world = "amy"`, a `setup(T)` that
  calls the real setter with the entry's argument order, and a `stimulus(T)`).
- `COV=1 TAG=<name> ./twin.sh <unit>` → per-file line coverage in `/tmp/s65/<unit>.<tag>.cov.txt`.
- `TAG=<name> ./check.sh <repo-relative-file> <units...>` = compile + analyze + equivalence + twin.
- `REWRITE_GUIDE.md` = the rewrite rules every file must follow (zero-difference static equivalence;
  literals and repeated expressions stay at every use site; only names/structure/comments change).
- World facts discovered while building it (all needed for the kits to run): `remotes.abilities` is
  arg 24 of setAbilities (NOT the abilities ScreenGui); `CurrentCamera.CameraSubject` must be the
  Humanoid or no ability fires; the HUD `abilityTemplate` carries attributes `enabled=true`,
  `active=false` (clones inherit them); slots are created by `createAbility` (never pre-mount them);
  real `mobileButtons` clones `templateButton` and names the clone after the ability; the sounds the
  kits play are children of `PlayerGui.soundEffects` (auto-provisioned from `x.<name>:Play(` literals);
  `hud.muffled` is a SoundGroup; `Lighting.colorCorrection`/`blur`; `debugMode` (ReplicatedStorage.
  settingsDisplay) acts as "round active"; `Humanoid.FloorMaterial`, rig `RootAttachment`s,
  `torso.grabPart`, `hud.secondaryHud.{bind,hintText,...}`.
- Mock fixes (mock.luau): `IsPlaying` is a read-only property; `Stop` on a stopped track is a no-op;
  `Play` finishes a non-looped track after Length/speed and fires `Stopped`; `Stepped` fires every
  frame; ValueBase defaults (0 / "" / false); Camera defaults (CFrame…); `HapticService`; string
  KeyCodes are cast; internal `_fields` bypass the property machinery (this removed an O(n²) parent
  lookup — `inst._parent` fell through to `FindFirstChild` which sorts all siblings).
- S64 regressions stay green after every mock change (tests_s64 121/121, smoke 28/28).

### 35.4 Per-file results (Block 1)
| file | status | verification |
|---|---|---|
| abilityBasics/sonicexe/decoy.luau | REWRITTEN (32 → 45 lines) | EQUIVALENT, TWIN PASS sonicexe, 81% lines covered |
| sonicexe/{init,invisibility,chargeChoke,teleport,attack,spindash} | REWRITTEN (1,001 → 1,109 lines) | EQUIVALENT ×6, TWIN PASS sonicexe (6,615 lines), coverage 44–100% |
| kolossos/{init,laugh,indicator,block,attack,charge,grab} | REWRITTEN (1,241 → 1,527 lines) | EQUIVALENT ×7, TWIN PASS kolossos (1,408 lines), coverage 27–100% |
| tailsdoll/{init,trap,torture,laugh,indicator,slash,fly,attack} | REWRITTEN (764 → 913 lines) | EQUIVALENT ×8, TWIN PASS tailsdoll (3,136 lines), coverage 16–100% |
| amy/{init,hammerSpin,roll,hammerCounter,amyBoost,hammerAttack,hammerThrow} | REWRITTEN (1,377 → 1,564 lines) | EQUIVALENT ×7, TWIN PASS amy (815 lines), coverage 0–88% (hammerCounter is never loaded by the game) |
| abilities/{extras,shortcuts,init}, abilityBasics/init (framework) | REWRITTEN (1,819 → 2,014 lines) | EQUIVALENT ×4, TWIN PASS on ALL FOUR kit units, coverage: extras 21%, router 23%, shortcuts 7%, abilities/init 37% |
| root clients downed/revive/continue/mobileButtons, healthbars/*, secondary/* | NOT STARTED | root units for downed/revive exist; continue/healthbars/secondary units still to build |

### 35.5 Findings worth knowing (behaviour, not bugs to fix silently)
- `StarterGui/client/revive.luau`: `checkForDownedTargets` (old line 157) and `setAttribute` (old
  line 67) are assigned to a discarded local and NEVER called in the decompiled file — the revive
  prompt scan is dead code in the current build. A rewrite must keep it dead (1:1); enabling it is
  a behaviour change the owner must request explicitly.
- `amy/hammerThrow.luau` carries `--!nocheck` (type checking off for that file; lints stay on)
  and `amy/hammerCounter.luau` lost its `--!strict`: both ORIGINALS report forward-reference
  type errors that cannot be silenced otherwise. No runtime effect either way.
- Some `vN` names are still present in the kolossos/tailsdoll/sonicexe/amy/framework files (callback params and
  FireServer arguments): the FIRST version of equivalence.py compared those identifier names,
  so the agents kept them. The checker was fixed afterwards (last parameter registered, locals
  normalised, string literals untouched) and all 26 files re-checked EQUIVALENT — the names can be
  cleaned in a cosmetic pass with no behavioural risk; re-run check.sh afterwards.
- Twin coverage is LOW for the framework: `shortcuts.luau` 7%, `extras.luau` 21%, router 23% of
  lines execute in the four kit units. Everything else in those files is backed by the static
  equivalence only (other characters' branches, most cooldown handlers).
- `luau-analyze` reports `Type false cannot be compared with true` on kolossos/attack and
  tailsdoll/attack (analyzer narrowing quirk on the original condition; the agents reported the
  originals show it too). sonicexe/attack and the framework avoid it with a same-value alias.
- The decompiler's `v0` parameter is a phantom "self" slot: inside `v0.foo = function(v0, v1, ...)`
  `v0` is nil and `v1` is the first real argument — every kit file must be mapped at runtime.

### 35.6 Next steps (resume here)
1. DONE: 33 ability files rewritten + re-verified by the main session. Cosmetic pass left: rename the
   remaining `vN` identifiers now that equivalence.py is rename-agnostic, then re-run check.sh.
2. Build root units for continue / healthbars / secondary modules (dev copy in /tmp/s65/hdev has a
  partially extended clientworld for `continue` — NOT synced to the main harness, verify first).
3. Rewrite those modules, update this table, zip only the changed files + CACHE.md + LEARNING.md.
4. In-game smoke test recommended before relying on it: one round each with Sonic.exe, Kolossos,
   Tails Doll and Amy (the twin harness covers 7–37% of the framework lines).

## 36. SESSION 66 (2026-12-30) — S66: BLOCK 1 REWRITE, PART 2 (root · healthbars · secondary)

### 36.1 Scope and result
- Repo fetched (rule 1): HEAD `391cc3f` = S65 installed (33 files byte-identical to the S65 zip). Baseline for this session.
- 22 decompiled files rewritten in place, 1:1 behaviour, no `vN`/`l_x_N`/`--[[ Line:` left:
  `StarterGui/client/{downed,revive,continue,mobileButtons}.luau`,
  `healthbars/{chase,shortcuts,healthbarShortcuts}.luau` (`init.luau` is hand-written, untouched),
  `secondary/{ladders,panic,reactors,mechanics,objects,playerList}.luau`,
  `secondary/texts/{init,objectives,shortcuts}.luau`, `secondary/headRotation/{init,shortcuts}.luau`,
  `secondary/clientReplication/{shortcuts,screenEffects,replication,unreliableReplication}.luau`
  (`init.luau` hand-written, untouched). Block 1 (35.1) is now complete: 55 files.
- Block 2 (still decompiled, ~17k lines): kits blaze/cream/eggman/knuckles/metalsonic/rouge/sally/sallytrue/shadow/silver/tails,
  `animator/*`, `buttons/*`, `indicators/*`, `enviroment/*`, `selection/*`, `default.luau`, `init.client.luau`.

### 36.2 Verification (rule 6) — what was and was NOT done
- `luau-compile` OK on all 22. `luau-analyze`: no new "Unknown global" (agents, normalized by kind+message).
- Static equivalence (`scripts/equivalence.py`, rebuilt this session: STRICT = locals numbered per function,
  LOOSE = locals ignored): EQUIVALENT STRICT directly on 10 files (revive, mobileButtons, ladders, panic, reactors,
  mechanics, playerList, texts/objectives, replication, unreliableReplication). The other 12 differ only by the
  allowed `v0.x = function(` -> `function module.x(` form plus deletion of pure dead `local _ = ...` statements
  (agents' normalized re-check: STRICT after applying the same conversion to the old text; the main session's own
  `--fn` re-check did not produce output before the step budget ran out — re-run it next session).
- TWIN RUN (harness rebuilt from scratch in `scripts/harness/`; the S65 harness lived in a lost sandbox):
  **root_downed TWIN PASS** (385 trace lines, real downed.luau + mobileButtons.luau + dataStorage +
  animator/shortcuts), deterministic across runs, and a deliberate mutation (two SetAttribute writes swapped)
  is caught. Units for revive/continue/healthbars/secondary were NOT completed (world building per unit is the
  bottleneck; the revive unit is blocked on a harness issue: `CollectionService:HasTag(character,"alive")`
  reads false in the mock although the tag was added). **These 20 files are backed by static checks only —
  the owner must test them in game before relying on them** (see guide).
- Harness facts worth keeping: the Luau CLI freezes `_G` (no globals can be installed) -> every generated module
  declares the Roblox globals as locals taken from the mock (`build.py` + `globals.txt`); CLI `require` needs
  paths WITHOUT `.luau` and relative to the calling file, never above the CWD; `--coverage` works on generated
  module files; `__eq` is not supported (datatype `==` cannot be intercepted); `os` is read-only (proxy table).
- Commands: `scripts/check_static.sh <repo-relative-path>`; `scripts/harness/twin.sh <unit>` (`NEW_SRC=` for a
  custom tree); units in `scripts/harness/units/` (root_downed, root_revive [WIP]).

### 36.3 Findings preserved (behaviour, not fixed — owner decides)
- downed/revive/continue: dead code kept (`checkForDownedTargets` in revive, never called); `continue.luau` errors
  if no character tag matches (`survivorName` nil); mobile `regular.Visible` never set true in downed.
- healthbars: dead `elseif "doubleChase"` branch; `HasTag("injured")` called with one argument in shortcuts
  (would error in game); `debris:AddItem(tween, 1)` passes a Tween; `leftHandNudgeTween` always nil.
- clientReplication/shortcuts (2.7k lines): `setBarrier` calls `barrier:AddTag('Blehhh')` (AddTag is not an
  Instance method -> errors); `animator.requestHitAnimation/requestPushedAnimation` expect the module but
  init passes the Animator instance; `replication.luau` calls `setEMPscreen/setEMPeffect/electricHitParticles`
  which are not defined anywhere; `tweenFlashbangPosition` reads `p8[1].neon` but the server sends `{x,y,z}`.
- objects.luau: two Destroying-connection variables are undeclared GLOBALS (`l_v37_0`, `l_v83_0`) shared by every
  spring/ring; renamed to `springDestroyingConnection`/`ringDestroyingConnection` (still globals, same bug).
  Check `grep -rn "l_v37_0\|l_v83_0"` stays empty in the rest of the repo (no other file reads them).
- mechanics: prompt `KeyboardKeyCode` set to strings "R"/"ButtonY"; `createImage(..., 0.3)` passes a number
  where a boolean is expected. playerList: `Enum.UserInputState.Begin == Enum.UserInputState.Begin` always true.

### 36.4 Next steps (resume here)
1. Owner: install the 22 files (guide `GUIA_INSTALACION_S66.md`), play one round testing downed/revive/continue,
   healthbars (chase state, cooldown colours), player list, panic, ladders, map mechanics/objects, texts, head
   rotation, and the replication effects (hits, shields, lasers, turrets). Report anything off.
2. Finish the twin units (revive, continue, healthbars via the real init.setHealthbars, secondary, clientReplication
   via init.setClientReplication) and re-run `twin.sh` on all 22; fix the HasTag mock issue first.
3. Re-run `equivalence.py --fn` on the 12 function-form files to confirm STRICT in the main session.
4. Cosmetic pass on the 33 S65 files (residual `vN` names) — optional, needs the kit twin units rebuilt.
5. Block 2 on request, same method.

## 37. SESSION 67 (2026-12-30) — S67: BLOCK 2 KITS + CLIENT CORE (rewrite of every remaining decompiled client file)

### 37.1 Scope (measured after fetching: HEAD `3881d57` = S66 published by the owner)
Remaining decompiled client code: 83 files / 17,426 lines in two groups:
- **Kits (45 files / 5,893 lines):** tails, knuckles, amylegacy, eggman, shadow, rouge, cream (+overheal), blaze,
  silver, metalsonic, sally, sallytrue. ALL REWRITTEN this session.
- **Client core (38 files / ~11,400 lines):** `init.client.luau`, `default.luau`, `animator/*` (5),
  `animator/playerSounds/*` (2), `buttons/*` (3), `buttons/spectate/*` (4), `indicators/*` (3),
  `indicators/detectors/*` (9), `enviroment/*` (3), `selection/*` (2). Status in 37.2.
Not decompiled (untouched): `metalsonic/selfRepair.luau`, `amylegacy/{amyBoost,hammerAttack,hammerSpin,hammerThrow}.luau` (stubs),
`animator/init.luau`, `indicators` hand-written blocks, every `init.luau` of folders that was already hand-written.

### 37.2 Verification (rule 6)
- **Kits: DONE.** `scripts/verify_all.sh` (compile + analyzer kind/message diff + `equivalence.py --fn` + leftover
  grep): 46 OK, `silver/orb.luau` differs only by 3 renamed undeclared globals (`v30`, `l_v57_0`, `v32` ->
  `orbTimerConnection`, `orbTimerDestroyingConnection`, `diedConnection`; still globals, same sharing).
  Load test (`twin.sh load_modules`, unit `units/load_modules.luau`, list in `/tmp/s66/load_kits.txt`): the 45
  rewritten modules load under the mock exactly like the originals (TWIN PASS, 49 lines; the only 2 errors are
  identical in both variants and sit in two untouched hand-written stubs).
  NOT done: in-game behaviour of the abilities (the S65 kit twin units were not rebuilt) — the owner tests.
- **Client core (33 files): REWRITTEN and verified the same way.** `verify_all.sh`: 31 OK; `animator/runEffects.luau`
  differs only by one renamed undeclared global (`v13` -> `updateRunningBobble`, in unreachable code);
  `animator/updateAnimations.luau` keeps the literal `"[syncAnimation] called with invalid v15 value:"` (a string).
  Load test (`/tmp/s66/load_core.txt`): TWIN PASS, 30 modules load exactly like the originals (the 2 errors are
  identical in both variants: mock members still missing for `playerSounds/init` and the freeCam ContextActionModule).
  `init.client.luau` + `default.luau`: STRICT; every setter call's argument count checked against its setter
  (10, 25, 24, 12, 19, 17, 13, 28, 37, 28 ...); `default.luau` marker comments intact (only their indentation
  changed from 8 spaces to tabs). NOT done: a twin run of the bootstrap itself (it needs the complete HUD tree) —
  the owner tests in game. Two shadowing bugs in first drafts were caught by the STRICT check and fixed before
  delivery (a top-level `replicationRemote` in init.client, `hud`/`mobileButtonPositions` in default.luau).
- **Result of S67: every decompiled client file is rewritten (78 files this session; 133 since S65).** Only
  cosmetic `vN` names remain inside 5 already-rewritten S65 files (amy/hammerThrow, kolossos/charge,
  sonicexe/attack, abilities/shortcuts, abilities/extras). Two delivery zips: `TD_S67_Bloque2_kits.zip` (install
  first) and `TD_S67_nucleo.zip` (install second).

### 37.3 Findings preserved in the kits (behaviour, not fixed)
- tails: `armCannon` `hitChar = if HasTag then model else model` (identical branches); `Vector3.new(20000,0,20000,0)`
  4 args; glide's `Died` handler only resets a flag; `turretRepair` RenderStepped callbacks yield with `task.wait`.
- knuckles: `punch` calls the server before the local cooldown; `blockUsed` animation is created and never used.
- eggman/shadow: turret slot text subtracts the turret count twice; `homingAttack` reuses the Shady tracking
  connection variable for `Humanoid.Died` (first cancel kills the death handler); `boost` raycast filter has a
  nested table; Shadow's homing animation is loaded from the `"sonicExeSpindash"` asset; `zapper` identical-branch
  conditional; several `if Enum.UserInputState.Begin == Enum.UserInputState.Begin`.
- rouge/cream/blaze: `slide` secures the cooldown after the call and fires `"cancelSlide"` on every slide-up end;
  `overheal` cancels on a health drop of 5+, `cancelOverheal` never messages the server; `heatWave` team check
  hits every "exe" for a team-less Blaze; `fireTornado` prunes a list with `table.remove` inside `pairs`.
- silver/metalsonic/sally: `orb` checks the "SilverHolding" tag on the CAMERA (three places); `orb`/`grapple` send
  the scaled ray direction when the ray hits nothing; `sally/shield/init` checks `"sallytrue"` on the camera;
  `sallytrue/switchShields` requires `debugMode.detectors` but receives the debugMode BoolValue (would error);
  the `sallytrue` folder is unreachable: the router maps "sallytrue"/"sallyspect" to `script.sally`.
- Stale "DICCIONARIO" header comments in every kit init contradicted the real call site; replaced by tables
  derived from `abilityBasics/init.luau`.

### 37.4 Findings preserved in the client core (behaviour, not fixed)
- `init.client.luau`: `module.setClientReplication()` is a dead hand-written stub (never called; its names are
  undeclared globals in the original too — top-level locals were deliberately NOT named `shortcuts`, `dataStorage`,
  `displayStats`, `character`, `humanoidRootPart`, `humanoid`, `stats`, `hud` so the stub stays equally dead).
  Seven required modules are never used (blink, chase, bloodPool, cutscene, intro, info) but the `require` order
  is kept. `secondary/gameOver.luau` (hand-written) defines `setGameOverSystem()` without parameters while init
  passes 16 arguments (harmless).
- `default.luau`: `setPerformanceStats` keeps the previous colour between 20 and 30 FPS; many connection locals
  are never read.
- `buttons/settings.luau`: `savedLayout ~= ""` compares an Instance with a string (always true); the
  `mobileButtonPositions` ChildAdded handler tests the settings frame instead of the added child.
- `buttons/spectate/init.luau`: when game over becomes true the free camera is marked active but not started;
  internal key `currentSpectateTargetConnections.v4Visible` kept because member names are the API.
- freeCam: `Spring.Reset` writes `.Position/.Velocity` while `Spring.Update` reads `.P/.V`; three locals are
  reused for unrelated values (documented in the header). ContextActionModule: `buttonShaders` is never filled.
- `indicators`: `exeDetector` compares the removed "decoy" instance with the local character (decoy tags never
  cleaned); `indicatedDetector`'s hand-written block calls `shortcuts.hideTarget`, which that module does not
  define; `morphedDetector` never checks the "morphed" tag; `downedDetector` compares a stored colour with the
  same Highlight's outline (always true / errors without one); `abilityDetector` keeps a ~60-line dead function.
- `animator`: `updateAnimations.playIdle` stops `invisibleIdle` twice instead of `injuredIdle`; the speed passed
  to `Play`/`AdjustSpeed` is a string; `runEffects.setRunningBobble` returns immediately (whole body dead);
  `movement.lockClimbingMovement` reads the old state in `StateChanged`; `playerSounds` keeps connections in
  `_G.ActiveAudioConns`.
- `selection/init.luau`: timer colour check compares `Text` with a Color3 (always true); a run-tween condition
  ends in `or Enum.PlaybackState.Completed` (always true). `enviroment`: escape branch calls `changeCurrentAudio`
  twice; a SoundId listener compares against `"rbxassetid://" .. currentId` (never fires).

### 37.5 Next steps (resume here)
1. Owner: install the kits zip, test every character; then the core zip and play a full round (selection, HUD,
   indicators, spectate/free cam, settings, AFK, animator sounds, map environments).
2. Twin units still to build for real behaviour coverage: kit units (S65 had them), bootstrap/selection/buttons.
   The mock needs `PreloadAsync` (done), the members missing for `playerSounds/init` and ContextActionModule.
3. Cosmetic `vN` pass on the 5 S65 files (needs the kit twin units).
4. Server tree (164 files) and `Workspace`/`ReplicatedStorage` decompiled stubs were never in scope; ask.

## 38. SESSION 68 (2026-12-30) — S68: THE LAST CLIENT FILES (decompiler-style leftovers · vanilla EXE anim · cosmetic vN pass)

### 38.1 What was left and what was done (HEAD `3881d57`; the S67 zips are still unpushed by the owner)
A whole-tree scan for decompiler markers (`scripts/residual_vn.py` = tokenizer based, ignores comments/strings)
separated three real groups from false positives (hand-written files using names like `v6`, version comments):
1. **Decompiler-style files without the header (9 files):** `abilityBasics/sonic/{init,peelOut,dropDash}`,
   `abilityBasics/vanilla/{init,grab}`, `abilityBasics/metalsonic/selfRepair`, `animator/animationTables`,
   `gui/camera/LocalScript.client`, one parameter in `secondary/intro/shortcuts`. REWRITTEN.
2. **Decompressed client scripts outside StarterGui/client (4 files, 2 identical pairs):**
   `Workspace/characters/vanilla/anim.client` = `ReplicatedStorage/dummies/continue/vanillaexe/anim.client`
   (the vanilla EXE's Animate script, 531 lines) and `Workspace/characters/maria/Footstep.client` =
   `ReplicatedStorage/dummies/selection/maria dummy/Footstep.client`. REWRITTEN (copies kept byte-identical).
3. **Residual `vN` identifiers in already-rewritten files (22 files, 489 + ~40 identifiers):** the S65 framework
   (`abilities/extras|init|shortcuts`, `abilityBasics/init`, kolossos/*, sonicexe/*, tailsdoll/*, amy/*) and the
   hand-written Dante kit (`dante/init|quickSwing|wingbeat`, header dictionary updated). RENAMED ONLY.

### 38.2 Verification (rule 6)
- `verify_all.sh` on the 35 files: all compile; all `EQUIVALENT STRICT` under `--fn`; no new analyzer diagnostics;
  the only "leftover" is `dante/wingbeat` quoting `v5/v7/v2` in three COMMENTS (names of the original dump).
- Group 3 has a stronger proof: `equivalence.py` WITHOUT `--fn` is `EQUIVALENT STRICT` against HEAD for all 22 —
  every local reference still binds to the same declaration (STRICT numbering), nothing else changed.
- Load test: the 8 module-loadable files of groups 1-2 load under the mock exactly like the originals (TWIN PASS).
- NOT done: in-game behaviour of Sonic/Vanilla/Dante abilities, the vanilla EXE animation, the lobby camera, and
  the whole S65 framework after the rename (pure rename + STRICT proof; twin kit units still not rebuilt).
- Not rewritable: 9 stubs whose source was lost ("Decompiling is disabled"): `Workspace/SSCHARA/*` (7),
  `ReplicatedStorage/dummies/selection/dante dummy/Animate.client`, `ReplicatedStorage/Sonic Clasico/Body/self.Collider`.
- Not client (left as is): `Workspace/game/donations/donationsHandler/shortcuts.luau` (server, disabled script),
  `Workspace/SSCHARA/StarterCharacterScripts.server.luau` (server).
- Client tree status after S68: 0 decompiler-named identifiers in code (only comment quotes); files rewritten since
  S65: 33 (S65) + 22 (S66) + 78 (S67) + 13 (S68) = 146, plus the 22 cosmetic rewrites.

### 38.3 Findings preserved (behaviour, not fixed)
- sonic/peelOut: the framework cancels a slot with `require(script[slot.Name])["cancel" .. Name]()` -> expects
  `cancelPeelOut`, this module defines `cancelDash` (cancel during the dash would error). sonic/dropDash:
  `lastYVelocity` is an undeclared global never reset between dashes. Both fetch TweenService/Debris unused.
- vanilla/grab: every `setGrab` call creates a new "vanillaPunch" mobile button without removing the old one.
- metalsonic/selfRepair: unwired (nothing requires it); would error on `slots.selfRepair` if wired as is.
- vanilla anim.client: dead `moveSit()`, deprecated `Humanoid:LoadAnimation` / lowercase `:connect` kept.
  Footstep: missing materials (incl. Air) fall back to the plastic sound; initial material applied on first change.
- abilityBasics/init.luau caller comment above the vanilla call still says "currentCamera = displayPlayers" (wrong).

### 38.4 Next steps (resume here)
1. Owner: install S68, test the listed characters/screens; push S67 + S68 to GitHub when happy.
2. Open debt: behaviour twin units (kits, bootstrap, selection, buttons) in `scripts/harness`; the mock still
   lacks a few members for `playerSounds/init` and the freeCam ContextActionModule.
3. Outside the client: the Server tree is hand-written (not in scope); ask before touching Workspace scripts.

## 39. SESSION 69 (2026-12-30) — S69: SIX OWNER TASKS (options hub lock · performance · selection wrap · Final Escape zone jump · Kolossos laugh)

### 39.1 Scope (HEAD `849ac78`; the repo is now clean readable code — no decompiled leftovers)
Owner's six tasks (Spanish, "que empiece la acción"), all mandatory golden rules applied (fetch first, zip
= only modified files, CACHE + LEARNING in English inside the zip, 100% verification):
1. Options hub: normal players keep ONLY "Bajos Recursos"; AmyRose keeps everything ("personalizar
   habilidades y todo lo demás no estará disponible para jugadores normales").
2. Performance ("tampoco podemos meternos en cosas tan delicadas porque se pueden romper mecánicas").
3. Map report (Studio asset issues: duplicated decals, unions, dynamic lights, particles, unanchored parts,
   transparency, duplicated sounds, 29 maps / 267,720 instances, StreamingEnabled=false) = context for 2.
4. Character selection: pressing back at Tails jumps to Dante and vice versa.
5. Final Escape mode: character not placed well, start screen glitches, no map name / "da da da" animation.
6. Restore Kolossos's laugh.

### 39.2 Per-file status — the S69 zip contains EXACTLY the 17 code files below (rows 1–15; row 8 = three files) + CACHE.md + LEARNING.md = 19 files
| # | File | Change | Marker (Studio Output) | Test (checks) |
|---|------|--------|------------------------|---------------|
| 1 | `Client/GUIHub.client.luau` | v5.1: `loadout` ("Habilidades") and `camara` ("Cámara") are `ownerSolo = true`; only `bajos` stays public | `[GUIHub v5.1]` | `guihub_v51` (172) |
| 2 | `StarterGui/client/CharacterLoadoutGUI.client.luau` | owner gate at the top (Name/DisplayName AmyRose_Dm0/AmyRose/Amy or UserId 9052988857); non-owners: existing GUI destroyed + `script:Destroy()` | `[LOADOUT V5.1]` | `loadout_gate` (12) |
| 3 | `Server/game/misc/DevGUIConfigStore.server.luau` | server side of the lock: `Loadout_*` cloud keys are saved/returned/mirrored ONLY for the owner (`puedeUsarLoadouts`); everything else still sanitized for all | — | `configstore_loadout` (26) |
| 4 | `StarterGui/client/selection/init.luau` | `setSelectionCharacter` wraps: index < 1 → last (dante), > length → first (tails); both arrows visible when the list has > 1 entry | — | `selection_ring` (28) |
| 5 | `Server/game/rounds.luau` | Final Escape zone jump: `(mapName, "prepare")` fired to ALL clients right after anchoring (before the 2 s wait); `(mapName, "ready")` confirmations per participant (max 3 s extra wait); `placeOnGround`: `RespectCanCollide`, 30-stud ray, keeps the spawn facing; `cleanupThreads` skips the running thread | — | `final_escape_zone` (82) |
| 6 | `StarterGui/client/FinalEscapeFix.client.luau` | v2.0 (`--!nonstrict`): on "prepare" → white transition, movement frozen, spectate/selection hidden, abilities/timer/healthbars shown again, camera `Custom` on own Humanoid, environment + `mapName_selection` music of the NEW map, `intro.playIntro(0, mapName)`, then "ready" once a collidable floor is under the HRP (30 studs); movement restored 1 s after the intro ends (safety 16 s) | `[FINAL ESCAPE v2.0]` | `final_escape_zone` |
| 7 | `StarterGui/client/secondary/intro/init.luau` | whole intro sequence moved into `module.playIntro(delaySeconds, mapName)` (re-entrant: token guard, rest positions reset, previous dummies destroyed, last env frame hidden); the `selectionTimer` listener still calls `playIntro(3)` | — | `final_escape_zone` |
| 8 | `Server/game/abilities/others.luau` (+ `abilities/init.luau`, `Server/game/stunning.luau`) | `others.laugh(player)` rebuilt: EXE in-game, not dead/downed/stunned/grabbed/ragdolled/laughing/on cooldown → tag `laugh` → sound per EXE (`LAUGH_SOUND_IDS`: sonicexe 4809228552, kolossos 4763265782, tailsdoll 87477214022530) → server Animator track 115823399223215 at 1.15× → tag removed at the end → cooldown per EXE (`LAUGH_COOLDOWN_NAMES`, index 3 of `cooldownNames`); dispatcher key `laugh`; `"laugh"` added to `ABILITY_TAGS_TO_CANCEL` (a stun cuts the laugh); `cancelLaugh` nil-safe | — | `kolossos_laugh` (44) |
| 9 | `Server/game/misc/StandPowers.luau` | PERF: the GER full-rewind recorder (whole Workspace scan at 10 Hz) only runs while somebody GER-capable is present (owner / `GlobalAmyPrime` / char `IsAmyPrime` / `HasStand == "GER"`); history discarded when nobody is; `snapshotCooldowns` asks the cooldowns module for the EXACT time; `restoreCooldowns` uses `mod.setCooldown` (direct `.Value` write only as fallback) | — | `standpowers_history` (30) |
| 10 | `Server/modules/cooldowns.luau` | PERF: exact remaining time lives in a weak table; the replicated `NumberValue.Value` is written only when `math.ceil` changes (≈1 write/s instead of 10); `getPlrCooldowns`/`decreaseCooldown` use the exact time; external `.Value` writes are adopted; NEW `setCooldown(player, name, value)` | — | `cooldowns_replication` (43) |
| 11 | `Client/LocalScript.client.luau` | PERF (DoomWings engine): backup scan no longer walks every instance of the Workspace every 3 s — top-level Models with a Humanoid every 3 s, other top-level Folders/Models with the native recursive `FindFirstChild` every 15 s; `DescendantAdded` path unchanged | — | `wings_scan` (12) |
| 12 | `StarterGui/client/KingCrimson.client.luau` | PERF: the per-frame pose capture of every other player only runs on clients that can use the prediction (`GlobalAmyPrime` / char `IsAmyPrime`); keeps running while Epitaph / Time Erase is active or clones are alive | — | `kingcrimson_capture` (9) |
| 13 | `StarterGui/client/default.luau` | PERF: `local ENVIAR_POSICION_POR_REMOTE = false` — the ~33 msg/s "movement" packets are not sent any more (the server listener `Server/game/misc/movement.server.luau` accepts only a `Vector3` and has discarded every `CFrame` since the first commit); flip to `true` to send again | — | `perf_static` (12) |
| 14 | `StarterGui/client/healthbars/healthbarShortcuts.luau` | PERF: the "downed" tint loop iterates `background:GetChildren()` (the old filter already required `descendant.Parent == background`) instead of `healthbarsHud:GetDescendants()` | — | `perf_static` |
| 15 | `Server/game/mapMechanics/kafFireworks.server.luau` | LEAK: the fireworks coroutine ends when the map leaves the Workspace (`maps.cleanup` destroys it); before, one infinite coroutine per round on "kind and fair" and all of them fired again at t=80 over a destroyed map; delayed firework skips a destroyed part | — | `kaf_fireworks` (10) |
| 16 | `CACHE.md` | this section + file-map lines updated | — | — |
| 17 | `LEARNING.md` | "SESSION 69" section (harness facts, API check, mistakes) | — | — |
Run everything: `scripts/run_all_s69.sh` (12 test files, 480 checks, all green on the new code; each test
was also run against the HEAD file and fails there at the expected assertions).

### 39.3 Root causes found (code-verified) and how they were fixed
- **Final Escape zone jump** (task 5): (a) the round intro (map name + players + tips + running dummies) was
  triggered ONLY by `selectionTimer` reaching 0, so a zone change never played it; (b) after the spectate HUD
  closes, the client hides the healthbars and nobody showed them again (the server had also set them false);
  (c) placement relied on a fixed 2 s + 2 s wait, a raycast that ignored `CanCollide` (landed on invisible
  hitboxes) and `CFrame.new(pos)` (lost the spawn rotation, 10-stud ray); (d) spectators received no zone
  event. Fixed with the prepare/ready protocol (`ReplicatedStorage.finalEscapeZone`: `(name, "prepare")` →
  clients get ready → `(name, "ready")`), the client intro, the placement fixes and the broadcast to everyone.
- **Kolossos laugh** (task 6): the server never had a `laugh` handler (only `cancelLaugh` existed since the
  initial commit; the dispatcher had no `laugh` key) → rebuilt in `others.laugh`.
- **Movement remote**: client sends `hrp.CFrame`, server accepts only `Vector3` → every packet dropped since
  the first commit; remote characters are replicated by the engine, so nothing visible depended on it.
- **Cooldown replication**: the client only shows `math.ceil(Value)` (abilities/shortcuts.luau), but the
  server wrote the Value 10×/s → replicated to every client each time.

### 39.4 Verification (rule 6)
- Compile: every modified file passes `luau-compile`; a whole-repo scan (414 files) found exactly TWO files
  that do not compile as they are in the repo (see 39.5) — none of them is in the zip.
- Analyzer: `scripts/analyze_diff.py` (HEAD vs working copy per file): no new diagnostics except the
  expected "Unknown global/type" of the Roblox API (the CLI has no Roblox definitions).
- Tests: 12 S69 test files in `scripts/tests/` (see table), run by `scripts/run_all_s69.sh`; each one fails
  on the HEAD version of its file at the exact assertions of the change (e.g. cooldowns: 51 Value writes vs 5;
  wings: 1212 `GetChildren` on the map vs 0; KingCrimson: 30 captures vs 0; fireworks: coroutine never ends).
- Old regression tests (`scripts/tests_s55/`): `variant_gui` 479, `variant_resize` 54, `gui_integration`
  26/1, `smoke_grabclient` 7/1, `dante_animator` 78/10, `dante_wingbeat_flow` 35/3, `guihub` 161/4 (the
  v5.0 expectations of the old test; superseded by `guihub_v51`) — the failures are IDENTICAL at HEAD on
  files this session did not touch (stale S55 expectations).
- NOT verified: real in-game behaviour (no Studio here) — see 39.6 checklist.

### 39.5 Findings NOT fixed (owner decides)
- **`Server/game/misc/movementGuard.server.luau` DOES NOT COMPILE**: identifier `señuelo` (with ñ, 11 uses,
  lines 446–460, honeypots section) since commit `246c5f4` (2026-12-22). In Roblox the whole anticheat script
  is dead (syntax error). Fix = rename to `senuelo`. WARNING: fixing it turns the guardian ON with
  `MODO = "corregir"` (line 64) — if you only want logs first, set `MODO = "observar"`.
- **`Server/game/springHandler_HILLTOP.server.luau` DOES NOT COMPILE**: one extra `end` in
  `setupAllSprings` (line ~121). Springs of every map are handled client-side
  (`StarterGui/client/secondary/objects.luau`, instances named "spring"), so the server handler is a dead
  leftover: fixing it would ADD a second server-side bounce on HILL TOP. Recommend deleting it.
- **Movement smoothing feature is dead** (see 39.3): the client tween of remote characters in `default.luau`
  never runs. To bring it back: make `movement.server.luau` accept a CFrame (validate `position.Position`
  against the HRP) and set `ENVIAR_POSICION_POR_REMOTE = true` in `default.luau` — then remote characters
  are anchored and tweened by the clients (big visible change, test with 2 players).
- Studio-side performance (cannot be fixed from scripts; from the owner's Studio report):
  `Workspace.StreamingEnabled = false` (TD client code reads map folders with WaitForChild/FindFirstChild —
  enabling streaming needs its own project), duplicated decals (NOT PERFECT V2: 43,866 decals / 14 unique),
  CSG unions, dynamic lights (YCR 1,477), particle emitters, unanchored parts, transparency layers,
  duplicated sounds — map ASSET work in Studio.
- Server-driven per-frame visuals (`mapMechanics/notPerfectAnimations.server.luau`,
  `EmeraldPulseEffect.server.luau:31-51`): should move to the client; bigger change, not done.
- `hazardWatchdog.server.luau` `GetPartsInPart` without a filter, `decoyAI.luau` one raycast per survivor per
  tick, `movementGuard`/`RequiemSystem` per-Heartbeat loops: audited, cost small or mechanic-risk → untouched.
- `Instance:GetDescendants(arr)` (reuse table) does NOT exist in the Roblox API (docs checked) — never use it.

### 39.6 Next steps (resume here)
1. Owner: install the S69 zip (17 files + CACHE + LEARNING), then test in game: (a) a normal player sees only
   "Bajos Recursos" in the options hub and has no loadout editor (Output: `[GUIHub v5.1]`, `[LOADOUT V5.1]`);
   the owner sees everything; (b) selection wraps tails ↔ dante with both arrows visible; (c) Final Escape:
   every zone jump shows the white transition, the map name + intro, the HUD/healthbars come back, nobody
   falls through the floor (Output: `[FINAL ESCAPE v2.0]`); (d) Kolossos Q = laugh with sound + animation +
   cooldown, a stun cuts it; (e) cooldown numbers on the slots count down exactly as before (5,4,3,2,1);
   (f) Amy Prime: Epitaph/Time Erase prediction and GER rewind of cooldowns still work.
2. Decide on the two broken scripts (39.5) — one-line fixes, not included on purpose.
3. Optional: revive the movement smoothing (39.5) only if wanted.

## 40. SESSION 70 (2026-12-31) — S70: SALLY SPECTER — "algunas habilidades dicen que deben ser cableadas"

### 40.1 Owner request and what it meant
One line (Spanish): fix Sally Specter, some of her abilities say they must be wired. The text she saw is the
framework's own warning `[Abilities] Nativa sin cablear: <ability>` (`StarterGui/client/abilities/init.luau`,
`slotInputHandler`): the slot's native module was loaded but its activation function did not exist, i.e. the
kit setter (`setSallyVariables`) never ran for her character.

### 40.2 Root causes (verified in code and reproduced by the bench on the OLD tree)
1. **Router remap missing `sallyspect`** (`StarterGui/client/abilities/abilityBasics/init.luau`, the
   `baseClass` chain before `require(script[baseClass])`). The owner's commit `246c5f4` (2026-12-22) added
   `sallyspect` to the DISPATCH line (`elseif characterClass == "sallytrue" or characterClass == "sallyspect"
   then kit.setSallyVariables(...)`) and to the HUD branch of `abilities/init.luau`, but not to the remap.
   With `baseClass == "sallyspect"` the router executed `require(script.sallyspect)` → the engine throws
   `sallyspect is not a valid member of ModuleScript "abilityBasics"` → `setAbilityBasics` dies before the
   kit is loaded → `shield` / `switchShields` / `shieldShare` have no function → the warning on F / E / Q.
   The two tactical slots (C sensors / X slide) never warn: they go through `_G.CastCustomLoadoutSpell`.
   This is why "some" abilities complained.
2. **Tactical slots read the wrong loadout keys** (`abilities/init.luau`, Sally branch,
   `actualCharKey = "sally"` for the three classes). `CharacterLoadoutGUI` saves
   `Loadout_sallyspect_Slot3 / Slot4` (it has its own Sally Specter tab, "FORMA ESPECTRAL"), but the slots
   were built from `Loadout_sally_Slot3 / Slot4` → whatever the owner equipped on Sally Specter's [C]/[X]
   was ignored and the slots fell back to sensors / slide.
3. **Server nil call on every shield press** (`Server/game/abilities/init.luau` key `playShieldSound` →
   `sallyModule.playShieldSound(player)`). `Server/game/abilities/sally.luau` NEVER exported that function
   (not in the initial commit either) → `attempt to call a nil value (field 'playShieldSound')` in the
   server Output each time the shield animation reaches its "pressed" marker (every Sally variant).
   The RemoteEvent connection survives, so the next abilities kept working — but it is a red error in
   the exact chain the owner was testing.

### 40.3 The fix — 3 code files (the S70 zip carries EXACTLY these + CACHE.md + LEARNING.md)
| # | File | Change | Test |
|---|------|--------|------|
| 1 | `StarterGui/client/abilities/abilityBasics/init.luau` | `elseif baseClass == "sallytrue" or baseClass == "sallyspect" then baseClass = "sally"` + comment block `[SALLY SPECTER FIX]` | `kit sallyspect` (28) |
| 2 | `StarterGui/client/abilities/init.luau` | Sally branch: `actualCharKey = (characterClass == "sallyspect") and "sallyspect" or "sally"` (sally / sallytrue keep `sally`) | `loadout sallyspect` (7) |
| 3 | `Server/game/abilities/sally.luau` | NEW `sally.playShieldSound(player)` — answers the remote WITHOUT playing anything (the owner already hears her own `torso.devicePressed` on that marker and `activateShield` replicates the sound at the start). To let everyone hear the marker click: body = `soundEffects.playSound(player, "devicePressed")` | `server` (9) |

### 40.4 Verification (rule 6) — `scripts/s70_harness/` (workspace only, NOT for Studio)
- Official Luau CLI (`scripts/bin/luau*`, installed by `setup.sh` from the luau-lang release). A compact
  Roblox mock (scheduler + `task`, strict `Instance` — unknown member = error like the engine, signals,
  CollectionService tags, ContextActionService binds, RemoteEvents, TweenService, data types) runs the REAL
  sources of the tree (old = `git show HEAD:`, new = working tree) through `require`/`setAbilities` with
  the exact 42 arguments of `init.client.luau`. Stubs: `abilities/extras.luau` and the detector's shortcuts
  (not under test). `python3 -I scripts/s70_harness/run_all.py <repo>` = **172 checks**: Sally Specter kit
  28/28 (OLD: 16 red, error at `abilityBasics/init.luau:98`), tactical slots 7/7 (OLD: 7 red), server 9/9
  (OLD: `init.luau:368 attempt to call a nil value`), Sally regression 28/28 + 7/7 on BOTH trees.
- Whole-repo `luau-compile` (414 files): the same 2 pre-existing failures as §39 (movementGuard,
  springHandler_HILLTOP), none new. `luau-analyze` per changed file vs HEAD: identical diagnostics after
  filtering the "Unknown global/type" artifacts (the CLI has no Roblox definitions).
- Indentation checked with `cat -A` (tabs preserved in the two tab-indented client files and sally.luau).

### 40.5 What the owner will see
- Sally Specter: F = shield (charge countdown, device click), E = cycles shield → waterShield → fireShield
  on the slot text and the indicator, Q = shares with the closest on-screen ally (disabled when alone),
  cooldown colour/countdown on the slots, cancel on downed — exactly like Sally. No "Nativa sin cablear".
- Loadout menu → Sally Specter tab: what she equips on [C]/[X] now appears on those keys (owner-only
  feature since S69). **Documented change:** Sally's own keys (`Loadout_sally_Slot3/4`) no longer leak
  into Sally Specter; if she had used Sally's tab to configure Sally Specter, re-equip on the Sally
  Specter tab (old: inherited, new: native sensors / slide).
- Server Output: no more nil-value error when the shield is pressed.

### 40.6 Findings NOT fixed (reported — owner decides)
- `StarterGui/client/dataStorage.luau` `requestAsset`: the Sally Specter interception builds
  `"sallyspect" .. key1:sub(4)` → for `sallyShield` it looks up `sallyspectlyShield` (the prefix `sally`
  has 5 letters, it should be `sub(6)`), so it NEVER matches and Sally Specter uses Sally's shield
  animation. Fixing the key blindly would be WORSE: `abilityAnimations.sallyspectShield / ShieldShare /
  ShieldSwitch` hold the three ICON ids of the shield (11112672063 / 13400930988 / 116253929575289 =
  `abilityIcons.sallyShield*`), not animation ids → the shield animation would fail to load. Correct
  fix when she has real animations: `sub(6)` + her ids (or `0` = "use Sally's", the amylegacy convention).
  Not touched (dataStorage is the owner's data bible, see §24 NOTE).
- `cancelShield` (client, when the shield is cancelled) has no server handler → the server warns
  `[Abilities]: Unknown ability called - cancelShield`. Same convention as 13 other cancel messages of the
  original game (cancelBlock, cancelGrab, cancelPush...): harmless noise, left as is.
- `sallytrue` is NOT in `characters.names` (client dataStorage) → `findCurrentCharacter` returns nil for a
  character tagged only `sallytrue`; in the real game True Sally is reached as `sally` + `GlobalSallyTrue`
  (server adds the `sallytrue` tag, the class stays `sally`), so the `sallytrue` branches of the router and
  the whole `abilityBasics/sallytrue/` kit folder (its header says "not loaded today") are dead code.
- `Server/game/abilities/init.luau` `playShieldSound` handler stays as is (now the function exists).

### 40.7 Studio checklist (owner)
1. Paste the 3 files (paths in the zip). In Output, after morphing into Sally Specter, press F / E / Q:
   no yellow `[Abilities] Nativa sin cablear`, no red `sallyspect is not a valid member`.
2. Press F: the charge countdown appears on the slot, the shield activates; the server Output shows no
   `attempt to call a nil value`.
3. Options hub (owner only) → Habilidades → Sally Specter: equip something on [C] or [X], play a round:
   the slot shows it and the key casts it.

## 41. SESSION 71 (2026-12-31) — S71: DEFENSIVE ORDER · AMY PRIME COUNTER · STAND PANEL OWNER-ONLY · DANTE ASSETS

### 41.1 Owner request (four items, one message)
1. EXE hits must wear the layers in the order **SHIELD → EVASION → temporal → health** (evasion was paid first).
2. Amy Prime's hammer blow that sends the EXE flying "sometimes activates but does not stun the EXE, other
   times it detects and hits".
3. The Stand panel must be available to the owner only (other players could see it).
4. From `nucleo.rar` (the PursuitCore dump): extract all of Dante's asset ids, to find his health-bar portrait.

### 41.2 The fix — 7 code files (the S71 zip carries these + the 3 S70 files still uncommitted + CACHE.md + LEARNING.md)
| # | File | Change | Test |
|---|------|--------|------|
| 1 | `Server/game/stunning.luau` | `ApplyStun` and `ApplyDamage`: the shield absorbs first; evasion only covers what the shield could not (then it dodges that remainder completely, cost = remainder); a shield that absorbs everything lets the hit land as before (stun + knockback) and leaves evasion untouched | `defense` D1–D8 |
| 2 | `Server/game/misc/hitReg.server.luau` | EXE melee (shield first, evasion only without shield), bleedout tick (shield → evasion), Tails Doll slash and Kolossos grab skip the evasion check while shielded (the shield blocks/breaks first, as before) | D9–D12 |
| 3 | `Server/game/abilities/others.luau` | Sonic spindash (shield first), Tails Doll trap tick (shield → evasion), charge choke (shield breaks → evasion → grab) | D13, D15–D17 |
| 4 | `Server/game/actions.server.luau` | red-ring curse tick (shield → evasion) | D14 |
| 5 | `Server/game/abilities/init.luau` | the 0.03 s throttle of the `abilities` remote no longer drops `hammerAttack/counterHit`, `bounceHit`, `bounceLand` (`NEVER_THROTTLED_ABILITIES`) — see 41.3 | `hammer` H1–H5 |
| 6 | `Server/game/abilities/amy.luau` | `HAMMER_HIT_MAX_DIST` 12 → 18: the client detects ANY EXE part within 9 studs of Amy's root, the server measured root-to-root | H3, H4 |
| 7 | `StarterGui/client/AmyStandManagerGUI.client.luau` | owner-only gate (name OR UserId, no Studio bypass, display name NOT trusted); for everyone else the ScreenGui is disabled, the mobile "STANDS" button is hidden and `setVisible(true)` does nothing; the stand recall sound still plays for all | `stand` T1–T9 |

### 41.3 Root causes (verified, reproduced on the OLD tree)
- **Defensive order**: the chain "evasion → shield → temporal → health" (`FIX EVASIÓN V1`, earlier session) was
  copy-pasted at NINE sites (stunning ×2, hitReg ×4, others ×3, actions ×1). A survivor with shield AND evasion
  (Sally's shared shield on Amy Prime, 200 evasion) lost evasion with the shield intact. All nine reordered.
- **Amy Prime counter**: the client sends `counterStart` on the F press and `counterHit` on the NEXT Heartbeat
  (0–17 ms later) whenever the EXE is already inside the 9-stud radius — the normal case for a counter. The
  dispatcher's anti-spam throttle (0.03 s, drops the second message) silently discarded `counterHit`: the
  stance played, nothing happened, no cooldown. When the EXE entered the radius later than 30 ms the hit
  landed → "sometimes yes, sometimes no". Same for `bounceHit` and `bounceLand`. Second, smaller mismatch:
  client "any part within 9" vs server "root within 12" rejected big EXEs (Kolossos).
- **Stand panel**: `canUsePanel()` (owner OR Studio) gated only the K key. `refreshOpenButton()` showed the
  mobile "STANDS" button to everybody, and the Studio bypass let any second test account open the panel.

### 41.4 Verification (rule 6)
- `scripts/s70_harness/run_all.py` = **252 checks**: S70 scenarios (Sally Specter kit, loadout, server) +
  `defense` 19 (OLD red 12), `hammer` 12 (real dispatcher + real `amy.luau`, OLD red 6), `stand` 9 (OLD red 5).
  The chain tests cut the REAL chain text out of each file and run it on identical mock values (twin OLD/NEW).
- Whole-repo `luau-compile`: the same 2 pre-existing failures (§39.5), none new. `luau-analyze` per changed
  file vs HEAD: identical diagnostics (Roblox-defs artifacts filtered). Indentation per file preserved
  (tabs in stunning/hitReg/tab regions, spaces in the dispatcher, amy, actions, choke region).
- Mistake caught by the bench: the first throttle exemption keyed on the ABILITY name (`hammerAttack`) instead
  of the ACTION type (`counterHit`) — green only after the fix; a dropped `local curseDamage = 1` line in the
  actions patch was caught by the curse-tick test before delivery.

### 41.5 Behaviour notes for the owner
- Shield first means: with shield + evasion the SHIELD pays each hit; when the shield breaks mid-hit, evasion
  pays the remainder of THAT hit and dodges the stun; the next hit is dodged by evasion as before.
- The counter still does nothing against an EXE that is **stunned** (client skips stunned EXEs) and still
  deals damage-but-no-stun during the EXE's gold anti-stun window (S59 design, key `AmyCounter` does not
  pierce). If she wants the Prime counter to pierce the anti-stun window, add `"AmyCounter"` next to
  `ShadowHoming` in `exeIframeBlocksStun` (stunning.luau) — not done, it is a balance decision.
- Stand panel: no Studio bypass any more — a second test account in Studio will NOT see it (that was the
  request). To test lending stands use two real accounts or flip `panelAllowed` temporarily.

### 41.6 Dante assets extracted from `nucleo.rar` (PursuitCore dump, 365 scripts + 117 meta.json)
PursuitCore keeps them as ATTRIBUTES/properties, not in scripts: `StarterGui/CharacterMovesets/Users/Dante/init.meta.json`
→ `CharacterIcon` (health-bar portrait) `rbxassetid://84006223734377`, `DangerIcon` (in chase)
`rbxassetid://139801292171740`; ability icons in the moveset scripts: Quick Swing `rbxassetid://93128054651045`,
Wingbeat `rbxassetid://13456497554`; the "Invulnerable" status indicator image `rbxassetid://11322093465`.
The animations and sounds of Dante are INSTANCE children of his scripts in PursuitCore (`script.Swing1`,
`WingbeatPrepare`, `WingbeatLeap`, `WingbeatHit`, sounds `Swing1/2`, `Hit`) — the dump has no ids for them;
the TD ids the owner already published live in `dataStorage.animations.dante` (§20). In TD the portrait goes
into `dataStorage.characterIcons.dante` (today Amy's placeholders) — NOT edited (owner's data file).

## 42. SESSION 72 (2026-12-31) — S72: SPEED LEDGER (SALLY SHIELDS) · DANTE (PORTRAIT, CAMERA, AFTERIMAGES, REWARDS, HEALTH) · IFRAME GLOW · GER

### 42.1 Owner request (eleven items, one message, with a screenshot of the oversized Dante portrait)
1. The Dante portrait is too big in the health bar and (surely) in the allies view (player list): make it fit.
2. Going down slopes Dante's camera has a slight shake.
3. Wingbeat leaves afterimage residue during the flight; the ghost effects are rendered per client.
4. Iframe glow: both the anti-stun frames and the EXE anti-stun iframe (red and yellow) must show
   only the SILHOUETTE, not the whole body.
5. After Wingbeat, landing gives 1.5 s of survivor i-frames (the classic invisible ones); if the
   attack hit, 2.5 s and +20 % speed for 3.5 s.
6. Dante's max health 165 -> 125.
7. Fix Sally's shields: a bug leaves Sally with a permanent speed.
8. Quick Swing that hits: +15 % speed for 2 s.
9. Harden the speed boost against bugs caused by abilities ("he probado muchas cosas").
10. GER is not doing its "retroceso" correctly; its afterimages: fewer, at longer intervals, lasting longer.

### 42.2 Base of this session
HEAD 29f8c13 = origin/main (the owner had committed the S70 + S71 zips verbatim, the Dante portrait
ids in `dataStorage.characterIcons.dante` and a new `Studio/MapDiet_CommandBar.luau` from another
chat). From S72 on the S70/S71 bench scenarios are plain regression tests (their red-on-old proof
stays in sections 40/41).

### 42.3 The fix — 12 modified files + 2 new files (all in the S72 zip with CACHE.md / LEARNING.md)
| # | File | Change | Bench |
|---|------|--------|-------|
| 1 | `Server/modules/speedEffects.luau` (NEW) | **Speed ledger**: a boost is a MULTIPLIER with a time expiry (`apply(player, id, {walk, run, duration})`); the product of the active boosts is published on the character as attributes `SpeedScaleWalk` / `SpeedScaleRun`; loop every 0.2 s drops expired entries; a replaced character (respawn / revive) drops the record; same id renews, different ids multiply; `remove`, `clear`, `get`; invalid input rejected | `speed` SP1–SP11 |
| 2 | `StarterGui/client/animator/movement.luau` | `setWalkSpeed(humanoid, speed, speedKind)` multiplies by the character's scale attribute ("run" -> `SpeedScaleRun`, else `SpeedScaleWalk`); the 6 running-speed call sites pass `"run"`; the WalkSpeed is re-applied when a scale attribute changes (`reapplySpeed`) | `speed` B1–B7, D3–D4 |
| 3 | `Server/game/abilities/sally.luau` | Shared shield and shield action no longer write 26/45 and 26/50 into `walkingSpeed`/`runningSpeed` nor "restore" 16/30: `speedEffects.apply(... "sallyShieldShare" {1.625, 1.5, 2.5 s})` and `..."sallyShieldAction" {1.625, 1.667, buffDuration}`; `ShieldBoostActive` / `invincibility` of the action kept; unused `guiModule` import removed | `speed` C1–C6, D1 |
| 4 | `Server/game/abilities/thiefAbilities.luau` | The thief's copy of the shared-shield buff uses the same ledger entry (same id: never stacks) | `speed` D2 |
| 5 | `Server/game/abilities/dante.luau` | Landing: 1.5 s i-frames (`finishWingbeat` "land"); a flight that hit leaves a pending reward paid at the landing message: 2.5 s i-frames + boost `danteWingbeatHit` 1.2 x 3.5 s; Quick Swing that hits: `danteQuickSwingHit` 1.15 x 2 s | `dante72` D0–D18 |
| 6 | `Server/game/morphs.server.luau` | Dante's health 125 | `dante72` D19 |
| 7 | `Server/game/stunning.luau` | `EXE_HIGHLIGHT_FILL_TRANSPARENCY = 1` (was 0.6): the gold / red glow is outline only | `glow` G1–G6 |
| 8 | `StarterGui/client/indicators/shortcuts.luau` | Indicator helpers use `indicatorHighlight(target)` (the child named "highlight", never `ExeIframeHighlight`) so they cannot repaint / refill the iframe glow | `glow` G7–G9 |
| 9 | `Client/Camara de OM.client.luau` | Still-camera height filter: proportional follow without the 0.5 studs snap; `isStillGrounded` hysteresis (`StillAirGrace` 0.12 s) against the ground/air flicker of slopes | `camera` C1–C10 |
| 10 | `Server/game/misc/RequiemSystem.server.luau` | GER: the EXE history is no longer wiped after a rewind; without history the counter still anchors, stuns and damages (before: it gave up) | `ger` R1, R3–R5 |
| 11 | `Server/game/misc/StandShareSystem.server.luau` | Shared GER: history not emptied either | `ger` R2 |
| 12 | `StarterGui/client/RequiemClient.client.luau` | Rewind clones: one every 0.12 s (was one per frame), min 3 studs apart (1.5), max 14, fade 0.9 s (0.25) | `ger` R6–R10 |
| 13 | `StarterGui/client/DanteWingbeatGhosts.client.luau` (NEW) | Wingbeat afterimages on EVERY client from the replicated tags `dante` + `flying` (no server instances, no new remote): one image every 0.09 s while moving, each fades in 0.7 s, max 12 alive; clones of the visible `DanteRig` parts (textures and face kept) under `workspace.CurrentCamera` | `ghosts` X1–X9 |
| 14 | `StarterGui/client/dataStorage.luau` | Dante portrait sizes (square image): health bar 1.15 x bar height (was 1.736), player list 1.25 x row (2.216), game over 1.82 x frame (2.754), same centres, positions recomputed so they stay square | `dante72` P1–P4 |

### 42.4 Root causes (verified, reproduced on the OLD tree)
- **Sally's permanent speed**: every shield wrote the speed by hand and restored it with a
  callback guarded by an id. hitReg's slash subtracts 5/10 and adds them back when the bleed
  ends. Sequence on the old code (bench C3): shield share (26/45) -> slash (21/35) -> shield ends
  (writes 16/30) -> bleed ends (+5/+10) = **21/40 for good** (the client clamp hides it for most
  characters; Sally True keeps 40 because her clamp ceiling is 41). With the ledger the raw speed
  is never written: 16/30 before, during and after. Side effect: the shared shield's RUNNING
  boost (45) now really works — before, `speedBoosts.evaluateSpeed` reset it to 30 in the same
  frame because the tag `SallyShieldBuff` is not in `speedsBoosts`.
- **Camera shake on slopes**: `stillCameraHeight` (OM camera, only for still-camera characters =
  Dante) followed 25 % of the excess below 0.5 studs and jumped to the real height at 0.5. A
  constant descent makes the lag grow to 0.5, snap, grow again... (bench: steps of 0.50–0.60
  studs per frame walking / running downhill; 0.13–0.31 with the new filter, i.e. the root's own
  motion). On top of that, `FloorMaterial` flickers to Air on ramps, which switched the filter
  off and on.
- **Iframe glow**: one server Highlight with `FillTransparency 0.6` lit the whole body. The
  client indicator helpers pick `FindFirstChildOfClass("Highlight")`, i.e. that same highlight
  when it is the only one, and tween its fill back to 0.8: the fill would have returned with
  the first indicator, hence the `indicatorHighlight` helper.
- **GER "retroceso"**: GER has no knockback; it is a time rewind (PivotTo to where the EXE stood
  up to 4.5 s ago, 1 s anchored, then a 6 s stun + reflected damage). `executeReturnToZero`
  deleted the EXE's history after every rewind and gave up entirely when the history was empty.
  A manual trigger (H) right after an automatic counter therefore moved the EXE 20 studs instead
  of ~190 (bench R4), and an attacker without history was left alone. NOTE: an EXE that attacks
  from the same spot it occupied 4.5 s ago is rewound to that same spot by design — if the
  owner wants a push away from Amy in that case, that is a new mechanic to decide.
- **Afterimages of the rewind**: one clone per frame, faded in 0.25 s.

### 42.5 Verification (rule 6)
- `scripts/s70_harness/run_all.py` = **424 checks**, all green on the new tree; every S72 proof
  is red on HEAD: `speed` 13 red of 28, `dante72` 12 of 25, `glow` 6 of 9, `camera` 6 of 10,
  `ger` 8 of 14, `ghosts` 1 of 1. The S70/S71 scenarios (172 checks) still pass.
- Whole-repo `luau-compile`: the same 2 pre-existing failures (section 39.5). `luau-analyze` per
  changed file vs HEAD: identical diagnostics apart from line-number shifts and the Roblox-defs
  artifacts (the only new hint, an unused `guiModule` import in sally.luau, was removed).
- Indentation per file preserved (tabs in the tab files, spaces in morphs / dataStorage).
- Harness additions (workspace only): scenarios `speed`, `dante72`, `glow`, `camera`, `ger`,
  `ghosts`; `dump_tree.py` now also mirrors the camera, animator, indicators, Requiem client/server,
  StandShare, morphs and UNTRACKED files; mock: `Vector3.X/Y/Z`, Part `AssemblyLinearVelocity`,
  MeshPart inherits every Part property.

### 42.6 Behaviour notes for the owner
- Speed boosts of the future: `speedEffects.apply(player, "id", { walk = 1.2, run = 1.2, duration = 3 })`
  — never write `walkingSpeed` / `runningSpeed` for a timed boost again. Slows keep using the raw
  attributes as always (they are the base).
- The afterimages of the wingbeat exist only while the character carries `flying` (the server adds
  it at the jump and removes it at the end / hit): nothing appears during the bounce after a hit.
- Dante's landing i-frames are the classic tags (`iframes` + `invincibility`): invisible, no silhouette.
- The portraits are DATA: to make the health-bar portrait bigger / smaller change the `1.15` of
  `characterIconStats.dante` (keep the ratio 0.2212 between width and height to stay square).
- Not touched (found, reported): `movementGuard.server.luau` still has a `ñ` identifier (line 446)
  and does not compile — the server anti-cheat is NOT running; enabling it would change gameplay
  (rubber-banding), so it stays as is. `springHandler_HILLTOP.server.luau` has an extra `end`.
  `speedBoosts.evaluateSpeed` (client guardian of tag boosts) still floors the running speed at
  the tag value, which cancels running slows for tagged characters (Sally True, Dante, EXEs): a
  pre-existing behaviour, outside this request.

## 43. SESSION 73 (2026-12-31) — S73: DANTE GHOSTS PERFORMANCE · DEBUG OFF · STUN SOUND · BLADE GLOW · PORTRAIT POSITION · CREAM SPEED BOOST FX

### 43.1 Owner request (six items + a screenshot of the portrait + the Dante rig info sheet)
1. Dante's afterimages cause lag to the other players when there are too many residues: optimise.
2. Switch the debug off (not needed for now) but keep the file.
3. Dante's blows now play the "stun" sound (what attacks like Knuckles' punch do).
4. Look at the health bar: place the portrait so that it fits.
5. The Blade gets a luminous / laser-like effect only during the Quick Swing attack, gone afterwards.
6. Cream's ability gets a NEW effect besides the one it has: "Cream Speed boost", located in
   `ReplicatedStorage > Efectos nuevos de TD > Cream Speed boost`; visible while the speed is at
   its maximum and removed when the weak phase (reduced speed) starts.

### 43.2 Base
The session started on 29f8c13 with the S72 files still uncommitted; while the work was being
packaged the owner pushed the S72 zip as commit 83f23fd ("ewe", byte-identical to the delivery).
The S73 changes were rebased on top of it: HEAD 83f23fd = origin/main, and the S73 zip carries
ONLY the 6 code files below plus CACHE.md and LEARNING.md (8 files). From now on the S72 bench
scenarios are regression tests (old = HEAD passes too); their red-on-old proof stays in §42.

### 43.3 The fix — 6 files touched in S73
| # | File | Change | Bench |
|---|------|--------|-------|
| 1 | `StarterGui/client/DanteWingbeatGhosts.client.luau` | Lighter ghosts: only the BODY is cloned (anything under `Weapon` = 12 axe meshes, guitar, blade is skipped, parts smaller than 0.7 studs and invisible parts too; cap 18 parts); one image every 0.14 s (0.09), max 5 alive (12), lifetime 0.55 s (0.7); the fade is written 16 times per second instead of every frame. Worst case goes from ~360 MeshParts written every frame to ~80 written 16 times per second | `ghosts` X1–X9, X3b, X7b |
| 2 | `StarterGui/client/DanteMovementDebug.client.luau` + `Server/game/misc/DanteDebug.server.luau` | `local DEBUG_ACTIVO = false` + early return right after the prefix local: nothing is connected, the file stays complete. To switch the monitor on again change the `false` to `true` | `dante72` D26–D27 |
| 3 | `Server/game/abilities/dante.luau` | (a) A blow that lands plays `hit` + `stun` on the attacker through `soundEffects.playSound` (the same pair as Knuckles' punch; nothing when the blow whiffs); (b) `setBladeGlow` / `pulseBladeGlow`: during the Quick Swing the Blade gets a `PointLight`, two attachments + a `Beam` along the blade (magenta, 0.35 wide) and Neon material for `QUICK_SWING.GLOW_TIME` 0.45 s, then everything is destroyed and the original material / colour restored (remembered in a weak table) | `dante72` D20–D25 |
| 4 | `StarterGui/client/dataStorage.luau` | Health-bar portrait: same square (1.15 x bar height) but Y from -0.489 to 0.165 = it now spans the visible bar from top to bottom (the frame includes the username strip above the bar; with Amy's centre the top was cut by the screen edge) | `dante72` P5 |
| 5 | `StarterGui/client/abilities/abilityBasics/cream/speedBoost.luau` | New per-client effect: on `activateSpeedBoost` the template `Efectos nuevos de TD > Cream Speed boost` is cloned onto Cream's root (Attachment / ParticleEmitter / BasePart welded / Model welded; emitters on); it is removed when the server removes the tag `speedBoostEnabled` (= end of the strong phase, start of the weak one), on `deactivateSpeedBoost` and when the root leaves the game. One warning in the console if the template is missing. The server phases are untouched | `creamfx` F0–F8 |

### 43.4 Notes for the owner
- The debug switch also turns off the automatic safety nets that lived inside those two monitors
  (stats autocure, JumpPower restore after a stun, fallback sprint, per-frame collision guard of
  the rig). They were belts-and-braces for bugs fixed at the root in S42 / S43 / S57 / S72. If
  Dante ever "does not jump after a stun", "cannot run" or "slides oddly", set `DEBUG_ACTIVO = true`
  in both files before investigating anything else.
- Blade glow: server-side (like the UpperFire pulse of always). Tunables in dante.luau:
  `BLADE_GLOW_COLOR` (255,130,255), `BLADE_GLOW_LIGHT` 4, `BLADE_GLOW_RANGE` 10,
  `BLADE_GLOW_WIDTH` 0.35, `QUICK_SWING.GLOW_TIME` 0.45.
- Cream: the effect must exist in Studio with EXACTLY the name `Cream Speed boost` inside
  `ReplicatedStorage > Efectos nuevos de TD` (it is not in the repo: only `Amy Ring Portal` is).
  Every class works (the attach code is the one DarkFlash already uses). Phase 1 = tag
  `speedBoostEnabled` (6 s, speed 52 + i-frames); the effect disappears when phase 2 starts.
- The rig info sheet pasted by the owner (12499 descendants, Humanoid 165, sounds ids...) was
  read as context; nothing else of it was changed.

### 43.5 Verification
- Bench **457 checks**, all green on the new tree; the S73 proofs are red on HEAD (83f23fd):
  `dante72` (stun sound, blade glow, debug off, portrait position), `ghosts` (weapon excluded,
  cap, rate), `creamfx` (effect block).
- Whole-repo compile: the same 2 pre-existing failures. Analyzer: only Roblox-defs artifacts.
- Mock additions: `PointLight`, `Beam`, `WeldConstraint.Part0/Part1`, `Destroy()` sets Parent
  nil, `Clone()` re-points `PrimaryPart` to the copied part (all Roblox semantics).


## 44. SESSION 74 (2027-01-01) — S74: THE KIT (PURSUITCORE USER-CLASS) — PISTOL [F] · CHARGE UP [Q] · PASSIVES · ANTI-R15 BYPASS

### 44.1 Owner request (one message, with `nucleo.rar` = PursuitCore source dump + a Studio model dump of `Workspace.characters.thekit`)
"Dante is ready, time for The Kit. The Kit is a character from the same place as Dante; this time we
have all the information. Build it taking Dante as the base, but note that this one is NOT literally an
R15 — the anti-R15 [bypass] must still be applied — it is a custom-size rig. Its abilities, functions,
everything is in the data." Golden rules restated: fetch every query; zip = ONLY modified/created files
+ CACHE.md + LEARNING.md; registry and learning always in English; verify 100%.

### 44.2 Base
HEAD `b271b39` (2026-12-31, "okis"). That commit ALREADY contains the owner's own copies of the rig's
internal scripts under `Workspace/characters/thekit/` (`Animate.client.luau`, `KitPassivesClient/
init.client.luau`, `KitPassivesServer.server.luau`, `init.meta.json`). The port keeps them as the ID
drawers (and as the death-GUI template) but switches them OFF in game: everything the rig does in the
TD is driven from outside (the same rule as Dante). PursuitCore facts were read from the dump at
`StarterGui/CharacterMovesets/Users/The Kit/{Pistol,Charge Up}/init.luau` and
`GameModules/CharacterDescriptions.luau` (not part of the repo; nothing of it is shipped).

### 44.3 What The Kit is (source facts, verified in the dump and the model dump)
- PursuitCore **User-class survivor**, same family as Dante. Ficha: WalkSpeed 30, JumpPower 60,
  Health 15 (Fragile in TD terms: never revive-eligible).
- Rig (NOT R15): `HumanoidRootPart` Size (1.1114, 1.162, 1.0954), Humanoid `HipHeight = 1`
  (feet offset 1.581), `Torso` + Motor6Ds named Root / Head / LeftHand / RightHand / LeftFoot /
  RightFoot / Cape / Weapon. `Hurtbox` = MeshPart 3x6x3 welded to the root (collision group
  "Hurtbox" in the source; renamed `collision` by the morph like every PursuitCore rig).
  `Weapon.ChargeShot` = 1.5^3 yellow Neon with a Sphere `SpecialMesh` at scale 0 (the charge ball).
  Sounds in the root: Fire, Die, ChargeLoop, Charge, DoubleJump, BigFire, Jump.
- **Pistol [F, held]**: one bullet every 0.2 s in the look direction (`LookVector * 50`), FastCast
  speed 300. A hit on a Terminator sets ALL of its cooldowns to 0.5 s (those <= 0.5 including the
  ready ones = 0) + white Highlight 0.175 s. Releasing F puts the Pistol cd at 0.2. No firing while
  charging.
- **Charge Up [Q]**: with the cd ready -> cd 1.1 (Pistol blocked 1.1), Shoot animation at speed 0
  (first frame), ChargeShot ball grows 0 -> 1 over 1 s, sound Charge then ChargeLoop at 0.9 s,
  `Charged` at 1.0 s. Q while charged = cancel (cd 3). The next pistol shot is the charged one
  (BigFire sound, speed 150): stuns 2 s with knockback 25 from the pellet position (unless the victim
  has i-frames) and sets the Charge Up cd to 20. Death releases the charge.
- **Passives** (the owner's `KitPassivesClient`): double jump (second `JumpRequest` in the air:
  animation + `Jumping` state), death screen (clone `KitPassivesClient.KitDeath` to PlayerGui, sound
  after 0.25 s, texts T1/T2/T3 fade at 5 s over 4 s), low-health GUI effects disabled, custom rotation.
- Animation ids (rig drawers): idle 75493348165314, walk 95513773004112, run 137477861538137,
  jump 112522355894937, fall 104052851790726, die 109515885039822, downed 103616339976030,
  crawl 113559099172074, doubleJump 82146641661761 (KitPassivesClient.Animation). The Shoot
  animation id is NOT in the dump: `animations.thekit.shoot` ships as `{ 0 }` (unpublished).

### 44.4 Architecture — the Dante pattern applied to a non-R15 rig
Same "proxy-welded rig" as Dante (§41-§43): the player's invisible avatar is the physics proxy; the
rig is cloned as child `TheKitRig`, welded root to root (`NativeRigWeld`); the rig Humanoid is a
puppet (`Physics` state, support/jump states disabled on server AND client); all rig parts
non-collidable and in the ghost group `DanteBodyGhost`; the proxy root is shortened to the rig root
height so the proxy's HipHeight math equals the rig's; compat legs `leg1`/`leg2`; `Hurtbox` ->
`collision`. Everything that is Dante-specific in the shared code now reads "Dante OR The Kit"
(`proxyRig`), nothing of Dante changed behaviour (regression checks in the bench).
- **Anti-R15 bypass for a rig that is not R15 but uses R15 names**: `Server/global/
  RigConverter.server.luau` `stabilizeRigPhysics` destroys parts BY NAME (`HumanoidRootPart`, `Head`,
  `LeftHand`, `RightHand`, `LeftFoot`, `RightFoot`...). The Kit's custom rig uses exactly those names
  on its own parts, so without the bypass every one of them would be deleted. Fix: `isDanteChar` is
  also true for the tag `thekit` / attribute `TheKitRigAttached` / child `TheKitRig`, both destroy
  loops and the Heartbeat transparency enforcer skip `part:IsDescendantOf(proxyRig)`.
- The TD **jump cooldown** disables the proxy's `Jumping` state after the first jump, so the double
  jump cannot use `ChangeState(Jumping)`: `TheKitPassives` sets `hrp.AssemblyLinearVelocity.Y =
  JumpPower` (the S44 rescue technique) and asks the server for the sound (`thekitJumpSound`).
- Animator: `TheKitAnimator.client.luau` = mechanical port of `DanteAnimator` (generated by
  `scripts/gen_thekit_animator.py`, asserted substitutions; re-running it rewrites the file — edit the
  generator, not the output). New for The Kit: `ABILITY_POSE_FREEZE` (the charge pose = Shoot
  animation at speed 0, re-frozen each time it is re-launched), `OWN_TRACK_STATES` (the charge pose
  has its OWN track instance because it shares the id with `shoot`), `ABILITY_DATA_KEYS`
  (`shootCharge` reads the id of `shoot`), drawer source `KitPassivesClient.Animation` ->
  `doubleJump`.

### 44.5 Files — 14 modified + 6 new (all in the S74 zip with CACHE.md, LEARNING.md and the guide)
| # | File | Change |
|---|------|--------|
| 1 | `Server/game/morphs.server.luau` | `"thekit"` in `characterNames`; `createDisplayFolder`: health 15; `THEKIT_*` constants, `resolveTheKitRig()` (case/space-insensitive, accepts a StarterCharacter container or the model itself), `restoreTheKitProxyRoot`, `attachTheKitRig(player, character, humanoid, hrp, rigClone) -> density?` (steps [0]-[9] ported from Dante: stats walk16/run30/jump60 -> tags + attribute; rig scripts off; parts ghost; rig Humanoid puppet; parent `TheKitRig`; root CFrame; `NativeRigWeld`; `Hurtbox` -> `collision`; ghost group; root shortening + `TheKitBaselineHip`/`TheKitFeetOffset`/`TheKitRigHipSpec`; compat legs; proxy unlocked). Handler: rig clone + proxy density locals, `restoreTheKitProxyRoot` for other morphs, `reportSelectionError(..., "thekit-rig-missing")`, `hidePlayerParts(currentCharacter, danteRigClone or theKitRigClone)`, friction loop over `proxyRig`. |
| 2 | `Server/global/RigConverter.server.luau` | `proxyRig = danteRig or theKitRig`; `isDanteChar` also for tag `thekit` / `TheKitRigAttached`; destroy loops + transparency enforcer skip the proxy rig. |
| 3 | `Server/game/abilities/init.luau` | `pcall` require of `script.thekit`; handlers `thekitFire(player, direction)`, `thekitChargeUp(player)`, `thekitJumpSound(player, kind)`. |
| 4 | `Server/game/abilities/thekit.luau` (NEW) | Server module: `fire`, `chargeUp`, `jumpSound`, projectile simulation, hit effects, death release, boot print. |
| 5 | `Server/game/revives.luau` | `isEligibleForRevive`: tag `thekit` -> false (Fragile: downed.server sends The Kit straight to death). |
| 6 | `Server/game/rounds.luau`, `Server/game/actions.server.luau` | `"thekit"` in the tag-cleanup `characterNames`. |
| 7 | `StarterGui/client/dataStorage.luau` | names + survivors, stats `{ -0.2, 16, 6, 30 }`, icon tables, `abilityIcons.thekitPistol = 103358458453990`, `thekitChargeUp = 140710221632095`, `animations.thekit` (shoot = 0, doubleJump), boot report of pending keys. |
| 8 | `StarterGui/client/abilities/init.luau` | proxy-rig branch also for `thekit` (no arm1/arm2 waits); `COOLDOWN_TO_ABILITY`; slots `pistol` (F / ButtonR2) and `chargeUp` (Q / ButtonB). |
| 9 | `StarterGui/client/abilities/abilityBasics/init.luau` | router branch `thekit` -> `require(script.thekit).setTheKitVariables(...)` (11 arguments, same contract as Dante). |
| 10 | `StarterGui/client/abilities/abilityBasics/thekit/{init,pistol,chargeUp}.luau` (NEW) | Client modules: buttons, cooldown pairs, `shared.charging/charged`, server echo listener, hold-to-fire loop (0.2 s), charge press/cancel, optimistic pose. |
| 11 | `StarterGui/client/TheKitAnimator.client.luau` (NEW) | External animator (generated from Dante's). |
| 12 | `StarterGui/client/TheKitPassives.client.luau` (NEW) | Double jump, death screen, client-side rig Humanoid neutraliser, fallback collision sweep. |
| 13 | `StarterGui/client/healthbars/shortcuts.luau` | `characterInfo.thekit = { "thekitPistol", "thekitChargeUp", nil, UDim2.new(-0.03,0,0,0) }`. |
| 14 | `StarterGui/client/CharacterLoadoutGUI.client.luau` | `ALLOWED_SKILLS_PER_CHARACTER.thekit = {"punch","block","speedBoost"}` (assumption), `NATIVE_SKILLS_MAP`, `CHARACTER_SLOTS_CONFIG` ("Pistola [F]", "Cargar Disparo [Q]"). |
| 15 | `StarterGui/client/selection/init.luau` | height `thekit = 4.4`. |
| 16 | `Client/Camara de OM.client.luau` | `STILL_CAMERA_TAGS.thekit = true` (still camera from the root, like Dante). |
| 17 | `StarterGui/client/DanteInstallCheck.client.luau` | Help texts for the server codes `thekit-rig-missing` / `thekit-rig-broken`; the console line now reads "Dante / The Kit". |

### 44.6 Server ability module (`Server/game/abilities/thekit.luau`)
- Constants (edit here): charge cd 1.1 at start / 20 after the charged shot / 3 on cancel; pistol
  0.2 release; `CHARGE_TIME` 1.0; `FIRE_INTERVAL` 0.2 (server rate limit `FIRE_MIN_GAP` 0.17);
  speed 300 / 150 charged; hit radius 5; max range 400; 30 Hz simulation with 4 sub-steps per step;
  stun 2 s; knockback 25 for 1 s (`power` (150000, 0, 150000)); EXE cooldown delay 0.5; flash 0.175.
- `DAMAGE_VALUES.TheKitStun = 0` (the charged shot stuns without damage). `delayExeCooldowns(victim)`:
  running cooldowns with <= 0.5 s left are set to 0.5 (`cooldowns.setCooldown`), ready abilities get
  a new 0.5 s cooldown by name (`cooldowns.createCooldown`) — in the TD a ready cooldown has NO
  instance, unlike PursuitCore's persistent NumberValues.
- Projectile: server simulation of the FastCast (world raycast excluding characters/decoys; victims =
  parts `collision` / `blockHitbox` of exe/decoy models within radius 5 of the pellet each step);
  a small anchored Neon ball is the cosmetic bullet; it stops at the first hit or wall.
- Death watcher on `ReplicatedStorage.displayPlayers.<player>.health` (`WaitForChild("health", 30)`
  because morphs parents the folder before creating `health`): 0 -> release the charge + Die sound.
- Message schema (remote `abilities`): client -> server `thekitFire(direction)`,
  `thekitChargeUp()`, `thekitJumpSound("Jump"|"DoubleJump")`; server -> owner
  `thekitChargeState("charging"|"charged"|"none")`.
- Console: `[THEKIT-ABILITIES-SV] S74 ...` (boot), `[MORPHS][THE KIT] [S74] ...` (attach).

### 44.7 Client
- `abilityBasics/thekit/init.luau` `setTheKitVariables(abilitiesGui, displayPlayers, character, stats,
  humanoid, humanoidRootPart, abilitiesRemote, dataStorage, shortcuts, script.thekit, collectionService)`:
  buttons `pistol` / `chargeUp`, cooldown pairs `thekitPistolCooldown` / `thekitChargeUpCooldown`,
  `shared = { charging, charged }`, listener of `thekitChargeState` -> `chargeUp.onChargeState`, then
  `shortcuts.setAbilityCooldowns(...)` (framework cancels on downed / dead / stunned / grabbed).
- `pistol.luau`: Begin starts the loop, End/Cancel stops; a shot is skipped while `shared.charging`
  or the pistol cooldown exists; each shot sets `rig.TheKitAnimOverlay = "shoot"` and sends
  `thekitFire(LookVector * 50)`. `cancelPistol()` for the framework.
- `chargeUp.luau`: Begin only; local cooldown guard + optimistic pose (`TheKitAnimOverride =
  "shootCharge"`) until the server echo arrives; `onChargeState` sets `shared`, the pose and the icon.
- `TheKitPassives.client.luau`: binds the rig (tag `thekit` + CharacterAdded + polling up to 45 s),
  neutralises the rig Humanoid on the client too, double jump (`AssemblyLinearVelocity.Y = JumpPower`,
  overlay `doubleJump`, sound via server), death screen (`KitDeath` clone, sound after 0.25 s, fade
  at 5 s over 4 s, re-armed when health > 0).
- Animator attributes on the rig: `TheKitAnimState` (what plays, debug), `TheKitAnimOverlay`
  (one-shot: `shoot`, `doubleJump`), `TheKitAnimOverride` (sustained: `shootCharge`),
  `TheKitAnimateBuild = "S74-ext"`. Tag `TheKitAnimCarga` = alternative trigger of the charge pose.

### 44.8 Studio TODOs for the owner (things the zip cannot do)
1. Rig model in `Workspace > characters > thekit` (the repo already has its scripts there; morphs
   moves `Workspace.characters` to ServerStorage when the game starts). Accepted shapes: the model
   itself with a Humanoid, or a container `thekit` / `The Kit` with a child `StarterCharacter` that
   is the rig. Its `Hurtbox` must keep that name (it becomes `collision`), its root must be
   `HumanoidRootPart`. If it is missing, choosing The Kit does nothing and the console shows
   `thekit-rig-missing` (the install check prints the help text).
2. OPTIONAL preview: `ReplicatedStorage > dummies > selection > thekit dummy` (the carousel shows it;
   without it the selection screen just skips The Kit's preview with a warning, and the external
   animator animates a Workspace model named `thekit dummy` with the idle only).
3. Animations: every id in `dataStorage.animations.thekit` is PursuitCore's. If they do not load in
   your game (private assets), re-upload and replace the ids. `shoot` is unpublished (`{ 0 }`):
   until an id is set, shots fire without the arm animation and the charge shows no pose (the bench
   proves nothing errors: group H). Set it to The Kit's Shoot animation id.
4. Sounds in the rig root (Fire, BigFire, Charge, ChargeLoop, Die, Jump, DoubleJump) and the ability
   icons: if they are private to PursuitCore, replace them in the rig / `dataStorage.abilityIcons`.
5. `KitDeath` must stay inside `KitPassivesClient` (the death screen is cloned from there).

### 44.9 Assumptions (stated, easy to change)
- Health 15 -> Fragile (no revives) — from the rig's Humanoid in the dump; `morphs` sets it and
  `revives` enforces it.
- `ALLOWED_SKILLS_PER_CHARACTER.thekit = { punch, block, speedBoost }` = Dante's set (no data).
- Stats entry `{ -0.2, 16, 6, 30 }` = offset, walk speed, jump, run speed (the rig's WalkSpeed 30 is
  the run speed; the walk speed is the TD default 16 like every character).
- The last-man-standing music falls back to Amy's (`MUSIC_CONFIG[base] or MUSIC_CONFIG["amy"]` in
  `Server/modules/AmyMusicManager.luau`): no music id for The Kit in the dump. To give it one, add
  a `["thekit"]` entry there (Dante has his own at line 37).
- Portrait tables (health bar, game over, player list) copy Dante's square-portrait values.
- Omitted on purpose (no TD equivalent): auto-aim (`AbilityCancelFlag`), points every 5 shots,
  XP awards, the zombie's `HitEvent`.

### 44.10 Verification (rule 6)
- `luau-compile` (Luau 0.680) on the 20 touched files: all compile. `luau-analyze` on the 6 new files
  with the Roblox globals declared (`scripts/analyze.py`): 0 findings (the 4 `session.ready` notes
  inherited from Dante's animator were fixed by declaring `ready = false` in the session table).
- Behaviour bench `scripts/tests/thekit_s74.luau` on the REAL sources with the instance/scheduler
  mock: **156 checks, 0 failed** — A morphs attach (real slices), B RigConverter bypass (The Kit
  protected, Dante regression, plain R15 still destroyed), C revives Fragile, D server module with the
  REAL cooldowns module, E client ability modules, F passives, G animator (idle/walk/run, shoot
  overlay, charge pose own frozen track, release, double jump, death preempt), H animator with the
  shoot id unpublished (the repo's shipped default).
- Real bugs caught by the bench and fixed: the first shot of a session was rejected by the rate
  limiter (`lastShotAt = 0` -> `-math.huge`); the death watcher looked for `health` before morphs
  created it (`WaitForChild`).
- Not verifiable here: Studio visuals (portrait fit, selection dummy framing), private assets,
  the real feel of the knockback. The owner's playtest is the final check.

### 44.11 Line index (S74 markers)
morphs 97 / 180 / 428-430 (constants) / 438 `resolveTheKitRig` / 461 `restoreTheKitProxyRoot` / 476
`attachTheKitRig` / 907-914 handler / 1342 attach call / 1755-1757 proxy rig ref · RigConverter
57-67 · abilities/init 43 + 610-618 · revives 89 · rounds 72 · actions 41 · dataStorage 30, 39, 100,
299, 356, 410, 467, 932-935, 1500, 1715-1730 · abilities/init (client) 91-93, 650-651, 862-866 ·
abilityBasics/init 75-80 · healthbars/shortcuts 131-132 · CharacterLoadoutGUI 393, 421, 569 ·
selection/init 193 · Camara de OM 251 · DanteInstallCheck 169-172, 178.


## 45. SESSION 75 (2027-01-01) — S75: THE KIT · "CANNOT RUN" FIXED · ANIMATIONS · DEBUG ON · +20 % SPEED · SENSE · DEATH EXPLOSION · JUMP 1.5 s · LMS MUSIC

### 45.1 Owner request (one message)
1. The missing animation ids (re-uploaded by the owner): Kit_DoubleJump 130191317098822, Kit_Fall
   116696852855395, idle 122813350321556, jump 107256595159518, run 105155644800429, walk
   135425408702982, shoot 83796216166224.
2. "Apply the debug mode" — and The Kit cannot run (maybe cannot jump either).
3. Permanent buff: The Kit is 20 % faster than the other survivors (even than Dante).
4. New passive: The Kit sees the RED OUTLINE of a nearby killer, only while the killer is behind a
   wall or invisible (anti-camping), like Rouge's sensor drawing.
5. The double jump is buffed: 20 % more altitude.
6. The survivors' jump (the jump cooldown) goes from 1.8 s to 1.5 s, as in PursuitCore.
7. The Kit's last-survivor music: 134172325656985, 3 min, matched to the LMS match timer; Dante's
   timer is wrong too.
8. On death The Kit explodes into pieces (the model's parts fly away), as in PursuitCore.

### 45.2 Base
HEAD `3267e23` ("aja", 2027-01-01) = the S74 zip applied byte for byte by the owner (22 files
identical to the S74 delivery). The S75 changes sit on top of it: 9 modified files.

### 45.3 The bug "The Kit cannot run" — root cause (found, reproduced, fixed)
- The TD's GENERIC client animator (`StarterGui/client/animator/animationTables.luau`) builds the
  proxy's tracks from `dataStorage.animations.<name>` reading FIXED POSITIONS: `run[2]` (sprint),
  `idle[2]`/`walk[2]`/`run[3]` (injured), `idle[3]`/`walk[3]`/`run[4]` (exe). Dante's entry repeats
  its id 3-4 times for that reason (S46 convention). The S74 entry for The Kit had ONE id per list,
  so `mainAnimations.sprint / injured* / exe*` were nil.
- `playerSounds/init.luau` then does `shortcuts.linkAnimationFootsteps(mainAnimations.injuredWalk, …)`
  and `mainAnimations.sprint.Changed:Connect(…)` -> error -> the client's "morphed" flow
  (`animator/init.luau`) dies BEFORE `movement.setRunningMechanic` (LeftShift / L2 / run button are
  never bound) and `movement.setMovementAttributes` (walk speed / jump power watchers). Result: The
  Kit walks at the plain speed and cannot run. Same failure family as Dante's S42 bug (then a
  `WaitForChild("leg1")`).
- Fix: `animations.thekit` now carries the owner's ids in the Dante shape (idle x3, walk x3, run x4)
  and the boot report of `dataStorage` checks that shape and warns "The Kit NO PODRA CORRER" if a
  list is short. The external `TheKitAnimator` is unaffected (it reads `[1]`).
- Lesson recorded in LEARNING.md: the proxy characters feed TWO animators; whatever the generic one
  indexes by position must exist in `dataStorage`.

### 45.4 Files — 9 modified (all in the S75 zip with CACHE.md, LEARNING.md and the guide)
| # | File | Change |
|---|------|--------|
| 1 | `StarterGui/client/dataStorage.luau` | `animations.thekit` with the owner's ids (idle/walk x3, run x4, jump, fall, shoot, doubleJump; `stunned` = new idle id) + shape check in the boot report. |
| 2 | `StarterGui/client/TheKitAnimator.client.luau` | Regenerated (BUILD S75): `DEFAULT_IDS` = the owner's ids (last-resort source). |
| 3 | `Server/game/morphs.server.luau` | Speed passive: `applyTheKitSpeedPassive` / `removeTheKitSpeedPassive` + helpers (`THEKIT_SPEED_ID = "thekitPassive"`, `THEKIT_SPEED_MULT = 1.2`); applied right after `attachTheKitRig`, removed when the same character morphs into someone else. |
| 4 | `Server/game/abilities/thekit.luau` | BUILD S75: death explosion `explodeKitRig` (joints and weld gone, hitbox and rig Humanoid removed, rig -> `workspace.TheKitDebris`, pieces fly and bounce, Debris 6 s), `onKitDeath` once per character (`TheKitDeathHandled`), watcher of the tag `dead`. |
| 5 | `StarterGui/client/TheKitPassives.client.luau` | BUILD S75: double jump velocity x `sqrt(1.2)` (+20 % altitude); new `setupSense` (red `KitSenseHighlight` on killers tagged `exe` within 60 studs that are occluded or invisible); the collision sweep stops when the rig leaves the character. |
| 6 | `StarterGui/client/default.luau` | `SetJumpCooldown`: `JUMP_COOLDOWN = 1.5` for survivors, `EXE_JUMP_COOLDOWN = 1.8` for killers (the three waits). |
| 7 | `Server/modules/AmyMusicManager.luau` | `MUSIC_CONFIG.thekit` (134172325656985, 180 s); Dante's `duration = 0` = the game measures the real length of the track. |
| 8 | `StarterGui/client/DanteMovementDebug.client.luau` | `DEBUG_ACTIVO = true`; the monitor follows The Kit too (tag `thekit`, child `TheKitRig`, `TheKit*` attributes); panel header names the character; SCRIPT_BUILD S75. |
| 9 | `Server/game/misc/DanteDebug.server.luau` | Same on the server (both tags hooked, `kitAttr` reads either prefix); SCRIPT_BUILD S75. |

### 45.5 How each request works (tunables)
- **Speed +20 %**: through the SPEED LEDGER (S72) — `speedEffects.apply(player, "thekitPassive",
  { walk = 1.2, run = 1.2, duration = math.huge })`. The base attributes stay 16 / 30 because two
  guardians of the client pull them back (`speedBoosts` resets a runningSpeed above 30; the
  Heartbeat of `movement.luau` clamps to 16 / 30); the ledger publishes `SpeedScaleWalk` /
  `SpeedScaleRun = 1.2` and the real WalkSpeed is 19.2 walking, 36 running (Dante runs 31.5 / 33 in
  LMS). Other boosts multiply on top (shield, skills). The entry dies with the character; morphing
  the same character into another class removes it. Edit `THEKIT_SPEED_MULT` in morphs.
- **Double jump +20 % altitude**: height grows with the square of the take-off speed, so the
  velocity is multiplied by `sqrt(1.2)` = 1.095 (x1.2 on the velocity would give +44 %). Edit
  `DOUBLE_JUMP_HEIGHT_BONUS` in TheKitPassives.
- **Sense** (`setupSense`): every 0.15 s, each model tagged `exe` (killers and their decoys) within
  `SENSE_RANGE` (60 studs) of The Kit's head; hidden = tag `invisible`, or all body parts >= 90 %
  transparent, or every ray (root, +1.5, -1, head) blocked by something that is not a character
  (`RespectCanCollide`, other players' characters excluded). Hidden -> a red, outline-only,
  always-on-top Highlight `KitSenseHighlight` parented to the killer (client-side: only The Kit's
  player sees it). In sight -> removed. Stops and cleans up when The Kit dies or changes.
- **Death explosion** (server, `thekit.luau`): on the panel health reaching 0 or the tag `dead`
  (whichever first): charge released, sound Die, then the rig's Motor6Ds / Welds / WeldConstraints
  are destroyed, the `collision` hitbox and the rig Humanoid are removed, the rig is renamed
  `TheKitDebris` and parented to the Workspace (it outlives the character), each visible piece gets
  `CanCollide`, group `Default`, an outward + upward velocity (14-30 / 20-38 studs/s) and a random
  spin; invisible pieces fly without colliding; `Debris` removes everything after 6 s. Constants
  `EXPLODE_*` at the top of the module.
- **Jump cooldown**: the wait after landing in `default.SetJumpCooldown` is 1.5 s for everyone
  without the tag `exe`; killers keep 1.8 s.
- **LMS music**: `MUSIC_CONFIG.thekit` (3 min). `duration` is what `activateLMS` writes into
  `settingsDisplay.ingameTimer` (the match timer). With `duration = 0` the module waits for the
  sound to load and uses `math.ceil(TimeLength)`: Dante's timer now equals his real track length
  (the asset is private: it cannot be measured outside the game).
- **Debug mode**: `DEBUG_ACTIVO = true` in both Dante monitors (off since S73). They now also follow
  The Kit: same tag hook for `thekit`, rig child `DanteRig` or `TheKitRig`, attributes
  `DanteXxx` or `TheKitXxx` (`kitAttr`), panel header "THE KIT · DEBUG MOVIMIENTO (F8)". The
  safety nets inside them (stats autocure, JumpPower restore, fallback sprint, collision guard)
  therefore also cover The Kit. Logs are muted with `workspace:SetAttribute("DanteDebug", false)`.
  The OTHER debug switch of the game (`ReplicatedStorage.settingsDisplay.debugMode`, a BoolValue
  in Studio) is not touched by code.

### 45.6 Verification (rule 6)
- `luau-compile` (0.680) on the 9 files: all compile. Analyzer (`scripts/analyze.py`) on the six
  files with logic changes: 0 findings (`default.luau` and `dataStorage.luau` only show their
  pre-existing style notes).
- Regression bench `scripts/tests/thekit_s74.luau`: 156 checks, 0 failed (expectations updated for
  BUILD S75 and the new double-jump velocity).
- New bench `scripts/tests/thekit_s75.luau` on the REAL sources: **109 checks, 0 failed** —
  I real `dataStorage` + real `animationTables` (every track exists; proof that the S74 shape left
  seven nil and that `sprint.Changed` throws), J real `speedEffects` + real `movement` (19.2 / 36,
  base untouched, entry never expires, boosts multiply; proof that a base of 36 / 19.2 is clamped by
  the two guardians), K death explosion, L sense (wall, sight, invisible by tag and by transparency,
  range, survivors ignored, cleanup), N real `SetJumpCooldown` (1.5 s survivors, 1.8 s EXE),
  O real `AmyMusicManager.activateLMS` (timer 180 for The Kit, real length for Dante),
  P both debug monitors on The Kit and Dante.
- Mock fixes made for these tests (engine semantics): `AnimationTrack:Play` bound to the track
  implementation, `H.pump` (frames without waiting threads), `game.Players` dot access,
  `BasePart.Position` falls back to the default CFrame, `IsDescendantOf` / `IsAncestorOf`,
  `NumberSequenceKeypoint` / `ColorSequenceKeypoint`.
- Not verifiable here: the look of the explosion and the outline in Studio, the real audio length,
  whether the re-uploaded animations load for other players (group ownership).

### 45.7 Notes for the owner
- The animations that were NOT re-uploaded keep the PursuitCore ids: `downed` (downed + crawl),
  `dead` (die), `grabbed`, `hallucinating`, `land` (generic). If they do not load, re-upload them
  too and replace the ids in `dataStorage.animations.thekit`.
- To turn the debug off again: `DEBUG_ACTIVO = false` at the top of the two monitor files.
- The Kit's walk/run speeds in `dataStorage.characters.thekit` stay `{ -0.2, 16, 6, 30 }`: the +20 %
  is a multiplier on top (see 45.5). Do not write 19.2 / 36 there: the client's guardians would
  undo it.

### 45.8 Line index (S75 markers)
dataStorage `animations.thekit` (1503-1525) + boot shape check (1733-1751) · TheKitAnimator BUILD
(83), `DEFAULT_IDS` (92-105) · morphs `THEKIT_SPEED_ID` (485), `applyTheKitSpeedPassive` (508),
`removeTheKitSpeedPassive` (532), handler calls (985, 1423) · thekit.luau `EXPLODE_*` (117-121),
`explodeKitRig` (537), `onKitDeath` (607), `watchDeadTag` (620) · TheKitPassives constants (66-74),
`setupSense` (320-456) · default.luau `JUMP_COOLDOWN` (535-536) · AmyMusicManager `MUSIC_CONFIG`
dante / thekit (40-42) · DanteMovementDebug `MONITORED_TAGS` + helpers (96-118), `watchCharacter`
(1340) · DanteDebug.server helpers (50-70), tag hooks (465).

---

## 46. SESSION 76 (2027-01-01) — S76: THE KIT · CLIENT BULLETS WITH DAMAGE · AIM ANYWHERE · REAL SHIFTLOCK WHILE FIRING · RETRO ANIMATIONS · SAVE & LOAD (BETA) · ANTI-RAGDOLL FIX · JUMP 1.5 s FOR KILLERS TOO

### 46.1 Owner request (one message, 8 points)
1. The 1.5 s jump cooldown is for the killer too (S75 had kept 1.8 s for EXEs).
2. The `fall` animation does not play on the spring (trampoline), "and I think when Kit is falling too".
3. The animations do not have PursuitCore's retro style any more — keep it for The Kit.
4. With the OM shiftlock on, it becomes a REAL shiftlock only while Kit is firing.
5. Kit shoots diagonally / in front / downwards wherever the camera looks, except near the camera's pitch
   limits (no bullet there); the bullets now DAMAGE the killer; the charged bullet deals 25 to 45 depending
   on the distance travelled.
6. Death explosion: the pieces must fly off noticeably and ALL of them must roll on the floor.
7. The shots must always leave The Kit's body ON THE CLIENT; the server only validates whether he fired
   (the original script says so) — fix the hitbox desync while walking.
8. New beta ability "Save & Load": create the "save file"; on death the text must be "presiona espacio para
   continuar"; "no puedes volver a intentarlo" only when no save is detected; on death Kit returns to the
   save point, the save is consumed and the ability goes on a 30 s cooldown.
9. Fix the anti-ragdoll (characters trip into ragdoll when they should not); do NOT touch the game's
   intentional stun ragdoll.

### 46.2 Base
`origin/main` at `b84ceaf` (= S75 applied by the owner), fetched again before packaging. No pull was needed.

### 46.3 How each point works (tunables in brackets)
| # | What was done | Where |
|---|---|---|
| 1 | `default.luau`: the EXE exception (`EXE_JUMP_COOLDOWN = 1.8`) removed; the three waits use `JUMP_COOLDOWN = 1.5` for everyone. | `default.luau` (535) |
| 2 + 3 | Animator regenerated with the retro rules of the rig's original `Animate`: instant cuts between stop / walk / run / jump / fall (`FADE_IN = 0`, other states `BASE_FADE = 0.15`), 0.4 s after a jump before the fall (`JUMP_MIN_TIME`), footsteps on every `KeyframeReached` of walk / run / crawl from `HumanoidRootPart.FeetAttach`. FALL FIX: the sustained base states (idle / walk / run / fall / crawl / downed / stunned / grabbed) are forced `Looped = true` and re-played by the per-frame net if their track stops — the re-uploaded `Kit_Fall` asset had lost its loop mark, so a single 0.5 s pass ended and the body dropped to the default pose while still in the air (that is the "spring" and "falling" case). | `TheKitAnimator.client.luau` (114-150, 784), generator `scripts/gen_thekit_animator_s76.py` |
| 3 (body) | Retro TURN, port of `KitPassivesClient`: `Humanoid.AutoRotate = false` and on every change of `MoveDirection` the root snaps with `CFrame.lookAt` (the TD camera already turned the body, but smoothed). Skipped while the game owns the body (tags ragdolled / grabbed / stunned / downed / dead / pickups / pushed) and while the Pistol aims. | `TheKitPassives.client.luau` `setupRetroRotation` (189) |
| 4 | While F is held and the mouse is locked (`UserInputService.MouseBehavior == LockCenter`, i.e. the OM lock is on — on touch it is always on), the Pistol turns the body to the camera's yaw every frame and sets the attribute `TheKitAiming`; the OM camera stops turning the body towards the move direction while that attribute is set. Releasing F clears it. | `pistol.luau` `setAiming` / `rotateToCamera` (138-164), `Camara de OM.client.luau` (688) |
| 5 | Aim direction = `workspace.CurrentCamera.CFrame.LookVector`; no shot when the pitch is beyond `AIM_MAX_PITCH_DEG = 70` (the OM camera clamps at 78). The bullet is born at the rig's `Weapon` (+1.5 studs ahead) and converges with the camera's aim point (first wall or 120 studs). DAMAGE: normal bullet `stunning.ApplyDamage(victim, "TheKitPistol")` = 1.6 (the TD convention 1 x 1.6); charged bullet = stun 2 s + `{ key = "TheKitChargedShot", value = n }`, n linear from 45 at 20 studs or less to 25 at 150 studs or more. | `pistol.luau` `shoot` (174), `thekit.luau` `applyHit` / `chargedDamageFor` (381-418) |
| 6 | Every joint type is destroyed (`JointInstance`, `WeldConstraint`, `RigidConstraint`, `BallSocketConstraint`, `HingeConstraint`); each piece gets `SetNetworkOwner(nil)` BEFORE its impulse (parts around a player are simulated by that player's client, which overwrote the server's velocity — that is why only one piece moved); outward 18-36 + up 22-42 studs/s, spin +-10 rad/s on the three axes, visible pieces collide (`Default` group) so they all roll. Reference: `LocalEffectsModule/DebrisThrower.luau` of the dump (the dump has no Kit-specific gib routine). | `thekit.luau` `explodeKitRig` (608-698) |
| 7 | The server no longer simulates the projectile. Protocol: client `thekitFire(direction)` (validation: alive, not charging, 0.17 s rate limit) opens a shot; the client's pellet (`TheKitPellet`, 120 steps/s, 300 / 150 studs/s) scans `GetPartBoundsInRadius(pos, 5)` over the `collision` / `blockHitbox` parts of models tagged exe / decoy and sends `thekitHit(model, position)` once; the server validates it (open shot < 3 s, target exe / decoy, hitbox within 5 + 6 studs at ANY depth, impact within 60 degrees of the fired direction, line of sight to the shooter, 0.05 s hit rate limit) and applies the effect once per shot. Other players draw the bullet from the gun of the rig THEY see through `thekitShotVisual(shooterCharacter, origin, direction, charged)`. The remote throttle of the dispatcher exempts `thekitHit` (point-blank the report travels in the same frame as the shot and was dropped). | `TheKitPellet.luau`, `pistol.luau` `findHitAt` / `reportHit` (114-171), `thekit.luau` `fire` / `hit` (435-520), `abilities/init.luau` (616, 714), `TheKitPassives.client.luau` `setupShotVisuals` (566) |
| 8 | Save & Load (the dump only describes it; implemented as an in-round checkpoint). Key E / ButtonX (Slot3 "save", icon provisional `thekitSave`). E = `thekitSave`: the server stores the root's CFrame and creates the "file": a neon yellow sphere `TheKitSavePoint` (anchored, intangible, `PointLight` + billboard "SAVE"); attribute `TheKitSaveReady = true` (the slot icon lights up). Saving again MOVES the save (one per player). Death with a save (inside a round): the body does not explode, `TheKitLoadPending = true` + `TheKitLoadUntil` (server clock deadline); the death screen replaces its "You cannot retry" line with `PRESIONA ESPACIO PARA CONTINUAR` + countdown; SPACE / ButtonA / touching the screen sends `thekitLoad`: the root goes back to the saved CFrame, the health bar returns to `maxHealth`, which makes the REAL `downed.server` revive him (`handlePlayerRevived`: tag alive, root unanchored, the TD revival bonus = i-frames + speed for every revived player), the death marks are cleared, the spectator screen is hidden if it had appeared, the save is consumed and `thekitSaveCooldown` = 30 s starts. No key within `LOAD_WINDOW = 5 s` (shorter than the TD's 6 s spectator delay): real death (Die sound + explosion) and the screen returns to the normal text. The round loop counts a waiting Kit as a survivor (the round does not end while he can still continue). Saves are cleared on round start, on a new body, on leave; outside a round (no `in-game` tag) there is no save and no wait (Studio bypass). | `thekit.luau` `save` / `load` / `onKitDeath` (787-905), `save.luau`, `thekit/init.luau`, `abilities/init.luau` (653, 870), `dataStorage.luau` (938), `CharacterLoadoutGUI.client.luau` (421, 573), `rounds.luau` (363), `TheKitPassives.client.luau` `applyDeathMode` / `showDeathGui` / `requestLoad` (363-560) |
| 9 | Anti-ragdoll rewritten: while the game does not ask for forced physics (tags ragdolled / Pickup / grabbed / trophyGrabbed / SilverGrabbed / chokeGrabbed / pushed) the states `FallingDown` and `Ragdoll` are DISABLED (nobody can trip) and re-disabled if another script turns them on; a `StateChanged` connection + the Heartbeat loop recover any forced fall through the only legal exit (`ChangeState(GettingUp)`, never `Running`), zero the angular velocity, keep the gyro (9e9, 0, 9e9), clear `PlatformStand` / `Sit` and re-enable Motor6Ds. With one of those tags the trip states come back and the gyro lets go: the stun ragdoll works exactly as before. | `Anti-Ragdoll.client.luau` (43-141) |

### 46.4 Files — 13 modified + 2 created (all in the S76 zip with CACHE.md, LEARNING.md and the guide)
Modified: `Client/Camara de OM.client.luau`, `Server/game/abilities/init.luau`, `Server/game/abilities/thekit.luau`,
`Server/game/rounds.luau`, `StarterGui/client/Anti-Ragdoll.client.luau`, `StarterGui/client/CharacterLoadoutGUI.client.luau`,
`StarterGui/client/TheKitAnimator.client.luau`, `StarterGui/client/TheKitPassives.client.luau`,
`StarterGui/client/abilities/abilityBasics/thekit/init.luau`, `StarterGui/client/abilities/abilityBasics/thekit/pistol.luau`,
`StarterGui/client/abilities/init.luau`, `StarterGui/client/dataStorage.luau`, `StarterGui/client/default.luau`.
Created: `StarterGui/client/TheKitPellet.luau` (ModuleScript), `StarterGui/client/abilities/abilityBasics/thekit/save.luau` (ModuleScript).

### 46.5 Message map of The Kit (remote "abilities")
CLIENT -> SERVER: `thekitFire(direction)` · `thekitHit(model, position)` · `thekitChargeUp()` · `thekitJumpSound(kind)` ·
`thekitSave()` · `thekitLoad()`.
SERVER -> CLIENT: `thekitChargeState(state)` (owner) · `thekitShotVisual(shooterCharacter, origin, direction, charged)` (everyone else).
Character attributes set by the server: `TheKitDeathHandled`, `TheKitExploded`, `TheKitSaveReady`, `TheKitLoadPending`,
`TheKitLoadUntil`; by the client: `TheKitAiming` (the Pistol while firing with the lock).
Cooldowns: `thekitPistolCooldown`, `thekitChargeUpCooldown`, `thekitSaveCooldown` (30 s after a load).

### 46.6 Assumptions (stated, easy to change)
- Key of Save = E / ButtonX (Dante uses E for Slot1, the TD convention for Slot3 is free here).
- Normal bullet = 1.6 damage (the TD base convention). Charged: 45 near (<= 20 studs) -> 25 far (>= 150).
- Pitch limit for shooting = 70 degrees (camera limit 78).
- Load window = 5 s, load restores the FULL bar, the TD revival bonus (i-frames + speed) applies on load.
- The save marker is visible to everyone (survivors and killer); make it owner-only if wanted.
- The death text is in Spanish (`PRESIONA ESPACIO PARA CONTINUAR`, the owner's words); constant `CONTINUE_TEXT`.
- Icon of the save slot is provisional (reuses `creamHeal`'s id) — replace `abilityIcons.thekitSave`.

### 46.7 Verification (rule 6)
`scripts/harness/harness.py`: `thekit_s74.luau` 213/213 (groups D and E rewritten for the client-bullet protocol),
`thekit_s75.luau` 111/111 (group N: EXE now 1.5 s), NEW `thekit_s76.luau` 160/160 (Q Save & Load against the REAL
`downed.server.luau` — death, wait, load, revive, cooldown, timeout, spectator; R round loop slice; S dispatcher
throttle; T death screen text / SPACE / ButtonA / touch / remote bullets; U retro turn; V fall sustained with a
non-looped asset, spring case, 0.4 s jump rule, cuts and footsteps; W anti-ragdoll; X OM camera slice; Y pellet).
Total 484 checks, 0 failed. `luau-compile` OK on the 15 files; `analyze.py` adds no finding.
Bugs the bench caught: the client never sent its hit report; the server looked for the hitbox only as a direct
child (TD dummies keep it inside the torso / root); a damage key registered before its constant existed; the hit
report dropped by the remote throttle; a broken pellet module would have killed the whole passives script.

### 46.8 Line index (S76 markers)
thekit.luau BUILD (101), `HIT_*` / `LOS_GRACE` (127-133), `DAMAGE_*` (135-146), `SAVE_*` / `LOAD_WINDOW` (150-160),
`EXPLODE_*` (168-173), `applyHit` (418), `fire` (435), `hit` (477), `explodeKitRig` (608, network owner 662),
`realDeath` (772), `onKitDeath` (787), `save` (821), `load` (853) · abilities/init.luau handlers (613-629),
throttle exemption (714) · rounds.luau `kitWaiting` (363) · TheKitPellet `spawn` (55) · TheKitPassives `CONTINUE_TEXT`
(89), `setupRetroRotation` (189), `applyDeathMode` (363), `showDeathGui` (421), `setupShotVisuals` (566) ·
Anti-Ragdoll `setTripStatesEnabled` / `recoverIfTripped` (63-83) · TheKitAnimator `JUMP_MIN_TIME` (114),
`SUSTAINED_BASE` (132), `STEP_STATES` (144), `playRigFootstep` (784) · default.luau `JUMP_COOLDOWN` (535) ·
pistol.luau `AIM_MAX_PITCH_DEG` (58), `findHitAt` (114), `rotateToCamera` (147), `shoot` (178) · abilities/init.luau
slot 3 (870), `COOLDOWN_TO_ABILITY` (653) · dataStorage `thekitSave` (938) · CharacterLoadoutGUI (421, 571) ·
Camara de OM `kitAimingLocked` (688).

## 47. SESSION 77 (2027-01-01) — S77: THE KIT · ALWAYS-EXPLODING DEATH + 10 s CONTINUE · LEFT-CLICK PISTOL · AREA +50 % · SAVE & LOAD REWORKED (1 s / 5 s / FOR EVER, 3 LOADS IN LMS WITH THE X) · REVIVE: 2.5 s I-FRAMES + 30 % SPEED · ANTI-CAMP · PURSUITCORE STUN RAGDOLL · KOLOSSOS BLOCKS / GRABS · THE DECOY IGNORES THE KIT

### 47.1 Owner request (one message, 11 points)
1. The explosion happens ALWAYS when health reaches 0 (the death must look convincing), and Kit gets **10 s** to press continue.
2. On continue Kit appears at the save, but his **previous corpse stays** for the indicated time before disappearing.
3. The pistol can be **activated with left click and fired by the same button** (hold = fire).
4. Pistol shots and the charged bullet get an **impact area +50 %**.
5. LMS: when The Kit is left alone his save is limited to **3 saves**; once exhausted the ability stays disabled with the **X** ("like Sally's shield-share when she is alone: that same blocking method").
6. **I-frames and +30 % speed for 2.5 s after reviving.**
7. Anti-camping: for **4 s after reviving Kit cannot be tracked** by the killer; a killer camping the star is **stunned and pushed back** on revive ("like Metal Sonic's explosion but shorter").
8. A save lasts **indefinitely until Kit dies**; casting costs a **1 s cooldown**; each activation only **moves** the save and he must **wait 5 s per use** to move it.
9. **Kolossos grab protection**: if Kolossos grabs Kit he goes **limp** ("muneco de trapo"; Kit has no grab animation). PursuitCore's **stun ragdoll replaces the ordinary stun** for PursuitCore characters only (The Kit, Dante) — e.g. being blocked by Kolossos sends them into stun ragdoll.
10. Kolossos can **block Dante's moves and Kit's charged shot, but NOT the pistol shots**.
11. **Nerf Sonic.exe's clone**: it never chases The Kit (everyone else yes; The Kit is exempt).

### 47.2 Base
`origin/main` at `b84ceaf` (= S75 applied by the owner; S76 has NOT been applied by the owner yet, so the S77 zip carries every file that differs from `origin/main`, i.e. the S76 + S77 changes together). Fetched again before packaging: unchanged.

### 47.3 How each point works (tunables in brackets)
| # | What was done | Where |
|---|---|---|
| 1 | Death with a save no longer "waits without exploding": `onKitDeath` ALWAYS releases the charge and spawns the debris model (`spawnDebris`: one loose copy per visible piece, `TheKitDebris`), then, with a save, HIDES the real rig (`hideRig`: transparency 1 on every BasePart / Decal, restored by `showRig`) and opens the wait [`LOAD_WINDOW = 10`]. While the wait lasts the spectator screen the TD shows 6 s after a death is hidden every 0.25 s. No key within 10 s: the wait closes, the save is cleared, the real rig is destroyed and the spectator screen is shown (a real death). | thekit.luau `spawnDebris` (668), `hideRig` / `showRig` (859 / 874), `beginLoadWait` (890), `onKitDeath` (932) |
| 2 | The corpse IS the debris of point 1: it is never removed by continuing (`Debris:AddItem(debris, ` [`EXPLODE_LIFETIME = 6`] `)`), so after pressing SPACE the star's Kit is back while the old body is still on the ground where it died. | thekit.luau `EXPLODE_LIFETIME` (199) |
| 3 | The pistol slot is created with the framework's dual bind: `setupAbilitySlot("thekit", "Slot1", "pistol", "F", "ButtonR2", "thekitPistol", true)` -> mouse `Button1Down` = Begin (activate + start firing), `Button1Up` = End. Key F keeps working. | StarterGui/client/abilities/init.luau (867), loadout label `Pistola [F / Click]` |
| 4 | Hit radius of the bullet 5 -> 7.5 studs on both sides: the client's pellet scans `GetPartBoundsInRadius(position, 7.5)` and the server accepts an impact up to `7.5 + 6` studs from the nearest `collision` / `blockHitbox` of the target. | pistol.luau `HIT_RADIUS` (59), thekit.luau `HIT_RADIUS` (127) |
| 5 | Loads are counted while `ReplicatedStorage.LMSActive == true` (`LMS_MAX_LOADS = 3`, reset by a new round / a new body). On the third load the server sets the PLAYER attribute `TheKitSaveExhausted` (`setSaveExhausted`: also drops any save) and `thekit.save` / `thekit.load` return false. The client (`save.luau`) watches that attribute and applies the framework's own block: child `disabled` visible + attribute `enabled = false` on both save buttons (PC and mobile) — the same marks Sally's shield share uses. | thekit.luau `LMS_MAX_LOADS` (165), `setSaveExhausted` (850), `load` (1032); save.luau `setBlocked` / `refreshBlocked` (47-63) |
| 6 | `thekit.load` captures the base `walkingSpeed` / `runningSpeed` BEFORE the revive, then (the TD's `downed.server` revives him when the health bar goes above 0) undoes the TD's revival bonus at once with `gui.changePlayerStats(base)` and shortens its i-frames: the tag `iframes` is removed after [`REVIVE_IFRAME_TIME = 2.5`] instead of 10 s. The speed is an entry of the REAL speed ledger: `speedEffects.apply(player, "thekitRevive", { walk = 1.3, run = 1.3, duration = 2.5 })`, multiplied on top of the +20 % passive (`thekitPassive`). | thekit.luau `REVIVE_*` (181-184), `load` steps 0 and 4 |
| 7 | On load the character gets the tag [`UNTRACKABLE_TAG = "KitUntrackable"`] for [`UNTRACKABLE_TIME = 4`] s; `indicatedDetector.luau` (the killer's global indicator) does not indicate a target carrying it and removes outline + radar arrow + arrow tag at once when the tag appears, restoring them when it goes away. Then `repelCampers`: every EXE player within [`CAMP_RADIUS = 30`] studs of the star is stunned [`CAMP_STUN = 2`] s with knockback [`CAMP_KNOCKBACK = 45`] away from the star (Metal Sonic: 6 s / 65 / radius 50), plus the explosion sound. | thekit.luau `repelCampers` (1000), `load` step 5; indicatedDetector.luau (61-125) |
| 8 | `thekit.save`: alive, not frozen, not exhausted, no `thekitSaveCooldown` and at least [`SAVE_MOVE_GAP = 5`] s since the last placement; it replaces the single save and creates the cooldown [`SAVE_COOLDOWN = 1`] s. The save is only cleared by a death without continue, by the LMS exhaustion and by a new round / body. Loading creates NO cooldown any more. | thekit.luau `save` (964), `resetSaveState` (1216) |
| 9 | `stunning.luau`: `applyStunEffectsToCharacter` ends with `beginPursuitCoreRagdoll` for characters tagged `thekit` or `dante` (tag `ragdolled`, `Humanoid.PlatformStand = true`, random angular velocity so the body topples); the two knockback paths of `ApplyStun` call it again with the push duration so the body topples once the push (and its upright `AlignOrientation`) ends; `removeStunEffectsFromCharacter` calls `endPursuitCoreRagdoll` (tag off, `PlatformStand = false`, `ChangeState(GettingUp)`). Everyone else keeps the standing stun. The animator shows the DOWNED pose while the character has `ragdolled` or `KitLimpGrab`. `ApplyDamage` (a push without a stun) never starts it — nothing would end it. | stunning.luau (607-654, hooks 720-735, 1028-1031, 1067-1071); TheKitAnimator (876-882) |
| 9 (grab) | `hitReg.server.luau` `initiateGrab`: The Kit and Dante are proxy avatars without `Torso.Neck` or a `torso` folder, so Kolossos could never grab them. Now the root (`PrimaryPart`) is used when the target is one of them. For The Kit only: tag `KitLimpGrab` (downed pose instead of the generic grab pose), the hold sits at neck height (`C0 = CFrame.new(0, 0.4, 0)`) and sways on `Heartbeat` (up to 12 degrees, scaled by how fast Kolossos moves). `cleanupGrab` disconnects the sway and removes the tag. | hitReg.server.luau (275-284, 305-309, 322-335, 336-353) |
| 10 | Charged bullet: `stunTarget` checks `targetModel:HasTag("blocking")` first -> Kolossos loses his block, sound `blocked`, and The Kit is stunned [`BLOCK_STUN = 1.5`] s with knockback away * 55 + 15 up for 0.5 s (Sonic's blocked drop dash); the shot is spent. Normal bullets keep going to `ApplyDamage` (no block logic there): they damage a blocking Kolossos and do not spend his block. Dante: the same check at the top of his `stunTarget` (both of his moves go through it). The blocked attacker falls into the stun ragdoll of point 9. | thekit.luau `stunTarget` (373-400); dante.luau `stunTarget` (469-488) |
| 11 | `decoyAI.luau`: the random prey draw and the main sensing loop skip every `alive` character tagged `thekit`. The dodge loop only reacts to sensed survivors, so The Kit is never a threat either. He can still be hit by contact — he is simply never targeted. | decoyAI.luau (1051-1056, 1378-1381) |

### 47.4 Files — 5 more modified on top of the S76 set (18 modified + 2 created in the S77 zip, with CACHE.md, LEARNING.md and the guide)
New in S77: `Server/game/stunning.luau`, `Server/game/misc/hitReg.server.luau`, `Server/game/abilities/decoyAI.luau`,
`Server/game/abilities/dante.luau`, `StarterGui/client/indicators/detectors/indicatedDetector.luau`.
Changed again (already in S76): `Server/game/abilities/thekit.luau` (BUILD "S77"), `Server/game/abilities/init.luau`,
`StarterGui/client/TheKitAnimator.client.luau` (regenerated: `scripts/gen_thekit_animator_s77.py` after the S76 step),
`TheKitPassives.client.luau` (BUILD "S77": the death screen keeps a detached copy of its template because the server
now removes the rig at the end of the wait), `abilities/abilityBasics/thekit/init.luau`, `.../thekit/pistol.luau`,
`.../thekit/save.luau`, `StarterGui/client/abilities/init.luau`, `CharacterLoadoutGUI.client.luau`.
Untouched since S76: `Client/Camara de OM.client.luau`, `Server/game/rounds.luau`, `StarterGui/client/Anti-Ragdoll.client.luau`,
`TheKitPellet.luau`, `default.luau`, `dataStorage.luau`.

### 47.5 Message map (S77 additions)
Character attributes set by the server: + `TheKitSaveExhausted` is a PLAYER attribute (replicated to the client for the X).
Tags added by the server: `KitUntrackable` (4 s after a load), `KitLimpGrab` (while Kolossos holds The Kit), `ragdolled`
(every stun of a PursuitCore character). Cooldowns: `thekitSaveCooldown` is now 1 s per SAVE (loading: none).

### 47.6 Assumptions (stated, easy to change)
- "3 saves" in LMS is counted as 3 LOADS while `LMSActive` is true (a save that is never used is not spent); the counter restarts every round / new body. Outside LMS loads are unlimited.
- Corpse lifetime = `EXPLODE_LIFETIME` 6 s, counted from the death (not from the moment SPACE is pressed).
- "Impact area +50 %" = hit radius 5 -> 7.5 studs on the client and on the server's validation; one target per shot as before.
- Anti-camp: radius 30, stun 2 s, knockback 45 (Metal Sonic: 50 / 6 s / 65). It hits every killer player near the star, whatever character they play.
- The blocked attacker (Kit or Dante) is stunned 1.5 s and pushed back like Sonic's blocked drop dash.
- Kit's limp grab is approximated: the proxy avatar is held rigidly by its root with a swaying hold and the downed pose (the rig cannot flop limb by limb). Dante is simply grabbable now (he has his own grab animation).
- The decoy can still hurt The Kit by contact; it just never chooses him as prey.
- LMS exhaustion stays until the round ends (or a new body), even if someone else comes back to life meanwhile.

### 47.7 Verification (rule 6)
`scripts/harness/harness.py`: `thekit_s74.luau` 213/213, `thekit_s75.luau` 112/112, `thekit_s76.luau` 190/190 (group Q
rewritten for the S77 rules against the REAL `downed.server.luau` and the REAL speed ledger: 1 s / 5 s / indefinite save,
always-exploding death with the hidden body, corpse kept after continuing, 10 s window with the spectator screen hidden,
revive effects 2.5 s on top of the passive, anti-camp, timeout, LMS limit of 3 with the player attribute, round reset,
unlimited outside LMS) and NEW `thekit_s77.luau` 161/161 (A stun ragdoll slice of the real `stunning.luau`; B Kolossos
block on the charged shot + Dante's `stunTarget` slice + pistol shots through; C hit radius 12 in / 14 out; D grab slice of
the real `hitReg.server.luau`: limp tag, hold by the root, sway, damage, cleanup, Dante, ordinary character unchanged;
E decoy prey draw never picks The Kit; F the killer's indicator drops and restores an untrackable Kit; G the X on the
exhausted save, the dual bind wiring, the animator's downed pose; H the death screen without the rig and the 10 s countdown).
Total 676 checks, 0 failed. `luau-compile` OK on the 19 code files; `analyze.py`: same globals and no new finding in every
touched file against the base versions.
Bugs the bench caught: the "topple after the push" of the stun ragdoll was never scheduled (the stun had already tagged the
body, and the function returned early); the passives' death screen was still looking for its template inside the rig the
server had just removed; cloned joints in the debris would have dragged the hidden body; the Die sound played twice.

### 47.8 Line index (S77 markers)
thekit.luau BUILD (107), `HIT_RADIUS` (127), `SAVE_COOLDOWN` / `SAVE_MOVE_GAP` / `LMS_MAX_LOADS` / `EXHAUSTED_ATTR`
(163-166), `LOAD_WINDOW` (169), `REVIVE_*` (181-184), `UNTRACKABLE_*` (185-186), `CAMP_*` (187-191), `BLOCK_*` (194-195),
`EXPLODE_LIFETIME` (199), `DEBRIS_SKIP` (207), `stunTarget` block (373-400), `spawnDebris` (668), `setSpectateVisible`
(779), `setSaveExhausted` (850), `hideRig` / `showRig` (859 / 874), `beginLoadWait` (890), `onKitDeath` (932), `save` (964),
`repelCampers` (1000), `load` (1032), `resetSaveState` (1216), `watchNewBody` (1232) · stunning.luau PursuitCore helpers
(607-654), hooks (720-735, 1028-1031, 1067-1071) · hitReg.server.luau `RunService` (6), neck fallback (275-284), limp
hold (305-309), sway (322-335), cleanup (336-353) · decoyAI.luau (1051-1056, 1378-1381) · dante.luau `stunTarget` block
(469-488) · indicatedDetector.luau (14-16, 61-125) · save.luau header (9-18), `EXHAUSTED_ATTR` (34), `setBlocked` (47-63)
· pistol.luau `HIT_RADIUS` (59) · abilities/init.luau dual bind (867-871) · TheKitAnimator `BUILD` (83), downed pose
(876-882) · TheKitPassives `BUILD` (72), `showDeathGui` (423), template copy (514-517) · CharacterLoadoutGUI (570) ·
thekit/init.luau header (2-8), cooldown pair (58).
