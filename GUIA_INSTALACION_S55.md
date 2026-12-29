# GUÍA DE INSTALACIÓN — SESIÓN 55 (S55)
# Dante: pose de preparación y de golpe visibles · buff del LMS · menús nuevos (Trophy Control, botón de opciones, skins)

> **Base**: `origin/main` = `b5bb63d` (tu repo con todo lo de S54). Verificado
> con un clon fresco el 2026-12-29. Este zip trae **solo los archivos
> modificados o creados** en esta sesión.

---

## 1. Dante — por fin se ven la preparación y el golpe (FIX 5)

Me dijiste el dato que faltaba: **la animación de preparación dura 1 frame y
está en loop** (y la de golpe igual). En Roblox una animación de **un solo
fotograma** reporta duración **0**, igual que una animación que todavía no
cargó. El animador usaba "duración > 0" para saber si una animación estaba
viva, así que las dos poses de 1 frame se tomaban por "no disponibles" y se
sustituían por la de parada. Los tres arreglos anteriores movían el momento
de la comprobación, pero seguían dependiendo de esa duración: por eso nunca
se arregló del todo.

**Qué cambia ahora**: la animación de la habilidad se reproduce **encima** de
la animación del cuerpo, sin detenerla y sin mirar la duración.

| Situación | Antes (S54) | Ahora (S55) |
|---|---|---|
| Puntería (Q) | Dante se queda en parada normal | **Pose de preparación** todo el tiempo que apuntes |
| Golpe al EXE en el aire | Parada normal | **Pose de golpe** y se mantiene hasta tocar el suelo |
| Animación tardando en cargar | Pose T o parada | El cuerpo sigue animando normal y la pose aparece en cuanto carga |
| Id que no carga | Parada prestada + aviso | El cuerpo sigue animando normal **nunca pose T** + aviso con el nombre |

Quick Swing (E) y el salto del Wingbeat no cambian.

## 2. Dante — buff de la pasiva LMS

La ficha original: *"LMS Ability · Passive · During Last Man Standing, all
stuns Dante inflicts last twice as long"*. Con tus números:

| Aturdimiento | Fuera de LMS | En LMS (antes) | **En LMS (ahora)** |
|---|---|---|---|
| Golpe Rápido [E] | 1 s | 2 s | **2.5 s** |
| Golpe de Alas [Q] | 1.5 s | 3 s | **4.5 s** |

- **Cuándo cuenta como LMS**: cuando queda **un solo superviviente vivo** y el
  modo LMS está **activado** (el mismo modo que la música LMS de Amy), o cuando
  el juego ya marcó `LMSActive`. Es la misma señal que usa la habilidad LMS de
  Sonic.
- **Ojo en Studio**: allí el interruptor LMS nace **apagado**. Para probar el
  buff, enciende "LMS: ACTIVADO" en el menú de skins de Amy (o deja que el
  servidor lo encienda al quedar un superviviente).
- **Cambiar los valores**: en `Server/game/abilities/dante`, tabla
  `LMS_STUN` al inicio del archivo (`QUICK_SWING = 2.5`, `WINGBEAT = 4.5`).

## 3. Menús nuevos ("Void Glass")

Los tres menús de la dueña ahora comparten un mismo aspecto: panel oscuro
redondeado, botones con brillo al pasar el ratón y presión al tocar, textos
Gotham, avisos (toasts) discretos y todo se adapta al tamaño de la pantalla.

| Menú | Archivo | Qué cambia |
|---|---|---|
| **Trophy Control** (💝) | `StarterGui/client/GrabClient.client.luau` | Ventana moderna y adaptable; el candado de ronda ya no tapa las tarjetas de estado (ahora hay un aviso y los botones quedan atenuados); el chip "EN RONDA" ya no se monta sobre el título; textos largos envueltos; la posición guardada se recoloca dentro de la pantalla; un solo camino de aviso de "solo en el lobby"; el aviso de identificar ya no se bloquea; toast abajo a la derecha (no choca con el del menú de opciones); se puede abrir/cerrar desde el menú de opciones |
| **Botón de opciones** (☰) | `Client/GUIHub.client.luau` | Píldora moderna con ☰ y panel de opciones con filas redondeadas, icono a la izquierda y estado a la derecha; **nueva opción "Trofeos"** que abre/cierra el Trophy Control; todo lo demás (Bajos Recursos, guardado en la nube, arrastre) funciona igual |
| **Skins** (Amy, Manuel, Rouge, Sally, Sonic, Shady) | `StarterGui/client/<X>VariantGUI.client.luau` (6 archivos) | Tarjetas de skin en 2 columnas con la skin elegida marcada (✓), título con el color del personaje, minimizar/cerrar con burbuja para reabrir, posición y estado guardados en la nube para los seis |

### Qué NO cambia (para que nada se rompa)
- Los nombres de las GUIs, los remotes, las claves de la nube y el acceso
  solo para la dueña siguen idénticos. El menú de opciones sigue encontrando
  las GUIs por su nombre.
- `dataStorage.luau` **no va en este zip**: tus ids publicadas siguen ahí.

## 3b. ⚠️ Si también usas el zip del OTRO chat (hitbox del arma / FIX 6)

En paralelo a este chat, otro chat preparó dos cosas para Dante que **todavía
no están en tu repo**: la **hitbox del arma** en el Golpe Rápido (su
`quickSwing.luau`) y su versión del animador (FIX 6). Para que nada se pise:

