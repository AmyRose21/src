# GUÍA DE INSTALACIÓN — S45 · El fix del salto no estaba instalado (y ahora se ve)

**Lo que pasó (importante, y no es tu culpa):**

Me mandaste "vez lo sabía" con capturas nuevas (22:24, suelo Plastic,
pendiente 0.0) y esa consola me dijo exactamente qué estaba corriendo en tu
Studio: **el script VIEJO (S43)**. El fix del salto que armé en la sesión
anterior (S44) **nunca llegó a ejecutarse en tu lugar** — las capturas lo
demuestran:

| Tu captura (lo que viste) | Lo que el S44 mostraría |
|---|---|
| `JUMP_BLOCKED: salto pedido pero velY=0.0 (JumpPower 60.0 al pedirlo, stats.jumpPower 60, ...)` — sin más datos | `JUMP_BLOCKED + RESCATADO (S45): ... UseJumpPower true, JumpHeight 8.50, rigHum Physics ... Impulso manual aplicado` |
| Panel fila **Salto**: `60 (spec 60)` | `60 (spec 60, UJP ok, JH 8.5, rig Physics)` |
| Panel título: `DANTE · DEBUG MOVIMIENTO (F8)` | `DANTE · DEBUG MOVIMIENTO (F8) · S45` |

O sea: tenías razón en que el salto seguía bloqueado, pero el culpable no era
el fix — es que **el fix no estaba puesto**. Verifiqué el zip S44 que te
entregué y está correcto (los 3 archivos son la versión buena); simplemente
no llegó a reemplazarse en tu lugar antes de tu prueba.

Para que esto NUNCA vuelva a pasar, esta entrega **estampa la versión en
todas partes** y **avisa sola si la instalación quedó incompleta**.

---

## QUÉ CONTIENE S45 (3 archivos, solo código de Dante)

1. **`StarterGui/client/DanteMovementDebug.client.luau` (v6)** — EL FIX DEL
   SALTO DE S44 (intacto: neutralización del Humanoid del rig en el cliente
   + rescate físico del impulso) **+ el nuevo control de versión**:
   - Al morfar a Dante, la consola muestra:
     `[DANTE-DEBUG] BUILD S45 ACTIVO (cliente). ...`
     **Si esa línea no aparece, el script instalado es viejo.**
   - El panel ahora se titula `DANTE · DEBUG MOVIMIENTO (F8) · S45`.
   - Si morphs o el debug del servidor quedaran viejos, avisa:
     `INSTALACION INCOMPLETA: cliente S45, morphs nil, debug-servidor nil`
     (nil = ese archivo no fue reemplazado).

2. **`Server/game/morphs.server.luau`** — todo lo anterior (S40-S44:
   personaje, HipHeight, legs TD, stats, salto 60 + JumpHeight 8.5,
   contrato de títere del rig) **+ publica su versión** en
   `workspace.DanteMorphsBuild` y el log de morph ahora dice
   `[MORPHS][DANTE] [S45] Rig R15 adjuntado...`.

3. **`Server/game/misc/DanteDebug.server.luau` (v6)** — espejo servidor:
   publica `workspace.DanteDebugSvBuild`, y si detecta morphs viejo avisa
   `INSTALACION INCOMPLETA (servidor)` con el nombre exacto del archivo a
   reemplazar.

## CÓMO INSTALAR (igual que siempre — los 3 COMPLETOS)

1. Abre tu lugar de The Disaster en Roblox Studio.
2. Reemplaza los 3 scripts por los de este zip en sus rutas:
   - `Server > game > morphs` → `Server/game/morphs.server.luau`
   - `Server > game > misc > DanteDebug` → `Server/game/misc/DanteDebug.server.luau`
   - `StarterPlayer > StarterPlayerScripts > client` (o `StarterGui > client`) `> DanteMovementDebug` → `StarterGui/client/DanteMovementDebug.client.luau`
3. ⚠️ **Truco para no reemplazar a medias**: en el Explorador de Studio usa
   la lupa 🔍 y busca `DanteMovementDebug` — si te aparece MÁS DE UNO
   (una copia vieja en otra carpeta), reemplaza/borra todas las copias
   viejas; la copia vieja que quede es la que corre.
4. Los 3 se reemplazan completos — esta versión trae TODO dentro (S40
   personaje + S41 HipHeight + S42 sprint + S43 guardianes + S44 salto +
   S45 versión visible).

## VERIFICACIÓN EN 30 SEGUNDOS (haz esto ANTES de probar el salto)

Play, selecciona a Dante, y en la consola DEBES ver estas 3 líneas:

```
[MORPHS][DANTE] [S45] Rig R15 adjuntado a <tu nombre>: ...
[DANTE-DEBUG-SV] <tu nombre> es DANTE. Monitor servidor S45 activo (baseline ...)
[DANTE-DEBUG] BUILD S45 ACTIVO (cliente). ...
```

- ¿Falta la de `[DANTE-DEBUG] BUILD S45`? → el script del CLIENTE quedó
  viejo (revisa el paso 3 del truco de la lupa).
- ¿Aparece `INSTALACION INCOMPLETA ...`? → te dice exactamente qué archivo
  falta reemplazar.
- Panel F8 (título `... · S45`), fila **Salto**:
  `60 (spec 60, UJP ok, JH 8.5, rig Physics)` — "rig Physics" confirma que
  el pin que mataba el salto está neutralizado.

## PRUEBA DEL SALTO

- [ ] **Salta**: sube y cae normal. La PRIMERA vez puede salir un aviso
      `JUMP_BLOCKED + RESCATADO (S45) ... Impulso manual aplicado` (el
      rescate asegurando el primer salto); de ahí en adelante, saltos limpios.
- [ ] **Caminar/correr siguen OK** (16 / 30 — S42 intacto).
- [ ] Si aparece **"RESCATE INSUFICIENTE"** o **"RIG_STATE_HIJACK"**
      repetido: mándame el mensaje tal cual (trae los datos del culpable).

## NOTA: el juego tiene un cooldown de salto (NO es bug de Dante)

El propio TD (script `default.luau`, función `SetJumpCooldown`) le pone a
**TODOS los personajes** un cooldown de **1.8 segundos sin poder saltar
después de cada aterrizaje** (y bloquea el salto si un `knockback` está
activo). Si recién aterrizas y presionas espacio en ese instante, no salta
**ningún personaje del juego** — es diseño del juego, no el bug de Dante.
Espera 2 segundos tras aterrizar antes de concluir que algo está roto.

## SI QUIERES APAGAR EL DEBUG (los fixes siguen)

`workspace:SetAttribute("DanteDebug", false)` — apaga logs/avisos/panel,
pero la NEUTRALIZACIÓN DEL RIG, el RESCATE de salto, el guardián de stats,
el sprint de respaldo, el JUMP-GUARDIAN y la validación de instalación
quedan activos (son el fix, no el debug).

---

*Fix S45 — solo archivos de Dante; ningún archivo compartido del juego fue
tocado (misma política desde S42). Cache de seguridad (CACHE.md §15) y
memoria de aprendizaje (LEARNING.md, Session 45) actualizados y dentro del
zip.*
