# GUÍA DE INSTALACIÓN — SESIÓN 54 (S54) · v2
# Dante Parte 2: sus 2 habilidades + la Hurtbox como hitbox válida del TD

> **v2 — corrección del mismo día.** La primera versión del zip traía el
> **cableado de las habilidades roto**: al pulsar E/Q salía
> `[Abilities] Nativa sin cablear: quickSwing` / `wingbeat` y no respondía nada.
> **Si ya instalaste la primera versión, vuelve a pegar solo estos 2 archivos**
> (están en `S54_v2_parche_cableado.zip`):
>
> | Archivo | Dónde va en Studio |
> |---|---|
> | `StarterGui/client/abilities/abilityBasics/dante/init.luau` | `StarterGui > client > abilities > abilityBasics > dante` (ModuleScript) |
> | `StarterGui/client/abilities/abilityBasics/init.luau` | `StarterGui > client > abilities > abilityBasics > init` (ModuleScript) |
>
> Los demás archivos de la primera versión siguen valiendo tal cual. Si empiezas
> de cero, usa el zip completo `S54_v2_Dante_Parte2_Habilidades_Hitbox.zip`.

Basada en `origin/main` = `6d45371` (repo verificado con fetch el 2026-12-29; no
había cambios nuevos en GitHub).

---

## 1. Qué hace este paquete

1. **Las 2 habilidades de Dante, iguales que en PursuitCore** (traducidas a
   los sistemas propios del TD):
   - **Golpe Rápido / Quick Swing — tecla E** (Xbox: X)
   - **Golpe de Alas / Wingbeat — tecla Q** (Xbox: B)
2. **La `Hurtbox` del rig ya cuenta como hitbox del TD**: al morphear a Dante,
   el morph la renombra a `collision` (el nombre que busca el sistema de daño
   del juego). Ahora los EXE, las habilidades, los mapas… **golpean a Dante**.
   Antes era inalcanzable: ningún detector del TD encontraba en él una parte
   `collision`.
3. Arregla un **cuelgue nuevo del framework con Dante**: el cliente esperaba
   para siempre unas partes (`arm1`, `arm2`, `head`, `torso`) que los rigs de
   PursuitCore no tienen, y sus habilidades jamás se cableaban.

`CACHE.md` y `LEARNING.md` van dentro del zip, pero **NO se pegan en Studio**
(documentación para futuras sesiones; el detalle técnico está en `CACHE.md §24`).

---

## 2. Archivos que REEMPLAZAS por los del zip (9)

Abre el script del mismo nombre en el explorador de Studio, selecciona todo el
código y pega el contenido del archivo del zip (la ruta del zip es la misma
ruta del repo Rojo).

| Archivo en el zip | Dónde está en el explorador de Studio | Tipo |
|---|---|---|
| `Server/game/abilities/init.luau` | `ServerScriptService > game > abilities > init` | ModuleScript |
| `Server/game/misc/DanteDebug.server.luau` | `ServerScriptService > game > misc > DanteDebug` | Script |
| `Server/game/morphs.server.luau` | `ServerScriptService > game > morphs` | Script |
| `StarterGui/client/CharacterLoadoutGUI.client.luau` | `StarterGui > client > CharacterLoadoutGUI` | LocalScript |
| `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |
| `StarterGui/client/abilities/abilityBasics/init.luau` | `StarterGui > client > abilities > abilityBasics > init` | ModuleScript |
| `StarterGui/client/abilities/init.luau` | `StarterGui > client > abilities > init` | ModuleScript |
| `StarterGui/client/dataStorage.luau` | `StarterGui > client > dataStorage` | ModuleScript |
| `StarterGui/client/healthbars/shortcuts.luau` | `StarterGui > client > healthbars > shortcuts` | ModuleScript |

Importante: pega el archivo **completo**, no apliques cambios a mano.

---

## 3. Archivos NUEVOS que CREAS (4 ModuleScripts)

Los nombres tienen que ser **exactos** (el código los busca por nombre).

### 3.1 Servidor
1. En `ServerScriptService > game > abilities` crea un **ModuleScript** llamado
   exactamente `dante`.
2. Pega dentro el contenido de `Server/game/abilities/dante.luau`.

### 3.2 Cliente
1. En `StarterGui > client > abilities > abilityBasics` crea un **ModuleScript**
   llamado exactamente `dante`.
2. Pega dentro el contenido de `StarterGui/client/abilities/abilityBasics/dante/init.luau`.
3. Dentro de ese ModuleScript `dante` crea **dos ModuleScripts hijos**:
   - `quickSwing` → pega `.../dante/quickSwing.luau`
   - `wingbeat`  → pega `.../dante/wingbeat.luau`

Quedan así:

```
abilityBasics
└── dante            (ModuleScript, init.luau)
    ├── quickSwing   (ModuleScript)
    └── wingbeat     (ModuleScript)
