# Guía de instalación — Sesión 13: "El puente no carga" (edición archivo único)

## 1. Qué estaba pasando

Tu captura de consola fue la pista clave:

```
[PursuitCore] El personaje dante esta en la whitelist pero
Server/game/misc/pursuitBridge NO esta instalado. Selección cancelada...
```

Ese mensaje (de la Sesión 12) significaba: **el juego intentó cargar el
puente y falló**. El problema es que el cargador viejo fallaba **en
silencio**: si alguno de los 7 módulos de la carpeta estaba vacío, con el
pegado incompleto, o creado como `Script` en vez de `ModuleScript`, el error
quedaba oculto y solo veías ese aviso genérico al elegir a Dante.

**Importante**: revisé tu GitHub y los 7 archivos que subiste están PERFECTOS
(idénticos a lo que te entregué). O sea que el problema está en cómo quedaron
pegados en tu Studio — y hasta ahora el juego no tenía forma de decirte cuál
era el detalle exacto.

## 2. Qué cambia esta sesión (3 archivos)

| Archivo | Qué hace |
|---|---|
| `Server/game/misc/pursuitBridge.luau` | **NUEVO: todo el puente en UN solo ModuleScript** (las 7 piezas de siempre, mismo código, fusionadas). Se instala con UN pegado — ya no hay 7 módulos que puedan quedar mal. |
| `Server/game/morphs.server.luau` | Cargador nuevo: acepta el ModuleScript único **o** tu carpeta de 7 módulos (si la arreglas, también funciona). Si algo falta o falla, la consola te dice **exactamente qué** (qué módulo falta, si es del tipo wrong, o el error de sintaxis si quedó truncado). |
| `Server/global/RigConverter.server.luau` | Mismo cargador dual (sin esto, el archivo único habría perdido la protección anti-R15 de Dante). |

## 3. Qué tenés que hacer en Studio (5 minutos)

1. **Aplicar** los 3 archivos del zip (rutas de siempre).
2. En `ServerScriptService/game/misc/`:
   - **Borrá la CARPETA `pursuitBridge`** (la de los 7 módulos que falla).
     *Si preferís no borrarla, también funciona — el juego prioriza el
     ModuleScript nuevo — pero borrarla evita confusión.*
   - Clic derecho en `misc` → **Insert Object** → **ModuleScript**.
   - Renombralo exactamente: `pursuitBridge`
   - Borrá su contenido (`return {}`) y **pegá TODO el contenido** del
     archivo `pursuitBridge.luau` del zip. Guardá (Ctrl+S).
3. **Play** y mirá la consola del servidor.

## 4. Qué DEBÉS ver en consola (en este orden)

```
[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13): Dante disponible.
[RigStabilizer]: Estándar PursuitCore detectado — los personajes PursuitCore conservarán su R15 nativo.
[PursuitCore] Host listo: Remotes/GameData/Teams/workspace.Players provisionados (si faltaban).
[PursuitCore] Dummy de seleccion 'dante dummy' creado a partir del rig (si-falta).
```

Las **dos primeras son OBLIGATORIAS** (demuestran que los dos cargadores
leyeron el puente). Después: elegí DANTE → el dummy aparece en el escenario
→ en consola `[PursuitCore] Dante attach completo (rig R15 nativo + puente).`
→ tu personaje ES Dante, con cola y alas, sin invisible.

## 5. Si algo falla (ahora el juego te dice QUÉ)

| Mensaje en consola (al iniciar) | Significado | Arreglo |
|---|---|---|
| `...NO tiene pursuitBridge (ni ModuleScript ni carpeta)` | No creaste el ModuleScript, o está en otra carpeta | Crear `ModuleScript` llamado `pursuitBridge` DENTRO de `game/misc` |
| `game/misc tiene 'pursuitBridge' pero es un Script` | Lo creaste como Script (verde) en vez de ModuleScript | Clic derecho → Insert Object → **ModuleScript** |
| `El ModuleScript pursuitBridge EXISTE pero no cargo: <error>` | El pegado quedó vacío o cortado a la mitad | Reemplazar el contenido con el archivo COMPLETO |
| `La CARPETA pursuitBridge esta incompleta: 'X' falta...` | Elegiste arreglar tu carpeta y falta un módulo | Crear ese ModuleScript — o mejor: pasar al archivo único |
| `...pero uno fallo al cargar: <error>` | Un módulo de la carpeta quedó vacío/truncado | Repegar ese módulo — o pasar al archivo único |

Y si igual elegís a Dante sin puente: los **botones vuelven a aparecer**
(mecanismo `selectionError`) y el aviso te manda a leer el mensaje de inicio.

## 6. Rollback

1. Borrar el ModuleScript `pursuitBridge` (y/o restaurar la carpeta vieja).
2. Restaurar `morphs.server.luau` y `RigConverter.server.luau` de la sesión
   anterior.
Nada más — ningún otro sistema tocó esta sesión.

## 7. Archivos del zip

```
Server/game/misc/pursuitBridge.luau      (NUEVO — archivo único)
Server/game/morphs.server.luau           (modificado — cargador dual)
Server/global/RigConverter.server.luau   (modificado — cargador dual)
docs/CACHE.md                            (actualizado)
docs/LEARNING.md                         (actualizado)
GUIA_SESION13.md                         (esta guía)
```
