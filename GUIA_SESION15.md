# Guía de instalación — Sesión 15: EL FIX REAL (error de sintaxis en el puente)

## 1. Resumen en una frase

Tu diagnóstico de la Sesión 14 funcionó: el ModuleScript existe pero
"revienta al cargar" — y el culpable era **el propio archivo del puente**:
tenía **2 errores de sintaxis reales desde que lo creé** (Sesión 10). Hoy
están corregidos y verificados. **Esta es la sesión que hace que Dante
funcione.**

## 2. Qué era el error exacto (el que "no te salía")

```
SyntaxError: Ambiguous syntax: this looks like an argument list for a
function call, but could also be a start of new statement; use ';' to
separate statements   (pursuitBridge.luau, líneas 1704 y 1988)
```

En español: hay sentencias que **empiezan con paréntesis** — p. ej.
`(weld :: any).Part1 = rigRoot` — justo después de una línea que termina en
una variable. Luau no puede saber si ese paréntesis es "una llamada" o "una
sentencia nueva". Es ILEGAL, y el archivo **nunca compiló**. Por eso:

- Sesiones 10-12: el puente "no estaba instalado" (falso — estaba roto).
- Sesión 13: archivo único: mismos 2 errores heredados (los 7 módulos se
  fusionaron tal cual, con el veneno dentro).
- Roblox además **esconde** el detalle: bajo `require`, el error de sintaxis
  se reporta como el genérico "Requested module experienced an error while
  loading" — que es justo lo que te mostró el diagnóstico en vivo.

¿Por qué no lo vi antes? Mi "validador" de la Sesión 11 era una máquina de
estados (solo equilibra paréntesis/llaves); **no es un compilador** y es
ciego a errores de gramática como este. Esta sesión traje el compilador
OFICIAL de Luau (el mismo que usa Roblox) y ahí apareció todo.

## 3. Qué se corrigió (4 caracteres en total)

| Archivo | Línea | Cambio |
|---|---|---|
| `pursuitBridge.luau` (archivo único) | 1703 | `inst.Name = name` → `inst.Name = name;` |
| `pursuitBridge.luau` (archivo único) | 1987 | `(weld :: any).Part0 = rootPart` → `...rootPart;` |
| `pursuitBridge/pursuitCharacter.luau` (carpeta vieja) | 168 | `(weld :: any).Part0 = rootPart` → `...rootPart;` |
| `pursuitBridge/pursuitHost.luau` (carpeta vieja) | 401 | `inst.Name = name` → `inst.Name = name;` |

La carpeta vieja (que todavía tenés en Studio, según tu diagnóstico) tenía
LOS MISMOS errores en 2 de sus 7 módulos — la arreglo también para que no
quede ningún archivo roto en tu juego, aunque el juego use el ModuleScript.

## 4. Instalación (3 minutos)

1. En Studio, reemplazá el contenido del ModuleScript `pursuitBridge`
   (el de `ServerScriptService/game/misc/`) con el del zip. Es el mismo
   archivo con 2 caracteres más — si querés verificar: línea 1703 y 1987
   terminan en `;`.
2. Si todavía tenés la CARPETA `pursuitBridge` en misc: reemplazá
   `pursuitCharacter` y `pursuitHost` con los del zip (o borra la carpeta
   entera — más limpio; el juego ya usa el ModuleScript).
3. **Play**.

## 5. Qué vas a ver (éxito)

```
[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13): Dante disponible.
[RigStabilizer]: Estándar PursuitCore detectado — los personajes PursuitCore conservarán su R15 nativo.
[PursuitCore] Host listo: Remotes/GameData/Teams/workspace.Players provisionados (si faltaban).
[PursuitCore] Host listo: ... (puede salir 2 veces — normal, es idempotente)
[PursuitCore] Dummy de seleccion 'dante dummy' creado a partir del rig (si-falta).
```

Elegí **DANTE** → dummy en el escenario → `[PursuitCore] Dante attach
completo (rig R15 nativo + puente).` → tu personaje ES Dante (cola y alas,
sin invisible). El bloque "DIAGNOSTICO EN VIVO" ya NO debería aparecer: solo
se dispara si el puente falla.

## 6. De regalo: el barrido completo de tu repo (376 archivos)

Compilé TODO tu repo con el compilador oficial. Además de los del puente,
hay **2 errores preexistentes en archivos que nunca toqué** (te los aviso,
no los arreglé sin permiso):

| Archivo | Error | Efecto en tu juego |
|---|---|---|
| `Server/game/misc/movementGuard.server.luau:446` | Usa una **ñ** como identificador (ilegal) | Ese script ni siquiera corre (error rojo en consola) |
| `Server/game/springHandler_HILLTOP.server.luau:126` | Un `end` de más | Ese script tampoco corre |

Si querés que los arregle en la próxima sesión, decime.

## 7. Rollback

Reemplazá los 3 archivos con los de la Sesión 13/14 (o los de tu GitHub,
que aún tiene la versión rota hasta que subas esta). Nada más.

## 8. Archivos del zip

```
Server/game/misc/pursuitBridge.luau                    (modificado — 2 caracteres)
Server/game/misc/pursuitBridge/pursuitCharacter.luau    (modificado — 1 carácter)
Server/game/misc/pursuitBridge/pursuitHost.luau         (modificado — 1 carácter)
docs/CACHE.md                                          (actualizado)
docs/LEARNING.md                                       (actualizado)
GUIA_SESION15.md                                       (esta guía)
```
