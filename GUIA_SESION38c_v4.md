# GUIA SESION 38c v4 — diagnostico cerrado: cuna fisica + todo el fix

## 1. TUS PISTAS LAS PUSE A PRUEBA EN EL CODIGO (y confirman el diagnostico)

Lo que viste — "no anima el salto, no sube ni 0.1 cm, PERO la camara si
hace su movimiento" — significa exactamente esto, verificado:

1. **El salto SI se detecta.** La camara de OM no tiene logica de salto
   propia (cero referencias): sigue partes del personaje. Su movimiento
   viene de una parte animada del CUERPO INVISIBLE (el proxy), cuyo
   Animate SI reproduce el salto → el estado Jumping SI dispara.
2. **El rig visible no anima porque danteAnimator anima "jump" solo si
   hay velocidad vertical real (velY).** El cuerpo nunca sube → nunca
   hay velY → nunca hay animacion. La animacion que falta es SINTOMA,
   no bug de animacion.
3. **Algo come la velocidad del salto SOLO en pendientes.** Cadena:
   HipHeight 2.1875 (regresion S12: los pies flotan medio stud en
   plano) + colisiones del rig re-activadas en runtime (blips de
   estado del rig; el EXE tambien toca colisiones al soltar) + friccion
   2.0 con peso 100 que el TD pone en toda parte "leg" → en pendiente
   los pies del rig se entierran cuesta arriba y la friccion se come
   el impulso. En plano el hover los salva: por eso "a veces salta".
4. **"Como si no tuviera jump power y a la vez si":** JumpPower 75 SI
   se aplica al morph... pero stunning.luau deja JumpPower=0 en el
   servidor al soltar stuns. El guardian ahora lo restaura solo.

## 2. ESTE ZIP (aplica TODO — default.luau lleva 2 veces sin entrar)

- **StarterGui/client/default.luau** — FIX FIRMA C (el cooldown del
  cliente que deja muerto el estado Jumping tras el primer aterrizaje
  porque nadie escribe stats.canJump). TU REPO SIGUE EN 48c112b: este
  archivo NO esta en tu juego todavia. APLICALO PRIMERO.
- **Server/game/morphs.server.luau** (v4) — Dante fuera de la tabla del
  TD (nunca mas ×1.25), HipHeight pineado a 1.75 fiel al sistema viejo,
  revert instantaneo de CanCollide en las partes del rig, guardian
  anti-cuna + restauracion de JumpPower tras stuns.
- **Client/DanteJumpDiag.client.luau** (v4) — tu diag + JumpEnabled +
  stats.canJump + telemetria del rig (suelas/colisiones) + SONDA velY:
  imprime la velocidad vertical al pedir el salto y 150ms despues.
- docs/CACHE.md (35.6-35.8) + docs/LEARNING.md.

## 3. PRUEBA DE ACEPTACION (en la pendiente donde fallaba)

1. Aplica los 3 archivos y entra con Dante.
2. En la pendiente, salta 3+ veces: TODOS deben despegar. En consola:
   `[JUMPDIAG] sonda velY: ... sube?=true` y `[FIRMA-C S38c] salto
   re-habilitado tras cooldown` (ese solo la primera vez tras aplicar
   default.luau).
3. Telemetria continua: `suelas sobre el piso: ~0.00` y
   `partes colisionando: 0` — siempre.
4. Si un salto sigue fallando, copiame las 3 lineas del momento:
   la de `char=`, la de `rig:` y la de `sonda velY` — con eso queda
   cerrado en una sola pasada (velY alta y luego 0 = cuña persistente;
   velY 0 desde el inicio = JumpPower/estado).

## 4. Estado del repo vs este zip

- Ya aplicado por ti (48c112b): morphs S38c v1, danteAnimator, fix
  abilityBasics, DanteJumpDiag v2, guia v2.
- Nuevo aqui: morphs v4 y diag v4 (reemplazan), default.luau (FALTA,
  aplicar!), docs.
- Cuando el salto este confirmado, borra DanteJumpDiag (es temporal).