| Archivo | Cuál instalar |
|---|---|
| `StarterGui/client/abilities/abilityBasics/dante/quickSwing.luau` | El del **otro chat** (hitbox del arma). Este chat no lo toca y el servidor de abajo lo acepta. |
| `StarterGui/client/DanteAnimator.client.luau` | El de **este chat (S55)**, instalado **el último**. Es una versión más completa de su FIX 6: las poses de 1 frame se ven, nunca hay pose T y se cortan al morrer o ser aturdido en el mismo frame. |
| `Server/game/abilities/dante.luau` | El de **este chat (S55)**, instalado **el último**. Trae el buff LMS **y** acepta los golpes con el arma (`"weapon"`) del otro chat. |

Si no usaste el otro zip, ignora esta sección: instala los 10 archivos de
este zip y listo.

## 4. Archivos que REEMPLAZAS por los del zip

| Archivo en el zip | Dónde está en el explorador de Studio | Tipo |
|---|---|---|
| `StarterGui/client/DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |
| `Server/game/abilities/dante.luau` | `ServerScriptService > game > abilities > dante` | ModuleScript |
| `StarterGui/client/GrabClient.client.luau` | `StarterGui > client > GrabClient` | LocalScript |
| `Client/GUIHub.client.luau` | `StarterPlayer > StarterPlayerScripts > GUIHub` | LocalScript |
| `StarterGui/client/AmyVariantGUI.client.luau` | `StarterGui > client > AmyVariantGUI` | LocalScript |
| `StarterGui/client/ManuelVariantGUI.client.luau` | `StarterGui > client > ManuelVariantGUI` | LocalScript |
| `StarterGui/client/RougeVariantGUI.client.luau` | `StarterGui > client > RougeVariantGUI` | LocalScript |
| `StarterGui/client/SallyVariantGUI.client.luau` | `StarterGui > client > SallyVariantGUI` | LocalScript |
| `StarterGui/client/SonicVariantGUI.client.luau` | `StarterGui > client > SonicVariantGUI` | LocalScript |
| `StarterGui/client/ShadyVariantGUI.client.luau` | `StarterGui > client > ShadyVariantGUI` | LocalScript |

- Pega cada archivo **completo**, sin aplicar cambios a mano.
- `CACHE.md`, `LEARNING.md` y esta guía van en el zip pero **no se pegan en Studio**.
- La carpeta `tools/s55_harness/` (simulador de Roblox + las pruebas de esta
  sesión, 1.136 comprobaciones) **tampoco se pega en Studio**: es para que el
  asistente pueda repetir las pruebas en la próxima sesión. Si usas Rojo,
  excluye `tools/` de tu proyecto.

## 5. Cómo comprobar que quedó bien instalado

| Cuándo | Línea esperada en Output |
|---|---|
| Al arrancar (servidor) | `[DANTE-ABILITIES-SV] S55 Modulo de habilidades de Dante (Quick Swing + Wingbeat + pasiva LMS: stuns 2.5 s / 4.5 s en Last Man Standing) cargado…` |
| Al arrancar (cliente) | `[DANTE-ANIMATOR] Animador EXTERNO de Dante S55 cargado …` |
| Al morphear a Dante | `[DANTE-ANIMATOR] S55 externo activo …` (en el resumen, `wingbeatPrepare` y `wingbeatHit` pueden decir `0s(pose de 1 fotograma o descargando)`: **es normal**) |
| Al apuntar con Q | Una sola vez: `[DANTE-ANIMATOR] 'wingbeatPrepare': la animacion reporta 0 s (pose de 1 fotograma o descarga en curso): se muestra como capa sobre la locomocion.` |
| Panel F8 de Dante | La fila **Anim** muestra `S55-ext` |

### Prueba funcional de Dante (2 minutos)
1. **Puntería (Q)**: Dante se queda en la **pose de preparación** hasta que
   hagas clic (mínimo 0.5 s).
2. **Clic**: animación de **salto** mientras vuelas.
3. **Golpe al EXE en el aire**: cambia a la **pose de golpe** y se mantiene
   hasta tocar el suelo.
4. **LMS**: con 1 superviviente y el LMS activado, el EXE queda aturdido
   **2.5 s** con E y **4.5 s** con el golpe de Q (antes 2 s / 3 s).

### Qué se probó antes de entregar (resumen)
Todo se ejecutó con los scripts reales dentro de un simulador de Roblox:
animador de Dante 88 comprobaciones, flujo completo del Wingbeat 38, servidor
LMS 23, Trophy Control 262, menú de opciones 165, selectors de skins 479 +
54 (cambio de tamaño en vivo) y los tres menús juntos 27 — **1.136 en total,
0 fallos**. Con el código anterior esas mismas pruebas fallan en los puntos
exactos de tus reportes.

### Prueba de los menús
1. Entra en el lobby: el **Trophy Control** se abre solo con el aspecto nuevo.
   Pasa el ratón por los botones (brillo), pulsa uno (se hunde un poco).
2. Ciérralo con ✕ y ábrelo con la 💝 o desde ☰ → **Trofeos**.
3. En una ronda: los botones del Trophy Control quedan atenuados y el aviso
   de "solo en el lobby" aparece al pulsarlos; las tarjetas de estado
   (mano / hombros) siguen visibles.
4. ☰ → **Skins de Amy**: tarjetas de skins; pulsa una y queda marcada con ✓.
5. Cambia el tamaño de la ventana de Studio: los menús se recolocan dentro de
   la pantalla.

Si algo no cuadra, manda captura de Output + del menú: el detalle técnico de
cada cambio está en `CACHE.md §25`.
