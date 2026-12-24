# GUIA SESIÓN 21D — Regla de oro: el personaje NUNCA se reinicia solo

> **Qué pasó**: reportaste que al morir un personaje TD **normal** (ya no
> solo Dante) se reinicia solo — "se crea un humanoid nuevo" — y que eso
> **jamás pasaba** en tu TD y está **prohibido**: el reset solo puede
> ocurrir si el jugador lo pide o el servidor lo ordena. Tenías toda la
> razón, y el bug era mío.

---

## 1. Qué estaba pasando

Revisé los **365 scripts de tu juego original** buscando cómo maneja la
muerte, y confirmé tu regla tal como la diseñaste:

- **Nadie escribe `Health = 0` en un humanoid** en el original. El
  `DamageModule` incluso se protege solo: si un golpe letal bajaría la vida
  a 0, la **clampa a `Health - 1`** (tus devs originales codificaron
  exactamente tu regla).
- **No hay `LoadCharacter` ni `CharacterAutoLoads`** en ninguna parte.
- La muerte TD es **interna**: el cuerpo queda anclado en el piso
  (`forceGroundAndFreeze`) + pantalla de espectate. **El humanoid sigue
  vivo** — por eso un TD nativo muerto jamás respawnea.

**El culpable**: el `healthBridge` del puente PursuitCore (instalado en la
sesión 10) espeja la vida TD → `Humanoid.Health` para que los módulos
copiados de Dante la puedan leer. Cuando la vida TD moría de verdad
(desangrado: `health=0` y `blood=0`), el espejo escribía
`proxy.Health = 0` → el humanoid moría → **Roblox lo respawneaba solo** →
humanoid nuevo. Era **el único escritor de muerte de todo el juego**. Y como
desde la sesión 21c el puente se conecta a **todos** los morphs, el bug
golpeaba a **cualquier personaje**, exactamente como reportaste.

## 2. El fix (2 archivos)

`Server/game/misc/pursuitBridge/healthBridge.luau` (edición CARPETA) y
`Server/game/misc/pursuitBridge.luau` (edición ARCHIVO ÚNICO):

- **Regla de oro implementada**: el espejo **NUNCA escribe un valor ≤ 0**.
  Con la vida TD en 0, el proxy simplemente conserva su vida actual y el
  flujo del TD lo ancla/espectatea — **idéntico a un personaje TD nativo**:
  sin muerte, sin respawn, sin humanoid nuevo.
- El parche de la ventana same-frame de la 21c quedó absorbido por esta
  regla (target=0 → no se escribe) y fue reemplazado por la guardia simple.
- El `Health = 0` de `rounds.luau` (fin de ronda/zona) **no se tocó**: es
  tu código original y es exactamente la **orden del servidor** que tu regla
  permite. El reset del jugador (botón de Roblox) tampoco pasa por el
  puente: mata al humanoid por sí mismo, como siempre.

## 3. Instalación (1 minuto)

Aplicá los 2 archivos del zip **encima** de la sesión 21c (es acumulativo):

1. `Server/game/misc/pursuitBridge/healthBridge.luau` (edición CARPETA)
2. `Server/game/misc/pursuitBridge.luau` (edición ARCHIVO ÚNICO)

## 4. Cómo verificar (test de aceptación)

| # | Prueba | Éxito |
|---|---|---|
| 1 | Morir con CUALQUIER personaje TD (Sonic, Amy, el que sea) por desangrado | El cuerpo queda **anclado en el piso + espectate**, **NO se crea un humanoid nuevo**, **NO hay respawn** — como siempre fue |
| 2 | Estar downed y sangrar | La vida del espejo baja con la sangre (sigue visible para los módulos) |
| 3 | Ser revivido | Volvés a la normalidad (espejo = health) |
| 4 | Dante: downed + revive + saltar | Todo lo arreglado en 21c sigue funcionando |
| 5 | Fin de ronda / cambio de mapa | El servidor resetea a todos como siempre (esa es su orden, permitida) |
| 6 | Resetear con el botón de Roblox | Morís y respawneás normalmente (pedido del jugador, permitido) |

## 5. Rollback

Revertí los 2 archivos y volvés al estado 21c (con el bug del respawn).

## 6. Qué NO cambió

- `rounds.luau`, el botón de reset y todo el flujo de muerte del TD
  original: **intactos** (verificado: tu `Health = 0` de rounds ya estaba en
  tu commit inicial).
- El daño normal, curas, escudo, vida temporal: el espejo los sigue
  reflejando igual (solo se negó el ≤0).
- Los fixes 21, 21b y 21c siguen vigentes.