```

---

## 4. Cómo comprobar que quedó bien instalado (ventana Output)

Al pulsar Play, busca estas líneas:

| Cuándo | Línea esperada | Si NO aparece |
|---|---|---|
| Al arrancar (servidor) | `[DANTE-ABILITIES-SV] S54 Modulo de habilidades de Dante (Quick Swing + Wingbeat) cargado…` | Falta el ModuleScript `dante` del servidor o se llama distinto. El resto de habilidades sigue funcionando (el dispatcher está protegido). |
| Al arrancar (servidor) | `[DANTE-DEBUG-SV] … (servidor S54/v7) cargado` | No reemplazaste `DanteDebug`. |
| Al morphear a Dante (servidor) | `[MORPHS][DANTE] [S54] Hurtbox de PursuitCore validada como hitbox del TD: …` | Si sale `…El rig no trae Hurtbox…` el rig de ServerStorage no tiene la parte `Hurtbox`. |
| Al morphear a Dante (cliente) | `[DANTE-ABILITIES] Habilidades de Dante cableadas (quickSwing E + wingbeat Q) · S54` | El cableado no se completó: falta `abilityBasics/dante`, o tienes la versión vieja de `abilityBasics/dante`/`abilityBasics/init` (v2). Mira si justo encima hay una línea roja de error. |
| Al pulsar E / Q | **Nada** que diga `[Abilities] Nativa sin cablear: …` | Ese aviso = el cableado está viejo/roto: vuelve a pegar `abilityBasics/dante` y `abilityBasics/init`. |
| Al morphear a Dante (cliente) | `[DANTE-ANIMATOR] … S54 externo activo …` | No reemplazaste `DanteAnimator`. |
| Panel F8, fila `Anim` | `… · S54-ext` y **ningún aviso** de `INSTALACION INCOMPLETA` | Archivos mezclados de versiones viejas: repite el punto 2. |

### Prueba funcional (2 minutos, con un EXE en la partida)
1. **E**: Dante gira el hacha (suena `Swing`), el icono de la habilidad entra en
   cuenta atrás de 22 s. Si hay un EXE delante (≤ 15 studs) queda aturdido
   2 s y sale empujado (1 s si hay más supervivientes vivos).
2. **Q**: destello magenta, sonido `Indicator`, Dante apunta hacia donde mira
   la cámara y **no puede saltar ni correr**. El icono entra en 30 s.
   - **Clic izquierdo / R2 / toque** → Dante sale volando hacia donde apunta la
     cámara (esquivable en el aire: invulnerable mientras vuela). Al tocar
     suelo termina el vuelo.
   - Si **no haces clic** en ~3 s, o te golpean, o te aturden → se cancela y la
     habilidad queda en 10 s (igual que en el juego de origen).
   - Si durante el vuelo pasa por encima de un EXE → lo aturde 3 s (1.5 s con
     más supervivientes), rebota y vuelve a tener el **Golpe Rápido a 0**.
3. **El EXE golpea a Dante**: ahora le quita vida (la `Hurtbox` es válida).
4. Muere/aturden a Dante a mitad de algo → todo se cancela solo y los
   controles vuelven (saltar, correr).

---

## 5. Cómo funcionan (resumen fiel al juego de origen)

- **Quick Swing (E)**: 0.1 s de preparación, caja 4×5×6 delante, 15 fotogramas.
  Te da 0.8 s de invulnerabilidad al pulsar. **Solo entra cuando Wingbeat no
  está apuntando** (en el original `WingbeatReady`), y en pleno vuelo su
  cooldown se pinea a 4 s para que no se use. Alternar: la primera pulsación
  es el tajo **2**, la siguiente el **1** (así lo hace el original).
- **Wingbeat (Q)**: puntería hasta 666 fotogramas (~2.8 s), salto con
  velocidad 80 (+20 vertical) que pierde 15 de altura cada 0.05 s; invulnerable
  0.5 s refrescados durante el vuelo.
- **Daño**: ninguno de los dos quita vida; **solo aturde** (como en
  PursuitCore). Golpear a un **señuelo** tampoco baja la vida del EXE dueño
  (clave `DanteStun = 0` en `Server/game/abilities/dante.luau`, línea 119:
  cambia el 0 si algún día quieres lo contrario).
- **Diferencias menores, a propósito** (son del motor del TD): la víctima sale
  empujada mirando hacia delante (en el original, de espaldas); el EXE tiene
  sus 2 s de "anti-toque" tras levantarse (sistema iframe del TD) y no se le
  puede re-aturdir en ese tiempo; no hay texto de puntos.

Las teclas E/Q y los iconos son los nativos del personaje: cada jugador puede
personalizarlos desde el panel **L** (el sistema de personalización se monta
encima, como con cualquier otro personaje).

---

## 6. Pendientes que solo puedes hacer tú en Studio

1. **Animaciones (5)** — ahora mismo las habilidades **funcionan igual**, pero
   el cuerpo usa una animación "hermana" (parada / salto) en vez de la propia:
   - En `ServerStorage > RBX_ANIMSAVES > dante` hay 5 KeyframeSequences
     (`swing1`, `swing2`, `wingbeatprepare`, `wingbeatleap`, `wingbeathit`).
   - Publícalas (clic derecho → *Publish to Roblox…*) y copia cada **id** en
     `StarterGui > client > dataStorage`, dentro de
     `animations.dante` (claves `swing1`, `swing2`, `wingbeatPrepare`,
     `wingbeatLeap`, `wingbeatHit`), reemplazando el `0`:
     ```lua
     swing1 = { 0 },          -- ← pon aquí la id de "swing1"
     ```
   - Mientras sean `0` no hay pose T ni error: el animador usa la hermana viva.
2. **Iconos**: `dataStorage.abilityIcons.danteQuickSwing` (93128054651045) y
   `danteWingbeat` (13456497554) son los **originales de PursuitCore**. Si se
   ven en blanco (assets privados), sube los tuyos y cambia las ids.
3. **Habilidades genéricas de Dante** (opcional): en
   `CharacterLoadoutGUI` → `ALLOWED_SKILLS_PER_CHARACTER.dante` dejé
   `{"punch","block","speedBoost"}`. Edítalo a tu gusto.

---

## 7. Qué se verificó y qué NO

**Verificado en el entorno de pruebas**
- Los **13 archivos** de código compilan con el compilador Luau oficial (0.680).
- Banco de pruebas de comportamiento **sobre los archivos reales** (con mocks
  de la API de Roblox): **351 comprobaciones, 0 fallos, 0 errores de runtime**,
  incluido el cableado ejecutado con el **router y el módulo `shortcuts` reales
  del juego** (lo que faltaba en la primera versión) — cooldowns,
  validación de golpes (rango/cono/ventana), iframes con dueño, puntería,
  confirmación ratón/R2/táctil, vuelo, rebote, aterrizaje, cancelaciones,
  watchdogs, la Hurtbox (renombre, soldadura, flags, idempotencia) y el
  animador (override, capas, ids muertas).
- Análisis estático limpio; solo se modifican los archivos de la lista; `main`
  de GitHub sin cambios nuevos.

**NO verificado (necesita una partida real)**
- Réplica en vivo de los cooldowns a los iconos, la física real del vuelo con
  los scripts de movimiento del TD, el "feel" contra un EXE en movimiento.
- Los sonidos del rig (`Swing1`, `Swing2`, `Hit`, `shriek`, `Indicator`,
  `Leap`) existen en el rig de tu dump de Studio; si el rig de tu juego no
  los tiene, las habilidades funcionan igual, solo sin sonido.
- Que los iconos originales se vean (punto 6).

Si algo falla, mándame las líneas del Output que empiecen por `[DANTE-`,
`[MORPHS][DANTE]` o `[Abilities]`.

---

## 8. Si algo sale mal (cómo volver atrás)

- **Solo las habilidades**: borra los 4 ModuleScripts nuevos (punto 3) y
  vuelve a pegar `Server/game/abilities/init.luau`,
  `StarterGui/client/abilities/init.luau`,
  `StarterGui/client/abilities/abilityBasics/init.luau`,
  `StarterGui/client/healthbars/shortcuts.luau`,
  `StarterGui/client/CharacterLoadoutGUI.client.luau` y
  `StarterGui/client/dataStorage.luau` de tu entrega anterior (o de
  `github.com/AmyRose21/src`).
- **La Hurtbox válida** vive en `morphs` y es independiente de las
  habilidades: puedes quedarte solo con eso.
- Nada de esto toca la física ni el Hip del proxy: los fixes de salto y
  movimiento (S43–S51) siguen exactamente igual.

_Hecho en la sesión 54 — CACHE.md §24 tiene el detalle técnico completo._
