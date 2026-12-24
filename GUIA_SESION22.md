# GUÍA SESIÓN 22 — El salto de Dante: FIRMA C resuelta

> **Qué se arregla:** el salto normal de Dante (y de cualquier futuro
> personaje PursuitCore). Después de 5 intentos (S21, S21b, S21c, S21d) y del
> sistema de diagnóstico de la S21e, el trazado que pegaste en el chat
> finalmente NOMBRÓ al culpable:

```
[DANTE-DEBUG] TRAZADO DE SALTO (18 frames).
  f01 +006ms JMP en=0 jp=60 velY=-0.0 canJump=true suelo=si
  ... (18 frames iguales, 420 ms) ...
[DANTE-DEBUG] >> FIRMA C. ESTADO ENTRO PERO IMPULSO CANCELADO (vel Y máx=0.0)
  — El humanoid pasó a Jumping/Freefall pero la velocidad ya fue reseteada.
  Es el MISMO bug que tuvo el trampolín (el Humanoid en Running fija su
  velocidad Y a 0 y gana el pulso).
```

---

## 1. La causa raíz (verificada en el código, no adivinada)

El cooldown de salto del TD (`default.luau`, función `SetJumpCooldown`) se
conecta a la señal `humanoid.Jumping`. **En el MISMO frame en que llega la
orden de saltar**, para todo personaje que NO está en la lista
`keepJumpActive`, ejecuta:

```lua
v148:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
```

La lista `keepJumpActive` era: rouge, eggman, cream, tails, shadow, sonic,
sally, sallytrue, sallyspect, vanilla, fiona. **Dante NO estaba.**

Qué pasa entonces, frame a frame:
1. Presionas Espacio → la señal `Jumping` se dispara (por eso **suena** el
   salto: el audio cuelga de esa señal).
2. En ese mismo frame, el handler del TD **apaga el estado Jumping**.
3. La máquina de estados nunca confirma el despegue → el humanoid queda en
   **Running**.
4. Un humanoid en el suelo y en Running **clava la velocidad Y a 0** cada
   paso de física (exactamente lo que decía tu debug: `velY=-0.0` durante
   420 ms con `jp=60` y `suelo=si`).
5. El estado "entra" a Jumping/Freefall un instante (FIRMA C: "estado entró
   pero impulso cancelado") y vuelve a ser cancelado. **Es el mismo bug que
   tuvo el trampolín**, y por eso ni el fix del JumpPower (S21b), ni el de
   isDead pegado (S21c), ni el guardián de estado (S21) lo curaban: las
   compuertas estaban todas abiertas; moría el impulso, no el permiso.

## 2. El fix (2 capas, defensa en profundidad)

### Capa 1 — `StarterGui/client/default.luau` (causa raíz, 1 línea)
`pursuitcore` entra en la lista `keepJumpActive` (la misma cortesía que el
TD ya le daba a sus personajes de doble salto). Resultado: el TD **ya no
apaga el estado Jumping en el frame de la señal** para Dante, el impulso
vive y la física confirma el despegue. El cooldown de 1.8 s tras aterrizar
SIGUE aplicando (por la rama `keepJumpActive`), así que no hay salto
infinito: cadencia normal, impulso sano.

### Capa 2 — `StarterGui/client/pursuitMovementGuard.client.luau` (garantía, estilo trampolín)
**Ejecutor de salto**: si alguna vez OTRO escritor vuelve a matar el impulso
en el mismo frame, este lo ejecuta igual. Escucha `humanoid.Jumping`; al
siguiente Heartbeat, si la señal se disparó pero **no hubo despegue físico**
(sigues en el suelo, velY < 5) y todas las compuertas están abiertas,
escribe el impulso **por fuera de la máquina de estados** (la solución del
trampolín): `AssemblyLinearVelocity.Y = JumpPower` + `ChangeState(Freefall)`
para que Running no vuelva a clavar la Y a 0.

Protecciones (no puede ser abusado ni romper nada):
- Solo personajes con tag `pursuitcore` (Dante). Los TD nativos **ni se
  enteran** (verificado por test).
- Nunca actúa en el aire (sin doble impulso), durante knockback, downed,
  stunned, muerto, anclado o congelado por el intro (`canMove=false`).
- Un rescate por intento (la señal caduca a 0.25 s) + 0.4 s de cooldown
  entre rescates.
- Usa el `jumpPower` oficial de stats (60, o 75 en mapas OM).
- Todo envuelto en pcall: un error interno jamás puede tumbar el guardián.

## 3. Verificación hecha (regla de oro 6)

- **Compilación**: los 2 archivos modificados compilan limpio con el
  compilador oficial de Luau (`luau-compile --binary`).
- **Harness de comportamiento** (ejecuta el código REAL del guard con mocks
  de Roblox): **18/18 PASS** — el rescate FIRMA C dispara el impulso 60 +
  Freefall; NO rescata cuando: ya despegó (velY≥5), está en el aire,
  congelado por intro, downed, con knockback activo, muerto o JumpPower 0;
  señal vieja descartada; cooldown entre rescates respetado; `stats.jumpPower`
  75 honrado; personaje TD nativo intacto; re-conexión por respawn; y sin
  ningún error interno.
- **Test de la capa 1**: Dante→`keepJumpActive=true`; knuckles/amy→`false`
  (comportamiento TD intacto); sonic→`true` (sin cambios).
- El harness además **cazó un bug latente** del propio ejecutor (el primer
  rescate podía quedar bloqueado si el cliente llevaba <0.4 s abierto) —
  corregido antes de entregar.

## 4. Cómo aplicar

Copia del zip **solo** estos archivos sobre tu proyecto (acumulativo sobre
las sesiones 21–21e):

1. `StarterGui/client/default.luau`
2. `StarterGui/client/pursuitMovementGuard.client.luau`
3. `docs/CACHE.md` y `docs/LEARNING.md` (memoria, en inglés)
4. Esta guía.

## 5. Test de aceptación (2 minutos en Studio)

1. Selecciona a Dante y entra a la ronda: **Espacio salta normal**, una y
   otra vez, sin spamear, sin borde.
2. F9: si aparece `salto de <tu usuario> RESCATADO a mano (FIRMA C...)`,
   significa que la capa 1 no alcanzó y la capa 2 te salvó el salto —
   **pégame esa línea** y persigo al otro escritor.
3. Personaje TD normal (Sonic, Amy, quien sea): salta exactamente igual que
   siempre (nada cambió para ellos).
4. Te golpea el EXE (stun) → al terminar el stun, caminas Y saltas de nuevo.
5. Downed → revive → el salto sigue funcionando.

## 6. Rollback

- Capa 2: borrar el bloque `[SESION 22] EJECUTOR DE SALTO` del guard (o el
  archivo entero, es autocontenido).
- Capa 1: quitar `or cs:HasTag(char, "pursuitcore")` de la lista en
  `default.luau` (la línea está marcada con `[FIX SESION 22]`).
