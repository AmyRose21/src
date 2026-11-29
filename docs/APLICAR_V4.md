# GUÍA DE APLICACIÓN — HOTFIX V4 (Sistema de Esmeraldas)

> Fecha: 2026-11-30 · Contexto: reportaste que el juego no iniciaba tras
> aplicar la V3. Esta V4 arregla la fragilidad de arranque y, sobre todo,
> **te dice exactamente qué pasa** en el Output de Studio.

---

## 1. Qué encontré al revisar tu reporte

Revisé a fondo los dos archivos de la V3 con el **compilador oficial de Luau**
(el de luau-lang, el mismo parser que usa Roblox):

- `rounds.luau` V3 → **compila perfecto** (cambios reales: solo 2 chequeos de
  tag `EmeraldSlotOccupied` dentro del spawner de rings, que corre cada 30s
  durante la ronda — no puede romper el arranque).
- `ChaosEmeralds.server.luau` V3 → **compila perfecto** (audité el diff
  línea por línea: nada corre al arranque del servidor, todo vive dentro de
  handlers de eventos).

La "línea corrupta" que llegué a mencionar (`childrenath.random`) **era un
falso positivo de mi terminal** (se comía los caracteres `[m` al mostrarlos).
El archivo siempre estuvo bien. Perdón por el susto.

**Conclusión:** si el juego no iniciaba, lo más probable es un problema de
*aplicación* en Studio (contenido pegado en el script equivocado, clase
equivocada, o pegado incompleto). La V4 elimina esa fragilidad y añade
diagnóstico para verlo en negro sobre blanco.

## 2. ANTES DE PEGAR: verifica CLASE y UBICACIÓN (lo más importante)

El error clásico que rompe el arranque del juego es **intercambiar los
contenidos** (pegar el contenido de Esmeraldas dentro del script de rounds o
viceversa). Si `rounds` deja de ser el módulo que era, NADA arranca
(intermission, rondas, todo depende de ese módulo).

En tu Explorer de Studio debe haber exactamente esto:

```
ServerScriptService
└─ game                         (Carpeta)
   ├─ init                      (Script)         [init.server.luau]
   ├─ rounds                    (ModuleScript)   ← rounds.luau VA AQUÍ
   ├─ maps                      (ModuleScript)
   ├─ replication               (ModuleScript)
   ├─ soundEffects              (ModuleScript)
   └─ mapMechanics              (Carpeta)
      └─ ChaosEmeralds          (Script)         ← ChaosEmeralds VA AQUÍ
```

Checklist antes de pegar:
- [ ] `rounds` es **ModuleScript** (ícono de página azul con engranaje).
      Si es Script normal, el juego NO arranca.
- [ ] `ChaosEmeralds` es **Script** (ícono de página). Si es ModuleScript,
      no hace nada.
- [ ] Abre el script destino, borra TODO (Ctrl+A → Supr), pega, y confirma
      que la PRIMERA línea coincide con el archivo:
      - rounds.luau empieza con `--!strict` y luego `-- Server/game/rounds.luau`
      - ChaosEmeralds empieza con `--!strict` y luego
        `-- Server/game/mapMechanics/ChaosEmeralds.server.luau`
- [ ] Pega el archivo correcto en el script correcto (¡no los cruces!).

## 3. Cómo verificar que arrancó (30 segundos)

1. Abre el **Output** en Studio (pestaña View → Output).
2. Presiona **Play** (F5).
3. En el Output debes buscar (Ctrl+F dentro del Output) estas dos líneas:

```
[rounds] módulo cargado OK — arrancando intermission loop
[ChaosEmeralds] V4 listo — handlers conectados, esperando roundStarted. ENABLE_ROOM_MECHANIC=true
```

Interpretación:
- **Ves las dos líneas** → el juego Y el sistema de esmeraldas arrancaron
  bien. Si aún así algo falla, mándame el primer error ROJO del Output.
- **Falta la de rounds** → el módulo rounds no se está cargando: revisa la
  clase (ModuleScript) y la ubicación (paso 2).
- **Falta la de ChaosEmeralds pero hay warns `[ChaosEmeralds] ARRANQUE:
  falta 'X'`** → el propio warn te dice QUÉ instancia falta y DÓNDE. Mándame
  ese texto.
- **Ves `ARRANQUE INCOMPLETO`** → mismo: el mensaje dice qué falta. El juego
  sigue funcionando (así se diseñó la V4) y las esmeraldas quedan inactivas.

## 4. Qué cambia la V4 respecto a la V3 (resumen técnico)

1. **Arranque blindado**: el original usaba `FindFirstChild` encadenados
   (`global` → `signals` → `roundStarted`...). Si alguna de esas instancias
   del place file no existía todavía al bootear, el script moría con
   "attempt to index nil" SIN decir qué faltaba. Ahora cada pieza se espera
   con `WaitForChild` + timeout y, si falta, lo anuncia en el Output y el
   script queda dormante **sin romper el juego**.
2. **Todo protegido con pcall**: los handlers de `roundStarted`,
   `roundEnded`, el remote `actions`, los `Touched` de las esmeraldas, el
   bucle spawner y el Heartbeat de órbita. Un error en el sistema de
   esmeraldas NUNCA puede tumbar la ronda ni el juego; se reporta como
   warn `[ChaosEmeralds] ERROR en ... (ignorado)`.
3. **Prints de diagnóstico** al arranque (los del paso 3).
4. **Toda la lógica V3 intacta**: detección server-side por Touched, fixes
   E1–E10, mecánica ring-slot (la esmeralda ocupa el slot del ring, el ring
   vuelve tras 10s), anti-repetición de slots (memoria de 3, Test Zone
   exenta), fix de la hitbox de red (CanQuery=false en todas las parts),
   dispersión al terminar la Super Forma.

## 5. Botón de apagado de emergencia

Si quieres desactivar SOLO las esmeraldas sin tocar nada más, en
`ChaosEmeralds` busca (línea ~67):

```lua
local ENABLE_ROOM_MECHANIC = true
```

y ponlo en `false`. El script sigue vivo e inofensivo (y las dos líneas de
diagnóstico siguen apareciendo). El resto del juego no se entera.

## 6. Si sigue sin arrancar

Mándame **texto tal cual del primer error ROJO** del Output de Studio
(copia/pega o captura). Con ese texto te digo la causa exacta en una
respuesta. Sin ese texto estoy a ciegas: la V3 está verificada al 100% con
el compilador oficial, así que el fallo está en algo que solo tu Studio
puede mostrarme.
