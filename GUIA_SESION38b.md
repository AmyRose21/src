# GUIA SESION 38b — "el modelo de Dante no se ve" ARREGLADO

## 1. Que estaba pasando (diagnostico verificado en codigo)

NO era que el rig borrara el cuerpo. Eran DOS huecos de integracion de la
conversion nativa S38:

1. **La tabla de enrute quedo VACIA.** `PURSUITCORE_NAMES = { }` en
   morphs.server.luau. El bloque nuevo "SESION 38 - DANTE NATIVO TD" (que
   resuelve el rig en ServerStorage.characters) depende de esa tabla, asi
   que era CODIGO MUERTO: Dante entraba por el camino dummy TD, que solo
   mueve hijos tipo Folder/Model/Configuration al avatar. El rig R15 de
   Dante son BaseParts -> nada visible se movia. Y despues
   `hidePlayerParts` ocultaba el cuerpo real. Resultado: personaje
   invisible.
2. **Nadie montaba el rig.** Aunque entrara por el camino correcto, el rig
   se parentaba al avatar PERO nadie lo pivotaba ni lo soldaba (eso lo
   hacia pursuitCharacter.attach, borrado con el puente): quedaba flotando
   en su posicion de plantilla. Y el danteAnimator solo buscaba el rig
   durante 6 segundos tras el spawn — la eleccion de Dante en el lobby
   llega minutos despues, asi que nunca se montaba (T-pose).

## 2. Que se entrego (2 archivos)

### Server/game/morphs.server.luau
- `local PURSUITCORE_NAMES = { dante = true }` — la lista fija.
- En el bloque `if pursuitRigClone then`, el attach nativo completo
  (puerto fiel del attach viejo): pivote sobre el HRP del avatar, soldadura
  "NativeRigWeld" (HRP avatar <-> HRP rig), partes del rig sin anclar y
  sin peso (fisica la lleva el proxy), Humanoid del rig en estado Physics
  + re-forzador (para que nunca pelee con el proxy), Hurtbox transparente
  (HitboxModule la busca para los golpes), etiqueta de nombre sobre la
  cabeza, Animate interno del rig apagado (el driver es danteAnimator) y
  desbloqueo del proxy.
- Se RETIRARON los dos bloques muertos del puente (el loader de las
  sesiones 13-20 y el registro "mundo B"): con el puente borrado solo
  imprimian avisos falsos ("Dante NO podra elegirse") en cada arranque.
  morphs paso de 1314 a 1049 lineas.

### Server/game/misc/danteAnimator.server.luau
- El montaje ahora es por SENAL DE TAG: cuando morphs etiqueta al personaje
  como "dante", el driver se monta sin importar cuanto tiempo despues del
  spawn sea (antes: ventana de 6 s que nunca veia la eleccion del lobby).
  Barrido inicial para personajes ya tagueados y respaldo por spawn.

## 3. Verificado de este lado

- Sintaxis Luau: 7/7 archivos OK (morphs, danteAnimator, RigConverter,
  abilities/dante, quickSwing, wingbeat, init) via desugar + parser.
- 39/39 guards semanticos: tabla presente y declarada antes de su uso,
  bloque de resolucion vivo, glue completo y en orden correcto (parent ->
  pivote -> soldadura -> hide), cero referencias vivas a los modulos
  borrados, montaje por tag.
- Nota honesta: no hay runtime de Roblox en el sandbox; tu primera corrida
  en Studio es la prueba final.

## 4. Prueba de aceptacion en Studio

1. Arranca el juego: en la consola debe aparecer UNA linea
   "[MORPHS] PursuitCore retirado (limpieza S38): Dante nativo..." y NINGUN
   aviso de puente.
2. Elige a Dante: el modelo tiene que aparecer y seguirte. En consola:
   "[MORPHS] Rig nativo de dante montado: pivote, soldadura, titere
   Physics y Hurtbox listos."
3. Camina / corre / salta: animaciones de locomocion (danteAnimator).
4. E (Quick Swing) y Q (Wingbeat): habilidades nativas S38.
5. Golpea a alguien con E: tiene que hacer dano (la Hurtbox es la que
   encuentra el golpe).

## 5. Si algo sigue raro

- "No se encontro el rig de dante en ServerStorage.characters": el
  contenedor "Dante" debe vivir ahi (con StarterCharacter dentro, o siendo
  un Model con Humanoid). Revisa nombre y ubicacion.
- Modelo visible pero en T-pose deslizandose: revisa la consola buscando
  "[DanteAnimator]" — el driver debe montarse con el tag.
- Para revertir: el zip S38 de la sesion anterior + este S38b se pueden
  deshacer archivo por archivo (no se toco nada mas).
