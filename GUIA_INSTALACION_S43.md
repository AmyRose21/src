# GUÍA DE INSTALACIÓN — S43 · Dante: fix del SALTO (jump_blocked)

**Problema que resuelve esta entrega (reporte tuyo):**
"Perfecto, ya la movilidad se arregló pero volvió otra vez el error de no
poder saltar. O sea, jump_blocked." (debug: salto pedido pero velY=-0.0,
estado Jumping, suelo Wood, pendiente 75.7)

---

## LA CAUSA RAÍZ (para que sepas qué pasaba)

Eran **dos cosas distintas** metidas en el mismo aviso:

**1) El salto de verdad murió (JumpPower 0 para siempre).**
Cuando te aturden, el juego hace esto en el SERVIDOR:

```lua
-- stunning.luau (applyStunEffectsToCharacter)
humanoid.WalkSpeed = 0
humanoid.JumpPower = 0   -- ← tu salto muere aquí
```

y al TERMINAR el stun **el servidor no devuelve nada** (solo AutoRotate).
Quien devuelve el salto es el CLIENTE del juego: lee
`stats.jumpPower` (un atributo en PlayerGui.stats) y hace
`JumpPower = stats.jumpPower`… pero **esa línea no tiene valor de
respaldo**: si el atributo no existe, la restauración se rompe y el
salto queda en **0 para siempre** ("camina pero no salta": el estado
Jumping sí se activa, por eso el debug veía el intento, pero la
velocidad vertical quedaba en -0.0).

Para Dante había dos goteras: el atributo `stats.jumpPower` **no se
normalizaba al morfar** (los demas personajes lo reciben del morph del
juego) y quedaban **stats pegados de la ronda anterior** (isStunned /
isDowned / isDead en true — los stats de PlayerGui sobreviven a los
respawns), que congelan a los restauradores del cliente.

**2) El "pendiente 75.7°" era un falso.**
El raycast de pendiente de MI debug no excluía el propio cuerpo de
Dante: golpeaba la cola/cuerpo del rig y leía **~75.7° en cualquier
mapa** (por eso en la captura de S41 salía 75.7 con Pavimento y ahora
75.7 con Madera — pista clave). El "PARED casi vertical, no es bug"
era un artefacto del diagnóstico, no la realidad.

## QUÉ HACE EL FIX (3 archivos, solo código de Dante)

1. **`Server/game/morphs.server.luau`**
   - Al morfar a Dante ahora también: fija `stats.jumpPower = 60`
     (solo si falta o está roto; en mapas OM el juego pone 75 y NO se
     pisa), **limpia isStunned/isDowned/isDead pegados** de rondas
     anteriores y fija el salto del proxy al nacer (60).

2. **`Server/game/misc/DanteDebug.server.luau` (v4)**
   - **JUMP-GUARDIAN (siempre activo)**: cada 2s, si el salto de Dante
     está en 0 sin causa legítima, se lo devuelve del lado SERVIDOR.
     Respeta TODOS los casos donde el juego lo pone a 0 a propósito:
     stuns (tag y BoolValue "stunned"), derribado/muerto/agarrado
     (incluido el agarrón trofeo del juego, tag "trophyGrabbed"), la
     cutscene de súper forma (7 esmeraldas) y canJump=false del propio
     juego.

3. **`StarterGui/client/DanteMovementDebug.client.luau` (v4)**
   - **Autocura de salto en el cliente** (instantánea): si pides saltar
     y el JumpPower estaba muerto, se cura EN ESE MOMENTO y el siguiente
     salto funciona; además el guardián de 10 Hz lo vigila siempre.
   - **Raycast arreglado**: la pendiente ahora EXCLUYE el cuerpo de
     Dante → se lee el suelo real. Se acabó el 75.7 fantasma.
   - **JUMP_BLOCKED informativo de verdad**: ahora dice el JumpPower
     real al pedir el salto y si stats.jumpPower existía.
   - **Fila nueva en el panel (F8): "Salto"** — muestra
     `60 (spec 60)` o `0 !! BLOQUEADO (spec 60)` si algo lo matara.

## CÓMO INSTALAR (igual que siempre)

1. ABRIR tu lugar de The Disaster en Roblox Studio.
2. Reemplazar los 3 scripts por los de este zip en las MISMAS rutas:
   - `ServerScriptService (o Server) > game > morphs` →
     `Server/game/morphs.server.luau`
   - `ServerScriptService (o Server) > game > misc > DanteDebug` →
     `Server/game/misc/DanteDebug.server.luau`
   - `StarterPlayer > StarterPlayerScripts > client (o StarterGui >
     client) > DanteMovementDebug` →
     `StarterGui/client/DanteMovementDebug.client.luau`
   (Si usas Rojo: sincronizar y listo. Si es a mano: pegar el contenido
   de cada archivo en su script correspondiente.)
3. **IMPORTANTE**: los 3 se reemplazan completos — esta versión ya
   trae TODO lo anterior dentro (S40 personaje + S41 HipHeight +
   S42 sprint/velocidad). No hace falta mezclar nada.
4. Dale Play, selecciona a Dante y verifica en la consola:
   - Al morfar: `... stats normalizados (walk 16 / run 30 / salto 60 +
     stats de ronda anterior limpiados).`
   - Panel F8 → fila **Salto**: `60 (spec 60)`.
   - En ronda: déjate aturdir por el EXE una vez → al pasar el stun,
     **debe volver a saltar** (si el juego no lo devuelve, lo devuelve
     el JUMP-GUARDIAN: `JUMP-GUARDIAN: JumpPower 0 -> 60`).

## CÓMO PROBARLO (checklist de 1 minuto)

- [ ] Saltar normal: sube y cae, sin avisos JUMP_BLOCKED.
- [ ] Caminar/correr (S42 sigue OK): 16 al caminar, 30 con Shift.
- [ ] Que el EXE te aturda → al terminar el stun, salta de nuevo.
- [ ] Si algún día vuelve a morir el salto: panel F8 → Salto
      `0 !! BLOQUEADO` + en consola `SALTO AUTOCURADO` /
      `JUMP-GUARDIAN` → y el salto vuelve solo. Si ves esos avisos
      MUCHAS veces, dime qué estabas haciendo (habría un sistema
      nuevo poniendo el salto a 0).

## SI QUIERES APAGAR EL DEBUG (los fixes siguen)

`workspace:SetAttribute("DanteDebug", false)` — apaga logs/avisos/panel,
pero el guardián de stats, el sprint de respaldo y el JUMP-GUARDIAN
quedan activos (son el fix, no el debug).

---

*Fix S43 — solo archivos de Dante; ningún archivo compartido del juego
fue tocado (misma política de S42: arreglar la compatibilidad de Dante,
no parchear el TD). Cache de seguridad (CACHE.md) y memoria de
aprendizaje (LEARNING.md) actualizados y dentro del zip.*
