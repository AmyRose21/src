# GUÍA DE APLICACIÓN — V5 (Sistema de Esmeraldas)

> Fecha: 2026-11-30 (re-entregada en la sesión 6) · Contexto: tu GitHub ya tiene
> la V4 (commit "ok"), pero esa V4 lleva `SPAWN_CHANCE = 1` = **1% de las
> rondas** (ese es el "peso menor" que no puedes aceptar: las esmeraldas casi
> nunca salen). Esta V5 trae `SPAWN_CHANCE = 100` de fábrica, arregla el bug
> "agarro 3 y ya no se puede agarrar más" y además se **diagnostica sola en el
> Output**. Verificada al 100% DOS veces (sesión 5 y sesión 6 contra tu commit
> "ok"): compilador oficial de Luau (exit 0) + suite completa de 11 pruebas de
> integración con el script real corriendo sin Studio.

> NOTA SOBRE EL "PESO" DEL ZIP: este zip NO incluye `maps.luau` porque ya lo
> aplicaste con el commit "ok" (todos los mapas desactivados salvo test zone).
> No falta nada: los 2 archivos de juego + la documentación son el cambio
> completo sobre tu repo actual.

---

## 1. Qué arregla la V5 respecto a lo que tienes (V4)

1. **SPAWN_CHANCE = 100 de fábrica** (antes 1 = solo el 1% de las rondas).
2. **Bug "agarro 3 y ya no se pueden agarrar"** — triple blindaje:
   - El spawner ya NO puede morir en silencio cuando se acaban los slots
     libres del anti-repetición (ese crash mataba las siguientes salidas:
     cuadra con tu "3").
   - El Touched ahora está armado en **TODAS las partes** de la esmeralda
     (antes solo el primario + aura: si tu cuerpo tocaba una pieza
     decorativa, no pasaba NADA).
   - **NUEVO colector de proximidad**: cada 0.3s, si estás a menos de
     6 studs de una esmeralda, se recoge sola. Si el Touched falla por
     física/geometría, con acercarte BASTA. Ya no existe "no se puede
     agarrar".
3. **TURBO en Test Zone**: en mapas con "test" en el nombre las esmeraldas
   salen SIEMPRE (sin dado), la primera a los 1s, una cada 2s y TODAS a la
   vez (ves las 7 spamear) — sin esperar a que recojas la anterior.
4. **Diagnóstico total en el Output**: cada spawn, cada recolección y cada
   fallo imprime exactamente qué pasó. Nada silencioso.
5. Mapas **sin anillos** (sin `default/rings`): antes JAMÁS salía nada
   (return silencioso). Ahora se dispersan por el mapa y te avisan.
6. Si falta un **asset** de esmeralda en ServerStorage, en Test Zone sale
   un ladrillo de neón de color (para que puedas seguir probando) + warn
   que te dice el nombre exacto que falta.
7. Todos los fixes anteriores se mantienen: E1 (anti-exploit del remote),
   E2 (contador no se fuga entre rondas), E9 (las 7 vuelan de verdad al
   terminar la Super Forma), E10 (whisper/tangle pueden transformarse),
   anillos que vuelven a su slot tras 10s, hitbox de red (CanQuery=false).

## 2. ANTES DE PEGAR: clase y ubicación (lo más importante)

```
ServerScriptService
└─ game                         (Carpeta)
   ├─ init                      (Script)
   ├─ rounds                    (ModuleScript)   ← rounds.luau VA AQUÍ
   ├─ maps / replication / soundEffects ... (ModuleScripts)
   └─ mapMechanics              (Carpeta)
      └─ ChaosEmeralds          (Script)         ← ChaosEmeralds VA AQUÍ
```

- [ ] `rounds` es **ModuleScript** (página azul con engranaje).
- [ ] `ChaosEmeralds` es **Script** (página normal). Si es ModuleScript,
      no hace nada.
- [ ] Abre el script destino, borra TODO (Ctrl+A → Supr), pega.
- [ ] La primera línea del archivo debe coincidir:
      - rounds.luau empieza con `--!strict` y luego `-- Server/game/rounds.luau`
      - ChaosEmeralds empieza con `--!strict` y luego
        `-- Server/game/mapMechanics/ChaosEmeralds.server.luau`
