# GUIA SESION 38c — T-pose de vuelta + "no puede saltar" ARREGLADOS

## 1. Que estaba pasando (verificado en codigo)

Tu S38b se aplico EXACTO (compare archivos: identicos). Los dos sintomas
nuevos eran dos huecos de la conversion nativa que quedaron EXPUESTOS
cuando el morph por fin funciono:

### T-pose otra vez
El driver que funciono meses es el Animate INTERNO del rig (S33/34): un
LocalScript que corre EN TU CLIENTE, lee los estados del proxy y reproduce
los cajones del rig. Mi S38b lo apago asumiendo que danteAnimator
(servidor) animaria — error: los tracks cargados desde el SERVIDOR no
gobiernan la pantalla de un rig cuya animacion es cliente. Resultado: nada
animaba el rig = T-pose.

### No poder saltar
El stun del TD (stunning.luau) pone WalkSpeed=0 y JumpPower=0 EN EL
SERVIDOR. Su removeStunEffects solo devuelve AutoRotate. El restaurador
del cliente (animator/movement.luau) viaja DENTRO de cada personaje TD
(sony, knuckles...) — el rig de Dante viene de ServerStorage y NO lo trae,
y ademas solo reacciona a CAMBIOS de atributos que nunca ocurren despues
de un stun. El sistema viejo tenia el hook S21 que restauraba el salto
por el lado servidor (el fix de "camina pero no salta", Sesion 21) — se
borro junto al puente. Basta UN stun para perder el salto para siempre.

## 2. Que se entrega (2 archivos)

### Server/game/morphs.server.luau
- El Animate interno del rig queda ENCENDIDO (se fuerza Disabled = false).
- NUEVO [8] hook post-stun (puerto fiel del S21): cuando termina un stun,
  el servidor restaura WalkSpeed 16 y JumpPower oficial (60, o 75 en mapa
  OM, desde PlayerGui.stats), respetando los estados legitimos del TD
  (downed/dead/knocked/grabbed/ragdolled) y los anclados intencionales
  (Requiem/tortura).
- NUEVO [9] guardian de movimiento (puerto compacto del S17, 1 Hz):
  libera PlatformStand/Sit atascados y desancla partes del rig (un rig
  anclado + soldado traba al personaje entero).

### Server/game/misc/danteAnimator.server.luau
- Ahora se APLANA ante el Animate interno: si el rig trae su propio
  Animate (el caso de Dante), el driver servidor NO se monta (quedaria
  como fallback para futuros rigs R15 sin Animate propio).

## 3. Verificado de este lado

- Sintaxis 7/7 (el chequeo hasta cazo un "end" que me comi en un edit
  intermedio — corregido y re-verificado).
- 28/28 guards semanticos: Animate encendido, hook S21 completo (senal,
  restauracion independiente de WalkSpeed/JumpPower, legitHold, HRP
  anclado respetado, desconexion), guardian S17, glue S38b intacto,
  deferencia del danteAnimator.
- Sin runtime de Roblox aqui: tu corrida en Studio es la prueba final.

## 4. Prueba de aceptacion en Studio

1. Elige a Dante: modelo visible Y animado (idle/caminar/correr).
2. Saltar: funciona.
3. Pidetse un stun (que un EXE te golpee) y espera a que termine:
   VOLVER a saltar (en consola: "[MORPHS] Post-stun de <tu usuario>:
   JumpPower restaurado a 60.").
4. En consola al arrancar: "[DanteAnimator] ... FALLBACK activo" — y NO
   debe montarse para Dante (se aplana ante el Animate del rig).

## 5. Si algo sigue raro

- Anima raro el correr: revisa los atributos isRunning/canRun de
  PlayerGui.stats (senal oficial del TD que lee el Animate S34).
- Sin salto incluso con el hook: busca "[MORPHS] Post-stun" en consola —
  si no aparece tras un stun, avisa.
- Para revertir: este zip solo toca 2 archivos (+ docs).
