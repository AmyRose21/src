# GUÍA SESIÓN 21F — Debug de Dante v2: TRAZADOR DE FRAMES

> **Contexto**: tu test de la 21e confirmó que el panel detecta el salto y
> las compuertas están en verde, pero Dante no despega (rara vez sí). El
> trampolín SÍ te eleva. Eso acota todo: **la física está viva — solo muere
> el impulso del salto, y muere a nivel FRAME** (algo apaga/revierte el
> estado `Jumping` en el mismo frame del impulso). Un panel que refresca 4
> veces por segundo no puede ver eso; un trazador frame a frame sí.

---

## 1. La pista del trampolín (por qué esto cambia el diagnóstico)

Tu propio juego ya peleó esta batalla. El comentario del fix del trampolín
(`objects.luau`) dice:

> *"El Humanoid en estado Running fija su velocidad Y a 0 y le ganaba el
> pulso al LinearVelocity"*

Y lo resolvieron **por fuera de la máquina de estados**: velocidad directa
+ `ChangeState(Freefall)`. Por eso el trampolín te eleva y Space no: el
trampolín NUNCA pasa por el estado `Jumping`; el salto normal, sí.

Además ya lo probamos en la 21c: la **señal** `Jumping` dispara (suena el
salto) aunque el **estado** nunca entre. Señal + sonido + sin despegue =
impulso asesinado en el mismo frame. Y "rara vez salta" = tu input a veces
gana la carrera. Eso ES una condición de carrera — tu sospecha era correcta.

## 2. Qué tiene la v2

Mismo archivo (`StarterGui/client/danteDebug.client.luau`), sigue **100%
solo lectura** (verificado por script: 0 escrituras al personaje). Nuevo:

- **TRAZADOR DE FRAMES**: cada vez que presionás Space, captura 22 frames
  (~0.37 s) con TODO lo que decide el salto, por frame: estado del humanoid,
  estado Jumping habilitado, JumpPower, velocidad Y, `canJump`, suelo.
- **AUTODIAGNÓSTICO POR FIRMA** — al terminar el trazado, la consola dice
  cuál de las 5 enfermedades es, con sus sospechosos habituales:

| Firma | Significado | Culpables típicos |
|---|---|---|
| **A** | Estado Jumping **apagado en el frame N** (la carrera) | handler de `canJump` del TD (apaga el estado en CUALQUIER cambio con cooldown activo), cooldown 1.8 s, el InputControl copiado que escribe `canJump` |
| **B** | `canJump=false` o `JumpPower=0` justo en el frame del salto | `movement.luau` (canJump=false → JumpPower=0), InputControl copiado |
| **C** | El estado SÍ entró pero la velocidad Y nunca despegó | la familia del bug del trampolín (algo fuerza Running/velocidad Y=0) |
| **D** | Salto real ✔ | (ninguno — salto sano) |
| **E** | Todo verde y la máquina de estados ignoró la señal | input llegando al humanoid equivocado (el rig titere vs el proxy) |

- **HUD**: nueva línea `TRAZADOR: FIRMA X · ...` con la última clasificación.
- **Reporte F8**: ahora incluye la **tabla frame a frame** completa.

## 3. Instalación

Reemplazá `StarterGui/client/danteDebug.client.luau` por el del zip (misma
ruta, mismo nombre — el mapeo Rojo de la 21e ya sirve).

## 4. El test que necesito (2 minutos)

1. Dante adentro → panel visible.
2. **Presioná Space 3–5 veces** (fallidos incluidos).
3. Cada intento imprime en consola un bloque `TRAZADO DE SALTO` con los
   frames y termina en `>>> FIRMA X: ...`.
4. **F8** y pegame el reporte completo.

La FIRMA es el diagnóstico: ya no interpretás frames — el solito nombra la
enfermedad, el frame exacto y los sospechosos. Con la firma A confirmada,
el fix es quirúrgico (p. ej. desacoplar el handler de `canJump` del estado
`Jumping` para PursuitCore); con la C, es el forzador de velocidad; con la
E, es el cableado del input.

## 5. Rollback

Borrás `danteDebug.client.luau`. Nada depende de él.
