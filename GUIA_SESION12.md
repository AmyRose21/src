# Guía de instalación — FIX Sesión 12: "Dante no se selecciona"

## 1. Qué estaba pasando

Me mandaste la captura de cómo construiste a Dante en Studio y con eso encontré
la causa exacta. Tu estructura es:

```
ServerStorage.characters (la carpeta de personajes)
├── Dante (Folder)   ← solo contiene FacialExpressions
└── Dante (Model)    ← el rig R15 completo (Humanoid, Tail, Wings, Face, Weapon...)
```

El código de la Sesión 11 esperaba **UN solo contenedor** con todo adentro
(`Dante { FacialExpressions + StarterCharacter }`). Como tienes **dos hijos que
se llaman igual**, el buscador agarraba el **primero** (el Folder, que solo
tiene el ModuleScript). Resultado: el morph te escondía el avatar, ponía los
tags… pero **el rig nunca entraba al personaje** = jugador fantasma, sin dummy
en el escenario, y para ti "el juego hacía como que no elegiste nada".

**No hiciste nada mal** — tu estructura es igual de válida. El código ahora
acepta tu estructura y también las otras dos formas posibles.

## 2. Qué se arregló (8 archivos)

| Archivo | Arreglo |
|---|---|
| `Server/game/misc/pursuitBridge/pursuitStandard.luau` | **NUEVO `resolveParts()`**: encuentra el rig, el contenedor y las caras en CUALQUIER estructura: (A) contenedor único, (B) **Folder + Model hermanos como el tuyo**, (C) Model solo con caras adentro. Avisa en consola si falta algo o si hay dos carpetas "characters". |
| `Server/game/morphs.server.luau` | Para PursuitCore ya NO se usa el dummy TD: el **rig completo se inyecta como hijo del avatar** (sin renombres, sin migrar juntas, sin escalar). Si algo falta, **los botones de selección vuelven a aparecer** (mecanismo nativo `selectionError` del juego) + mensaje claro en consola. Protección extra: si eligen a Dante y el puente no está instalado, se cancela con aviso (nunca más fantasma). |
| `Server/game/misc/pursuitBridge/pursuitCharacter.luau` | El contenedor de CharacterScripts se busca con `resolveParts` (también funciona con tu estructura). |
| `Server/game/misc/pursuitBridge/faceBridge.luau` | Las caras se buscan con `resolveParts`: encuentra tu `FacialExpressions` esté donde esté (Folder hermano, contenedor, o dentro del rig). Si no lo encuentra, usa la tabla del registro (mismos 4 IDs). |
| `Server/game/misc/pursuitBridge/pursuitHost.luau` | **Crea si-falta el "dante dummy"** en `ReplicatedStorage.dummies.selection` (clonado de tu rig, anclado, con el `controller` que el cliente espera). Así Dante **aparece en el escenario** al elegirlo — antes el cliente se quedaba esperando un dummy que no existía. |
| `StarterGui/client/selection/init.luau` | La tabla de alturas del escenario NO tenía a `dante` (ni a `lilac` — bug viejo que también crasheaba): sin esa entrada, el cliente daba error al posicionar el dummy. Agregadas `dante = 5` y `lilac = 4`. |
| `StarterGui/client/dataStorage.luau` | `characterIcons.dante` con los iconos oficiales (Quick Swing / Wingbeat) para el menú de loadout. |
| `StarterGui/client/default.luau` | Dante agregado a la lista de salto libre: **sin el cooldown de salto de 1.8s del TD** (fiel a su juego de origen). |

## 3. Qué tenés que hacer en Studio

1. Aplicar los 8 archivos del zip (respetando las rutas).
2. **NADA más.** Tu estructura actual (Folder "Dante" + Model "Dante" como
   hermanos, donde tengas a los demás personajes) ahora es 100% válida tal
   cual está. No renombres nada.

Si querés verificar dónde están: los dos items "Dante" deben vivir **dentro de
la carpeta de personajes** (en Studio suele ser `workspace.characters`, que el
juego mueve a `ServerStorage.characters` al iniciar). Si están en otro lado,
moverlos ahí.

## 4. Cómo probar (en orden)

1. Play en Studio → esperá que cargue el servidor. En consola debería aparecer:
   `[PursuitCore] Dummy de seleccion 'dante dummy' creado a partir del rig (si-falta).`
2. Elegí DANTE en el carrusel (Space/click):
   - El **dummy de Dante aparece en el escenario** de selección.
   - En consola del servidor: `[PursuitCore] Dante attach completo (rig R15 nativo + puente).`
   - Tu personaje se ve como Dante (rig R15 con cola/alas), NO invisible.
3. **Anti-R15**: en consola NO debe aparecer `[RigStabilizer]: Fix aplicado a …`
   para vos; sí puede aparecer `[PursuitCore] Proxy preparado para …`.
4. **Prueba de fallo visible (opcional)**: renombrá temporalmente el Model
   "Dante" a "DanteX", elegí DANTE → los botones deben **volver a aparecer**
   solos y la consola dice exactamente qué estructura espera. Devolvé el nombre.
5. Movimiento: caminá, corré, saltá (sin cooldown — fiel al origen). Si copiaste
   el InputControl de PursuitCore (`ReplicatedStorage.CharacterMovesets`), sus
   movimientos (Quick Swing / Wingbeat) responden a sus teclas originales.
6. Caras: bajale `displayPlayers.<tu>.health` desde el explorador → cara `Hurt`
   3s → vuelve a `Neutral`.
7. Ronda normal con Amy (u otro) + Dante a la vez: ambos funcionan, consola sin
   errores rojos.

## 5. Notas

- El dummy del escenario queda **estático** (las animaciones de Dante en el TD
  son placeholders en 0). Si querés que se mueva en el escenario, pasame los
  IDs de animación de tu copia de PursuitCore y los relleno.
- Si en el futuro agregás otro personaje PursuitCore (Mikaela, Nyan…): entrada
  en `pursuitStandard.REGISTRY` + `PURSUITCORE_NAMES` en morphs + las listas de
  siempre. `resolveParts` se encarga del resto, con la estructura que sea.
- Rollback: mismo procedimiento de la Sesión 11 (comentar los bloques
  `[FIX SESION 12]` / `[NUEVO: PUENTE PURSUITCORE]`). Nada quedó híbrido.

## 6. Archivos del zip

```
Server/game/morphs.server.luau                      (modificado)
Server/game/misc/pursuitBridge/pursuitStandard.luau (modificado)
Server/game/misc/pursuitBridge/pursuitCharacter.luau(modificado)
Server/game/misc/pursuitBridge/pursuitHost.luau     (modificado)
Server/game/misc/pursuitBridge/faceBridge.luau      (modificado)
StarterGui/client/selection/init.luau               (modificado)
StarterGui/client/dataStorage.luau                  (modificado)
StarterGui/client/default.luau                      (modificado)
docs/CACHE.md                                       (actualizado)
docs/LEARNING.md                                    (actualizado)
GUIA_SESION12.md                                    (esta guía)
```
