# GUIA SESION 31b (v2.1) — con el dump del rig ya confirmado

## Primero: esto que ves ahora sigue siendo la S30

Tu GitHub sigue en "ewe" — o sea que el driver nuevo (v2) **todavía no lo
instalaste** cuando probaste. El T-pose actual es el del driver viejo.

## Lo que tu dump confirmó (gracias, era justo lo que faltaba)

1. **Los cajones SÍ tienen ids** (Animation hijas; walk y run comparten
   `119704731157430`; idle trae 2 variantes) → el driver los lee directo.
2. **El Animate interno del rig está VACÍO** (la herramienta de copia
   borró el código) → el rig nunca pudo auto-animarse en TD; el driver es
   la única vía. Tu propia conclusión del dump = la mía.
3. **HRP Anchored** → mi attach ya lo desancla en cada morph.
4. **Stats.WalkSpeed=16 / RunSpeed=30** → el driver ahora distingue
   caminar de esprintar con esos valores tuyos.
5. **Riesgo real detectado**: esos ids de 15 dígitos fueron publicados
   por la cuenta del juego ORIGINAL. Si Roblox no deja cargarlos en tu
   copia, ningún driver puede mostrarlos — y la v2.1 ahora lo DETECTA y
   te lo dice en consola (antes te dejaba a ciegas).

## Instalación (1 archivo, 2 pasos)

1. Abre `ServerScriptService/game/misc/pursuitBridge/pursuitAnimate` y
   reemplaza TODO el contenido con el `pursuitAnimate.luau` del zip.
2. Play, elige a Dante, camina y esprinta.

## Qué debería pasar

- Parado → `idle` (variante al azar entre tus 2 Animation de idle)
- Caminando (~16) → `walk` (id 119704731157430)
- Esprintando (~30) → `run` (mismo id en tu rig; si algún día le pones
  uno distinto a run, se usará solo al esprintar)
- Saltando/cayendo → `jump` / `fall` · Tumbado (tag downed) → `downed`
  · Al morir → `die`

## Las 2 líneas de consola que lo dicen todo

**Línea 1 (al elegir a Dante):**
```
[PursuitCore][Anim] <tu usuario> cajones: idle=rbxassetid://... | walk=... | run=...
```

**Línea 2 (3 segundos después, SOLO si algo no cargó):**
```
[PursuitCore][Anim] <tu usuario>: ids que NO cargaron (track.Length=0): ...
```

- Si la línea 2 NO aparece → los ids cargaron: Dante anima. Fin.
- Si la línea 2 SÍ aparece → los ids son de la cuenta original y tu
  copia no tiene permiso. **Plan B**: el rig trae los KeyframeSequence
  originales (`ServerStorage.RBX_ANIMSAVES.dante`: dante_idle, dante_walk,
  dantejump...). En Studio: click derecho en cada KeyframeSequence →
  **Save to Roblox** (se publica desde TU cuenta) → copia el id nuevo →
  reemplázalo en el cajón correspondiente del rig MASTER
  (`ServerStorage.characters.dante` → Animate → walk → la Animation hija
  → AnimationId) → re-elige a Dante.

## Rollback

`git checkout -- Server/game/misc/pursuitBridge/pursuitAnimate.luau` o
vuelve a pegar el contenido anterior. pursuitCharacter y AnimHandler no
se tocan en esta sesión.

## Verificación antes de entregar

- Simulación con TUS datos del dump: **8/8 firmas OK** (16→walk, 30→run,
  umbral 23 exacto, sin Stats→run, variantes de idle, detección de ids
  que no cargan). Un bug real (math.huge mandaba todo a walk) fue
  cazado por la sim y corregido antes de entregarte esto.
- Regresión del driver v2: **20/20 OK**. Sintaxis parseada OK.

## Nota aparte (no es locomoción)

Wingbeat (vuelo), SprintJump y los sonidos de pasos/swing son lado
habilidad (AnimHandler + movesets) — si quieres que esos también
funcionen en TD, es la siguiente sesión; el driver ya no los bloquea.
