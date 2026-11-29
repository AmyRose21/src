-- Sistema de Música Especial para Amy
-- Documentación del sistema

--[[

SISTEMA DE MÚSICA ESPECIAL PARA AMY (ACTUALIZADO)
===================================================

Descripción:
------------
Este sistema detecta automáticamente cuando Amy está en el juego y el LMS (LoadMusicSound)
empieza a sonar. Cuando ambas condiciones se cumplen:
1. La música del mapa y la música de los años 80 se silencian
2. Se reproduce la música especial de Amy (ID: 129769059732788)
3. Amy gana 100 puntos de vida adicional (solo la primera vez por ronda)

NUEVA FUNCIONALIDAD: BONUS DE VIDA
------------------------------------
- Cuando el LMS activa la música de Amy, ella recibe automáticamente +100 de vida
- El bonus se otorga solo una vez por ronda para evitar abusos
- La vida no excede el máximo de salud del personaje
- Incluye efectos visuales de partículas verdes para indicar la ganancia de vida
- El estado del bonus se reinicia automáticamente al finalizar cada ronda

Componentes:
------------

1. AmyMusicManager (ModuleScript)
   - Módulo principal que gestiona toda la lógica de música y vida
   - Funciones principales:
     * activateAmyMusic() - Activa la música de Amy y da bonus de vida
     * deactivateAmyMusic() - Desactiva la música de Amy
     * startMonitoring() - Inicia el monitoreo continuo
     * onRoundEnd() - Se llama al finalizar la ronda
     * **NUEVO**: onRoundStart() - Se llama al iniciar la ronda
     * resetHealthBonusState() - Reinicia el estado del bonus de vida
     * **NUEVO**: updateRoundState(inProgress) - Actualiza estado de ronda

2. AmyMusicTest (ModuleScript)
   - Módulo de prueba para administración
   - Funciones de prueba:
     * tagPlayerAsAmy(playerName) - Etiqueta un jugador como Amy
     * activateLMSMusic() - Activa la música LMS
     * deactivateLMSMusic() - Desactiva la música LMS
     * checkStatus() - Verifica el estado del sistema (incluye vida de Amy)
     * forceActivateAmyMusic() - Fuerza activación de música Amy
     * forceDeactivateAmyMusic() - Fuerza desactivación de música Amy
     * giveAmyHealthBonus() - Da manualmente 100 de vida a Amy
     * resetHealthBonusState() - Reinicia el estado del bonus
     * **NUEVO**: checkRoundState() - Verifica estado de la ronda
     * **NUEVO**: forceRoundStart() - Fuerza inicio de ronda
     * **NUEVO**: forceRoundEnd() - Fuerza fin de ronda
     * **NUEVO**: updateRoundState(inProgress) - Actualiza estado manualmente

3. AmyMusicDocumentation (ModuleScript)
   - Documentación completa del sistema

4. Integración con rounds (ModuleScript)
   - El sistema se integra automáticamente en el ciclo de rondas
   - Se inicia el monitoreo al cargar el juego
   - Se desactiva la música y reinicia el bonus al finalizar cada ronda

Configuración:
-------------

- ID Música Amy: 129769059732788
- ID Música LMS: 138401257157848 (chase music)
- Bonus de vida Amy: 100 puntos
- Intervalo de verificación: 0.5 segundos
- Volumen música Amy: 1.5

Lógica de funcionamiento:
-----------------------

1. El sistema monitorea continuamente:
   - Si Amy está en el juego (tag "amy")
   - Si el LMS está sonando (chase music con volumen > 0)
   - **NUEVO**: Si la ronda está en progreso (jugadores con tag "in-game")
   - **NUEVO**: Si NO hay jugadores en fase de selección (sin tag "selecting")

2. Cuando TODAS las condiciones son verdaderas:
   - Se silencia la música actual del mapa
   - Se silencia la música chase (LMS)
   - Se crea y reproduce la música especial de Amy
   - Se da 100 de vida adicional a Amy (solo la primera vez)
   - Se muestran partículas verdes en Amy

3. Cuando alguna condición deja de ser verdadera:
   - Se detiene y destruye la música de Amy
   - Se restauran los volúmenes originales de las otras músicas

4. Al finalizar cada ronda:
   - Se desactiva automáticamente la música de Amy
   - Se reinicia el estado del bonus de vida para la próxima ronda
   - Se restauran todas las músicas a su estado normal

5. **NUEVO**: Al iniciar cada ronda:
   - El sistema se marca como "ronda en progreso"
   - Se prepara para detectar cuando el LMS active

Sistema de Bonus de Vida:
------------------------

- **Cantidad**: 100 puntos de vida adicionales
- **Frecuencia**: Solo una vez por ronda
- **Límite**: No excede la salud máxima del personaje
- **Visual**: Partículas verdes durante 2 segundos
- **Condición**: Amy debe estar viva para recibir el bonus
- **Reinicio**: Se resetea automáticamente al finalizar cada ronda

**NUEVO**: Sistema de Detección de Ronda:
------------------------------------

- **Seguridad**: El sistema solo activa durante rondas en progreso
- **Protección**: No funciona durante fase de selección de personajes
- **Detección**: Verifica tags "in-game" vs "selecting"
- **Integración**: Se conecta con el ciclo de rondas del juego
- **Estado**: Sabe exactamente cuándo empieza y termina cada ronda

**Flujo de Activación Mejorado**:
--------------------------------

1. **Fase de selección**: Sistema inactivo (previene activación prematura)
2. **Inicio de ronda**: Sistema se activa y monitorea
3. **LMS activa**: Si Amy está presente → música + bonus de vida
4. **Fin de ronda**: Sistema se desactiva y reinicia
5. **Nueva ronda**: Ciclo se repite

Uso:
----

El sistema es completamente automático. No requiere intervención manual.
Para pruebas, se puede usar el módulo AmyMusicTest.

Ejemplo de prueba:
local amyTest = require(ServerScriptService.modules.AmyMusicTest)
print(amyTest.checkStatus())
print(amyTest.giveAmyHealthBonus()) -- Prueba manual de vida

Notas:
------
- El sistema solo funciona cuando Amy está en el juego
- **NUEVO**: El sistema solo activa durante rondas en progreso (no en selección)
- La música de Amy tiene prioridad sobre otras músicas
- Los volúmenes originales se guardan y restauran automáticamente
- El bonus de vida es una vez por ronda para balance del juego
- El sistema es robusto y maneja errores gracefully
- Las partículas verdes indican visualmente la ganancia de vida
- **NUEVO**: Prevención de activación prematura durante selección de personajes
- **NUEVO**: Integración completa con el ciclo de vida de las rondas

--]]

return "Documentación del Sistema de Música Especial para Amy (con Bonus de Vida)"