# GUÍA DE INSTALACIÓN — SESIÓN 54 (S54) · v3
# Dante Parte 2: sus 2 habilidades + la Hurtbox como hitbox válida del TD

> **Base**: `origin/main` = `28c8a9a` (el commit donde ya está la primera versión
> de S54 **y tus ids de animación publicadas**). Verificado con fetch el
> 2026-12-29.

---

## 1. Qué corrige esta versión (v3)

Dos fallos que viste al probar:

| Fallo | Causa | Arreglo |
|---|---|---|
| Al terminar el ciclo de la animación **Idle**, Dante se queda en **pose T** | El animador le quitaba el bucle a una animación **prestada** (la de parada) cuando una habilidad no tenía su propia animación cargada | `DanteAnimator`: las animaciones de habilidad solo se configuran si son exclusivas de su estado; una animación compartida **nunca** se toca |
| **Wingbeat acababa muy rápido** | En el juego de origen, después del salto hay una **espera de 0.1 s** antes de empezar a bajar la velocidad; yo no la había portado, así que el primer recorte ocurría en el suelo y el vuelo moría al instante | `wingbeat`: espera de 0.1 s portada. El cuerpo sube ~2 studs con el +20 intacto y el vuelo dura lo mismo que en el original |

La invulnerabilidad y la hitbox mientras `WingbeatJump` está en true **ya estaban
bien en el servidor**: duran todo el vuelo y se cortan al tocar suelo o al
impactar a un EXE. Lo que faltaba era que el vuelo del cliente no terminara al
inicio.

## 2. Archivos que REEMPLAZAS por los del zip (4)

Segunda versión de esta entrega: si ya instalaste el parche del cableado, estos
4 archivos son todo lo que falta.

| Archivo en el zip | Dónde está en el explorador de Studio | Tipo |
|---|---|---|
| `StarterGui/client/abilities/abilityBasics/dante/init.luau` | `StarterGui > client > abilities > abilityBasics > dante` | ModuleScript |
| `StarterGui/client/abilities/abilityBasics/dante/wingbeat.luau` | `StarterGui > client > abilities > abilityBasics > dante > wingbeat` | ModuleScript |
| `StarterGui/client/abilities/abilityBasics/init.luau` | `StarterGui > client > abilities > abilityBasics > init` | ModuleScript |
| `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |

Importante:

- Pega el archivo **completo**, sin aplicar cambios a mano.
- **`dataStorage.luau` NO va en este zip y no lo toques**: tiene tus ids
  publicadas (swing1 125614243837947, swing2 102831718121320, wingbeatPrepare
  82676677816660, wingbeatLeap 73677989351581, wingbeatHit 83182412049801).
  Se conservaron tal cual.
- `CACHE.md` y `LEARNING.md` van en el zip pero **no se pegan en Studio**
  (documentación para futuras sesiones; el detalle técnico está en `CACHE.md §24`).
- Si algún día empiezas de cero: la primera versión completa de S54 ya está en
  el repo (`28c8a9a`) + este parche = entrega final.

## 3. Instalación desde cero (solo si no tienes nada de S54)

Todo lo de S54 ya está subido al repo en `28c8a9a` (servidor, cliente,
morphs, depuración, animador) salvo los 4 archivos de este parche. Con el repo
al día en Studio + los 4 archivos del punto 2 queda completo. Los ModuleScripts
nuevos de S54 son:

```
ServerScriptService > game > abilities > dante            (ModuleScript)
StarterGui > client > abilities > abilityBasics > dante    (ModuleScript)
    ├── quickSwing                                         (ModuleScript)
    └── wingbeat                                           (ModuleScript)
