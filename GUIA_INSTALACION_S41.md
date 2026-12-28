# GUÍA DE INSTALACIÓN S41 — Dante en la selección de personajes

## Qué pasó (diagnóstico)

Dante **no aparece** en la selección y la lista **termina en Amy Legacy**.
Ese síntoma es exacto: la lista de supervivientes que corre en tu juego
tiene 20 personajes y termina en `amylegacy` — o sea, **el
`dataStorage.luau` nuevo (el archivo más grande del zip, ~64 KB) no quedó
aplicado en Studio**. En la versión nueva la lista tiene 21 y termina en
`dante`.

Causas típicas de que un pegado no surta efecto:

1. El archivo no se pegó (se pasó por alto entre los 12 del zip).
2. El pegado quedó **truncado** (los editores/consolas a veces cortan
   textos muy grandes — este es el archivo más grande de todos).
3. Se pegó en el script equivocado (ojo: también existe un
   `Server/game/dataStorage.luau` — el de Dante es el de
   **StarterGui → client → dataStorage**).

## Archivos de este zip y dónde va cada uno

| Archivo del zip | Dónde va en Studio (reemplazar contenido) |
|---|---|
| `StarterGui/client/dataStorage.luau` | **StarterGui → client → dataStorage** (ModuleScript). REEMPLAZAR TODO el contenido |
| `StarterGui/client/DanteInstallCheck.client.luau` | **StarterGui → client → DanteInstallCheck** (LocalScript NUEVO; crear si no existe) |
| `Server/game/misc/DanteDebug.server.luau` | **ServerScriptService → game → misc → DanteDebug** (Script; reemplazar contenido) |
| `CACHE.md` / `LEARNING.md` | Documentación de seguimiento (fuera del juego) |

> El resto de archivos del S40 (morphs, rounds, actions, RigConverter,
> selection, healthbars, DanteAnimate, DanteMovementDebug) **siguen siendo
> válidos** — no cambiaron en S41. Si ya los pegaste, no los toques.

## Cómo pegar `dataStorage` sin que se rompa (recomendado)

1. Abre el archivo `dataStorage.luau` del zip con un editor de texto
   (Bloc de notas, VS Code...).
2. `Ctrl+E` (seleccionar todo) → `Ctrl+C`.
3. En Studio: abre el ModuleScript **StarterGui → client → dataStorage**,
   haz clic dentro del editor, `Ctrl+A` (todo el contenido viejo) y
   `Ctrl+V` (reemplazo total).
4. **Verifica el final del archivo**: la última línea debe ser
   `return dataStorage`. Si ves que el texto termina a media frase,
   el copiado quedó truncado: repítelo.
5. Verifica la primera línea útil: debe verse el bloque
   `[DANTE S41 v3 - MARCADOR DE VERSION]`.

## Verificación (2 minutos)

1. Dale **Play** en Studio (necesitas "Play" con cliente, no "Run").
2. Abre la consola (tecla **F9** → pestaña del cliente local).
3. Debe aparecer:

```
[DANTE] dataStorage S41-v3 activo - dante en seleccion: SI (21 supervivientes)
[DANTE-INSTALL] OK  characters.survivors contiene 'dante' (carrusel de seleccion)
[DANTE-INSTALL] OK  characters.names contiene 'dante' (sistema de animaciones)
[DANTE-INSTALL] OK  characters.dante (stats: offset/walk/jump/run)
[DANTE-INSTALL] OK  animations.dante (idle/walk/run/jump/fall...)
[DANTE-INSTALL] OK  characterIcons.dante (icono de la lista de jugadores)
[DANTE-INSTALL] TODO LISTO en el CLIENTE: Dante integrado.
```

4. Si en cambio sale `FALTA ...` o el print de `dataStorage` dice
   `ARCHIVO VIEJO`, el pegado no surtió efecto: repítelo.
5. En la selección de personajes, avanza con la flecha hasta después de
   **AMY LEGACY**: debe aparecer **DANTE**.

## Checklist de assets en Studio (para que el morph funcione)

Estos son objetos 3D/instancia, no scripts — verifícalos una vez:

- [ ] **Rig de Dante**: `Workspace → characters → Dante` (o `dante`):
      un Model que SEA el rig R15 (con Humanoid), o un contenedor
      `Dante` cuyo hijo `StarterCharacter` sea ese rig.
      *morphs.server mueve `Workspace.characters` a ServerStorage al
      arrancar; es normal.*
- [ ] (Opcional, solo el muñeco de preview en la sala) **dante dummy** en
      `ReplicatedStorage → dummies → selection` con `HumanoidRootPart` y
      `controller`. Si falta, el preview se omite con un aviso pero
      **no cuelga la selección**.

El servidor reporta el estado del rig en la consola del servidor:

```
[DANTE-DEBUG-SV] rig de Dante ENCONTRADO en ServerStorage.characters.Dante (146 descendientes). Instalación del rig OK.
```

o, si falta:

```
[DANTE-DEBUG-SV] NO se encontró el rig R15 de Dante en ServerStorage.characters...
```

## Si algo sigue fallando

- **Dante sale en el carrusel pero al elegirlo no pasa nada** → falta el
  `Server/game/morphs.server.luau` nuevo (S40) o el rig (checklist de
  arriba). La consola del servidor lo dice con `[MORPHS][DANTE]`.
- **Sale `FALTA characters.survivors contiene 'dante'`** → el pegado del
  dataStorage no surtió efecto: repítelo (paso a paso, verificando el
  final del archivo).
- **Error de sintaxis en dataStorage** → pegado truncado: volver a
  copiar TODO el archivo.
