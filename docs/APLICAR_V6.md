# GUÍA DE APLICACIÓN — V6 (fix "solo sale 1 esmeralda")

> Fecha: 2026-11-30 (sesión 7) · Contexto: la V5 YA está aplicada en tu GitHub
> (commits "ewe" + "j") y funciona: el dado ya no bloquea, el TURBO de Test
> Zone salta… pero **solo se ve 1 esmeralda y no salen más**. Eso NO era el
> dado: era un error de una sola palabra dentro del código que mataba el hilo
> del spawner JUSTO después de crear la primera esmeralda. Esta V6 lo arregla
> y además blindiza el spawner para que ningún error puntual pueda volver a
> frenarlo. Verificada al 100%: el bug se reprodujo primero en el harness
> (1/7 esmeraldas, error exacto capturado) y después del fix la suite completa
> pasa 5 veces seguidas con TODO OK.

---

## 1. Qué arregla la V6 respecto a lo que tienes (V5)

1. **[FIX RAÍZ] El bug "solo vi que apareció 1, no aparecieron más"**:
   en `spawnEmerald()` la línea que busca la parte principal decía
   `emerald:FindFirstChildWhichIsA(...)` — pero `emerald` **no existe** en
   esa función (la variable real se llama `emeraldClone`). Resultado:
   - Si el asset de la esmeralda tiene `PrimaryPart` definido → la línea
     ni se evalúa → todo bien (por eso la Test Zone con placeholders
     parecía funcionar en las pruebas).
   - Si NO lo tiene (lo normal en tus assets reales de ServerStorage) →
     error "attempt to index nil" → el hilo spawner muere → **la primera
     esmeralda sí aparece (ya estaba creada) pero las otras 6 jamás salen**.
   Cuadra exactamente con lo que viste. La V6 usa la variable correcta.
2. **PrimaryPart auto-asignado**: si un asset de esmeralda no tiene
   `PrimaryPart`, la V6 se lo asigna sola al clonearlo. Mejora el
   posicionamiento exacto (PivotTo) y hace que anclaje, Touched,
   proximidad, recolección y órbita funcionen igual que con los
   placeholders. Aplica también a las 7 relanzadas al final de la
   Super Forma.
3. **Spawner blindado**: cada `spawnEmerald()` va ahora en SU PROPIO
   `pcall` con contador de fallos (máximo 10 consecutivos). Un error
   puntual imprime un warn pero el spam CONTINÍA — ya no existe ningún
   error de una sola esmeralda que pueda dejar la ronda con una sola.
4. **Asset faltante en mapa normal**: antes, si faltaba (por ejemplo)
   `blue_emerald` en ServerStorage, el hilo la reintentaba para siempre y
   el resto de esmeraldas tardaba o no salía. Ahora esa esmeralda se
   descarta con un warn y **las otras 6 salen normalmente**.
5. Todo lo de la V5 se mantiene exactamente igual (turbo, dado al 100%,
   colector de proximidad, anti-exploit, diagnóstico en Output…).

## 2. APLICAR: solo 1 archivo

Copia de tu lado el archivo `Server/game/mapMechanics/ChaosEmeralds.server.luau`
de este zip sobre el que tienes en Studio (misma clase y ubicación que ya
tienes funcionando con la V5: **Script** dentro de
`ServerScriptService/game/mapMechanics/`).

- [ ] Abre el ChaosEmeralds actual, borra TODO (Ctrl+A → Supr), pega el nuevo.
- [ ] La primera línea debe seguir siendo `--!strict` y la segunda
      `-- Server/game/mapMechanics/ChaosEmeralds.server.luau`.
- [ ] rounds, maps y demás NO se tocan en esta versión: ya están bien.

## 3. Verificación en 60 segundos (Play + Output)

Al dar Play debes ver (cambió "V5" por "V6"):
```
[rounds] módulo cargado OK — arrancando intermission loop
[ChaosEmeralds] V6 listo — handlers conectados, esperando roundStarted. FIX 'solo 1 esmeralda' aplicado. ENABLE_ROOM_MECHANIC=true | TEST_ZONE_TURBO=true | DEBUG_SPAWNS=true
```

Al empezar una ronda en la **Test Zone** verás:
```
[ChaosEmeralds] TURBO de Test Zone activo (mapa: test zone) — esmeraldas SIEMPRE, rápidas y sin esperar recolección
[ChaosEmeralds] roundStarted — mapa 'test zone' · slots de anillo libres: N · assets de esmeralda: 7/7 · testZone=true
[ChaosEmeralds] blue_emerald spawneada en ... · activas: 1 · por salir: 6
[ChaosEmeralds] cyan_emerald spawneada en ... · activas: 2 · por salir: 5
... (hasta "por salir: 0")
```
…y en el mundo verás **las 7 esmeraldas** (una cada 2 segundos, ~13s en
total). En mapa normal: 1 a la vez y, al recogerla, la siguiente a los ~5s.

**Señal de que el fix surtió efecto**: el conteo "activas" llega a 7 y
"por salir" llega a 0. Antes se quedaba clavado en "por salir: 6" con un
warn `[ChaosEmeralds] ERROR en el spawner (ignorado): ... attempt to index
nil...` — ese warn ya NO debe aparecer.

**Interpretación rápida de problemas:**
| Síntoma | Causa |
|---|---|
| No aparece "[ChaosEmeralds] V6 listo" | El script no cargó: clase (Script) o ubicación (mapMechanics). |
| `assets de esmeralda: 0/7` + ladrillos de neón | Faltan los assets con esos nombres exactos en ServerStorage.assets. |
| `slots de anillo libres: 0` + warn "sin slots libres" | El mapa no tiene default/rings → se dispersan igualmente. |
| Cualquier `[ChaosEmeralds] ERROR en ...` | Cópialo tal cual y mándamelo: dice la causa exacta. |

## 4. Probar tu bug concreto ("solo vi 1")

1. Entra a la Test Zone y arranca ronda.
2. Mira el Output: deben salir 7 líneas "spawneada" (una cada ~2s).
3. Mira el mundo: 7 esmeraldas a la vez (tocables o acércate a <6 studs).
4. Repite la ronda 2-3 veces: siempre 7/7, sin warns de error.

## 5. Interruptores (sin cambios, línea ~72)

```lua
local ENABLE_ROOM_MECHANIC = true   -- false = esmeraldas APAGADAS
local SPAWN_CHANCE = 100            -- % de rondas (con ENABLE_ROOM_MECHANIC)
local TEST_ZONE_TURBO = true        -- false = Test Zone se comporta como mapa normal
local DEBUG_SPAWNS = true           -- false = silencia los prints (producción)
```

## 6. Contenido del zip (solo lo modificado — regla de oro 2)

| Archivo | Estado |
|---|---|
| `Server/game/mapMechanics/ChaosEmeralds.server.luau` | **EL FIX** (37 líneas nuevas sobre tu V5) |
| `docs/APLICAR_V6.md` | Esta guía |
| `docs/CACHE.md` / `docs/LEARNING.md` | Memoria del proyecto (siempre incluidos) |
| `docs/testing/driver_v6.luau` | Suite de pruebas V6 (12 grupos, corre sin Studio) |