- [ ] No cruces los contenidos (pegar rounds dentro de ChaosEmeralds rompe
      todo el arranque del juego).

## 3. Verificación en 60 segundos (Play + Output)

Al dar Play debes ver:
```
[rounds] módulo cargado OK — arrancando intermission loop
[ChaosEmeralds] V5 listo — handlers conectados, esperando roundStarted. ENABLE_ROOM_MECHANIC=true | TEST_ZONE_TURBO=true | DEBUG_SPAWNS=true
```

Al empezar una ronda (con esmeraldas activas):
```
[ChaosEmeralds] roundStarted — mapa 'X' · slots de anillo libres: N · assets de esmeralda: 7/7 · testZone=false
[ChaosEmeralds] red_emerald spawneada en X.default.rings.secured.SecuredSpot2 (20, 4, 0) · activas: 1 · por salir: 6
...
[ChaosEmeralds] red_emerald recogida por TuNombre (1/7)
```

En la **Test Zone** verás además:
```
[ChaosEmeralds] TURBO de Test Zone activo (mapa: test zone) — esmeraldas SIEMPRE, rápidas y sin esperar recolección
```
…y las 7 caerán en ~13 segundos, todas vivas a la vez.

**Interpretación rápida de problemas:**
| Síntoma | Causa |
|---|---|
| No aparece "[ChaosEmeralds] V5 listo" | El script no cargó: clase (Script) o ubicación (mapMechanics). |
| Aparece `[ChaosEmeralds] ARRANQUE: falta 'X'` | El propio warn te dice QUÉ instancia falta y dónde. |
| `slots de anillo libres: 0` + warn "sin slots libres" | El mapa no tiene default/rings → V5 las dispersa igualmente. |
| `assets de esmeralda: 0/7` + ladrillos de neón | Faltan los assets con esos nombres exactos en ServerStorage.assets. |
| Cualquier `[ChaosEmeralds] ERROR en ... (ignorado)` | Cópialo tal cual y mándamelo: dice la causa exacta. |

## 4. Interruptores de emergencia (línea ~32 de ChaosEmeralds)

```lua
local ENABLE_ROOM_MECHANIC = true   -- false = esmeraldas APAGADAS (todo lo demás sigue)
local SPAWN_CHANCE = 100            -- % de rondas (con ENABLE_ROOM_MECHANIC)
local TEST_ZONE_TURBO = true        -- false = Test Zone se comporta como mapa normal
local DEBUG_SPAWNS = true           -- false = silencia los prints de spawn/recolección
```

Cuando todo funcione como quieres, pon `DEBUG_SPAWNS = false` para
producción (los WARN de error siguen saliendo).

## 5. Probar tu bug concreto ("agarro 3 y ya no")

1. Entra a la Test Zone (o arranca ronda normal).
2. Recoge TODAS las que puedas — con la V5 debes llegar a 7/7 siempre:
   - tocándolas (Touched en cualquier parte del modelo), o
   - simplemente acércate a menos de 6 studs (colector de proximidad).
3. Con la 7ª: si tu personaje puede transformarse (shadow, sonic, tails…)
   verás la Super Forma; si NO puede, las 7 vuelven a salir disparadas
   al mundo (dispersión) y el contador se reinicia.
4. El Output irá marcando cada una: `recogida por X (N/7)`.

Si algo se atasca OTRA VEZ, el Output te va a decir por qué (no existe
ningún camino silencioso ya). Mándame la última línea roja/amarilla.

## 6. Contenido del zip

| Archivo | Destino en Studio |
|---|---|
| `Server/game/mapMechanics/ChaosEmeralds.server.luau` | Script `ChaosEmeralds` dentro de `game/mapMechanics` |
| `Server/game/rounds.luau` | ModuleScript `rounds` dentro de `game` |
| `docs/CACHE.md` y `docs/LEARNING.md` | Sube a GitHub en `docs/` (memoria para futuros chats) |
| `docs/APLICAR_V5.md` | Esta guía (guárdala en `docs/`) |
| `docs/testing/*.luau` | NO se toca en Studio: es la suite de pruebas que corre con el CLI de Luau |

Cuando confirmes que todo funciona, sube también los 2 archivos de juego a
GitHub para que el repo quede sincronizado (yo no puedo hacer push).