```

## 4. Cómo comprobar que quedó bien instalado (ventana Output)

| Cuándo | Línea esperada | Si NO aparece / sale otra cosa |
|---|---|---|
| Al arrancar (servidor) | `[DANTE-ABILITIES-SV] S54 Modulo de habilidades de Dante (Quick Swing + Wingbeat) cargado…` | Falta el ModuleScript `dante` del servidor o se llama distinto. El resto de habilidades sigue funcionando (el dispatcher está protegido). |
| Al morphear a Dante (servidor) | `[MORPHS][DANTE] [S54] Hurtbox de PursuitCore validada como hitbox del TD: …` | Si sale `…El rig no trae Hurtbox…` el rig de ServerStorage no tiene la parte `Hurtbox`. |
| Al morphear a Dante (cliente) | `[DANTE-ABILITIES] Habilidades de Dante cableadas (quickSwing E + wingbeat Q) · S54` | El cableado no se completó: tienes la versión vieja de `abilityBasics/dante` o `abilityBasics/init`. Mira si justo encima hay una línea roja de error. |
| Al morphear a Dante (cliente) | `[DANTE-ANIMATOR] … S54 externo activo … swing1:dataStorage, swing2:dataStorage, …` | Cada estado debe decir `dataStorage`. Si alguno dice `(hermano)`, esa animación NO cargó: revisa su id o si el asset es del dueño del juego. |
| Al pulsar E / Q | **Nada** que diga `[Abilities] Nativa sin cablear: …` | Ese aviso = cableado viejo: vuelve a pegar `abilityBasics/dante` y `abilityBasics/init`. |
| Panel F8, fila `Anim` | `… · S54-ext` y **ningún** aviso de `INSTALACION INCOMPLETA` | Archivos mezclados de versiones viejas: repite el punto 2. |

### Prueba funcional (2 minutos, con un EXE en la partida)

1. **E**: Dante gira el hacha (suena `Swing`), el icono entra en cuenta atrás de
   22 s. Si hay un EXE delante (≤ 15 studs) queda aturdido 2 s y sale empujado
   (1 s si hay más supervivientes vivos).
2. **Q**: destello magenta, sonido `Indicator`, Dante apunta hacia donde mira la
   cámara y **no puede saltar ni correr**. El icono entra en 30 s.
   - **Clic izquierdo / R2 / toque** → Dante sale volando hacia donde apunta la
     cámara, invulnerable mientras vuela. Al tocar suelo termina el vuelo.
   - Si **no haces clic** en ~3 s, o te golpean, o te aturden → se cancela y la
     habilidad queda en 10 s (igual que en el juego de origen).
   - Si pasa por encima de un EXE → lo aturde 3 s (1.5 s con más supervivientes),
     rebota hacia arriba (+100) con 0.5 s de gracia y vuelve a tener el
     **Golpe Rápido a 0**.
3. **El EXE golpea a Dante**: ahora le quita vida (la `Hurtbox` es válida).
4. Deja a Dante quieto un rato: la animación de parada **se repite en bucle**
   (ya no hay pose T al terminar el ciclo).
5. Muere/aturden a Dante a mitad de algo → todo se cancela solo y los controles
   vuelven (saltar, correr).

## 5. Cómo funcionan (resumen fiel al juego de origen)

- **Quick Swing (E)**: 0.1 s de preparación, caja 4×5×6 delante, 15 fotogramas.
  Te da 0.8 s de invulnerabilidad al pulsar. **Solo entra cuando Wingbeat no
  está apuntando** (en el original `WingbeatReady`), y en pleno vuelo su
  cooldown se pinea a 4 s para que no se use. Alternar: la primera pulsación
  es el tajo **2**, la siguiente el **1** (así lo hace el original).
- **Wingbeat (Q)**: puntería hasta 666 fotogramas (~2.8 s), salto con
  velocidad 80 (+20 vertical), **0.1 s de espera**, y desde ahí la velocidad
  vertical baja 15 cada 0.05 s. Invulnerable 0.5 s refrescados durante el vuelo.
  Lanzado desde suelo plano el salto dura ~0.3 s y recorre ~20 studs; desde una
  altura dura más; tras impactar a un EXE el rebote alarga el vuelo. Es la
  física del original: toca suelo → se acabó.
- **Daño**: ninguna de las dos habilidades quita vida; **solo aturde** (como en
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

## 6. Pendientes que solo puedes hacer tú en Studio

1. **Animaciones**: ya las publicaste y están en `dataStorage.animations.dante` ✔
   (si re-publicas una, cambia solo esa id).
2. **Iconos**: `dataStorage.abilityIcons.danteQuickSwing` (93128054651045) y
   `danteWingbeat` (13456497554) son los **originales de PursuitCore**. Si se
   ven en blanco (assets privados), sube los tuyos y cambia las ids.
3. **Habilidades genéricas de Dante** (opcional): en
   `CharacterLoadoutGUI` → `ALLOWED_SKILLS_PER_CHARACTER.dante` dejé
   `{"punch","block","speedBoost"}`. Edítalo a tu gusto.

## 7. Qué se verificó y qué NO

**Verificado en el entorno de pruebas**

- Los **13 archivos** de código de S54 compilan con el compilador Luau oficial
  (0.680).
- Banco de pruebas **sobre los archivos reales** con mocks de la API de Roblox:
  **369 comprobaciones, 0 fallos, 0 errores de runtime**. Incluye el cableado
  ejecutado con el router y el módulo `shortcuts` reales del juego, la
  pulsación como la hace el dispatcher, la cancelación del framework, los
  cooldowns en el icono, el bucle de las animaciones (pose T) y la física del
  salto de Wingbeat.
- Las pruebas nuevas se probaron **contra el código anterior**: fallan en los
  sitios exactos del cableado roto, del vuelo muerto y de la pose T.
- El anticheat de movimiento del TD se revisó para el vuelo (límites 160 /
  150 / 100 por muestra): no lo detecta.

**NO verificado (necesita una partida real)**

- La duración real del vuelo sobre el suelo de tus mapas, la réplica en vivo de
  los cooldowns a los iconos y el "feel" contra un EXE en movimiento.
- Que los iconos originales se vean (punto 6).

Si algo falla, mándame las líneas del Output que empiecen por `[DANTE-`,
`[MORPHS][DANTE]` o `[Abilities]`, desde el momento de morphear.

## 8. Si algo sale mal (cómo volver atrás)

- **Solo estas 2 correcciones**: vuelve a pegar `wingbeat.luau` y
  `DanteAnimator` de tu entrega anterior, o de `github.com/AmyRose21/src`
  (commit `28c8a9a`).
- **Las habilidades**: borra los 4 ModuleScripts nuevos y vuelve a pegar los
  archivos compartidos de S54 desde el repo anterior a esa entrega.
- **La Hurtbox válida** vive en `morphs` y es independiente de las
  habilidades: puedes quedarte solo con eso.
- Nada de esto toca la física ni el Hip del proxy: los fixes de salto y
  movimiento (S43–S51) siguen exactamente igual.

_Hecho en la sesión 54 — CACHE.md §24 tiene el detalle técnico completo._
