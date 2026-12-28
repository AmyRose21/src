# GUÍA DE INSTALACIÓN — S50 · SALTOS: TODOS USAN LA ANIMACIÓN DE SALTAR

## Qué corrige esta versión

Tu video lo confirmó: con S49, los saltos parada/caminando mostraban la
animación de saltar, pero el salto **corriendo** salía con la animación de
**caída** desde el despegue. Eso era el diseño de S49 y no es lo que quieres.

**S50:**
- **TODO salto usa la animación `jump`** — parada, caminando o corriendo.
  Se ve la animación de saltar al despegar (mínimo 0.3 s en pantalla).
- **`fall` queda solo para caídas reales:** caídas de borde, resortes/anillos
  que te lanzan por el aire, y la parte final de un salto (tras sus primeros
  0.3 s en el aire).

La detección por evento y el fix de colisión del cuerpo (S49) siguen igual.

## Archivos que vienen en el zip (solo los modificados)

| Archivo del zip | Dónde va en Studio | Tipo |
|---|---|---|
| `DanteAnimator.client.luau` | `StarterGui > client > DanteAnimator` | LocalScript |
| `DanteMovementDebug.client.luau` | `StarterGui > client > DanteMovementDebug` | LocalScript |
| `GUIA_INSTALACION_S50.md` | (esta guía) | — |
| `EXPLICACION_ANIMACION_DANTE.md` | (documento de explicación) | — |
| `CACHE.md`, `LEARNING.md` | (memoria de la asistente) | — |

No cambies nada más: `morphs`, `dataStorage`, `DanteDebug` del servidor,
`animationTables` y el `DanteAnimate` interno del rig siguen siendo los de
S45–S47.

## Pasos

1. Abre el juego en Roblox Studio.
2. Ve a `StarterGui > client`.
3. Abre **`DanteAnimator`** (LocalScript), borra todo su contenido y pega el
   de `DanteAnimator.client.luau` del zip.
4. Abre **`DanteMovementDebug`** (LocalScript), borra todo su contenido y
   pega el de `DanteMovementDebug.client.luau` del zip.
5. Guarda y publica.

## Cómo comprobar que quedó bien instalado

Entra a una partida y elige a Dante. En la consola (F9) debe aparecer:

- `[DANTE-ANIMATOR] Animador EXTERNO de Dante S50 cargado...`
- `[DANTE-ANIMATOR] S50 externo activo (jugador TU_NOMBRE). idle:dataStorage, ...`
- `[DANTE-DEBUG] BUILD S50 ACTIVO (cliente)...`

Y en el panel F8, la fila **Anim** debe decir `idle · S50-ext`.

Si dice `S49-ext` o `S47-ext`, el script que pegaste es el viejo: repite los
pasos 3 y 4.

## Qué probar en el juego

1. **Parada:** salta → animación de saltar.
2. **Caminando:** salta → animación de saltar.
3. **Corriendo:** salta → **animación de saltar al despegar** (esto es lo que
   cambiaba); tras unos instantes en el aire pasa a la de caer.
4. **Resorte/anillo que te lanza:** animación de caída (sin pasar por la de
   saltar).
5. Panel F8 abierto mientras corres y saltas: la fila **Anim** debe marcar
   `jump` al saltar y `fall` después, también corriendo.

## Notas

- Si en tu copia de `dataStorage` existe una clave `sprintJump`, se ignora
  (todo salto usa `jump`).
- El animador interno del rig (`DanteAnimate`, S46) no cambió. Si algún día
  lo pegas dentro del rig, el externo se retira y los saltos vuelven al
  comportamiento viejo. No lo instales.
- El fix de colisión del cuerpo (S49) sigue incluido en estos mismos
  archivos: si aún no habías visto el aviso
  `COLISION ON en parte del rig '...' -> desactivada en cliente`, camina y
  sube escalones con el panel abierto y cuéntame qué aparece.
